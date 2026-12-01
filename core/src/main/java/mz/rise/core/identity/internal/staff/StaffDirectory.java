package mz.rise.core.identity.internal.staff;

import java.time.Clock;
import java.time.OffsetDateTime;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

import mz.rise.core.identity.api.EmailSender;
import mz.rise.core.identity.api.EmailSender.EmailMessage;
import mz.rise.core.identity.internal.SignInTarget;
import mz.rise.core.identity.internal.UserRepository;
import mz.rise.core.identity.internal.UserRepository.User;
import mz.rise.core.identity.internal.session.SessionService;
import mz.rise.core.platform.api.AuditLog;
import mz.rise.core.platform.api.AuditRecord;
import mz.rise.core.platform.api.ErrorCode;
import mz.rise.core.platform.api.RiseException;
import mz.rise.core.platform.api.security.CallerScope;
import mz.rise.core.platform.api.security.Role;

import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Staff users and their roles (ADM-2, screen A-23): list, invite, change role, deactivate and
 * reactivate. Nobody changes their own role or deactivates themselves (STAFF_SELF_CHANGE).
 * Deactivation ends every session. Every change is audited with before, after and reason.
 */
@Service
public class StaffDirectory {

    public static final List<Role> STAFF_ROLES = List.of(Role.OPERATIONS_AGENT, Role.FINANCE_OFFICER,
            Role.PLATFORM_ADMIN);

    public enum Status { INVITED, ACTIVE, LOCKED, DEACTIVATED }

    public record StaffMember(UUID id, String email, String firstName, String lastName, Role role, Status status,
            OffsetDateTime lastSignInAt, OffsetDateTime createdAt, long version) {
    }

    public record Page(List<StaffMember> items, long total) {
    }

    private final JdbcClient jdbc;
    private final UserRepository users;
    private final StaffCredentials credentials;
    private final SessionService sessions;
    private final EmailSender emails;
    private final AuditLog audit;
    private final StaffSignIn signIn;
    private final Clock clock;

    public StaffDirectory(JdbcClient jdbc, UserRepository users, StaffCredentials credentials,
            SessionService sessions, EmailSender emails, AuditLog audit, StaffSignIn signIn, Clock clock) {
        this.jdbc = jdbc;
        this.users = users;
        this.credentials = credentials;
        this.sessions = sessions;
        this.emails = emails;
        this.audit = audit;
        this.signIn = signIn;
        this.clock = clock;
    }

    private static final String SELECT = """
            SELECT u.id, u.email, u.first_name, u.last_name, u.status AS user_status, u.last_sign_in_at,
                c.created_at, c.version, c.password_hash IS NOT NULL AS has_password, c.locked_until,
                c.deactivated_at,
                (SELECT a.role FROM identity.role_assignment a WHERE a.user_id = u.id AND a.revoked_at IS NULL
                   AND a.role IN ('operations-agent', 'finance-officer', 'platform-admin')
                   ORDER BY a.created_at DESC LIMIT 1) AS staff_role
            FROM identity.staff_credential c JOIN identity.app_user u ON u.id = c.user_id
            """;

    public Page list(int page, int size, String query) {
        String where = " WHERE 1 = 1";
        Map<String, Object> params = new LinkedHashMap<>();
        if (query != null && !query.isBlank()) {
            where += " AND (u.first_name ILIKE :q OR u.last_name ILIKE :q OR u.email ILIKE :q)";
            params.put("q", "%" + query.trim().replace("%", "\\%").replace("_", "\\_") + "%");
        }
        long total = jdbc.sql("SELECT count(*) FROM identity.staff_credential c JOIN identity.app_user u "
                + "ON u.id = c.user_id" + where).params(params).query(Long.class).single();
        params.put("limit", size);
        params.put("offset", (long) page * size);
        List<StaffMember> items = jdbc.sql(SELECT + where
                + " ORDER BY lower(u.first_name), lower(u.email) LIMIT :limit OFFSET :offset")
                .params(params).query(this::member).list();
        return new Page(items, total);
    }

    public StaffMember get(UUID id) {
        return find(id).orElseThrow(() -> RiseException.of(ErrorCode.NOT_FOUND));
    }

    @Transactional
    public StaffMember invite(String rawEmail, String firstName, String lastName, Role role, CallerScope by) {
        requireStaffRole(role);
        String email = SignInTarget.email(rawEmail).value();
        if (users.findByEmail(email).isPresent()) {
            throw RiseException.of(ErrorCode.STAFF_EMAIL_TAKEN);
        }
        User user = users.create(null, email, firstName.trim(), blankToNull(lastName), "pt", by.userId());
        users.addRole(user.id(), role, null, Set.of(), by.userId());
        credentials.create(user.id(), null, by.userId());
        String token = credentials.issueToken(user.id(), StaffCredentials.INVITATION, StaffSignIn.INVITATION_VALIDITY,
                by.userId());
        emails.send(new EmailMessage("staff-invitation", email, user.firstName(), signIn.link(token), "pt"));
        StaffMember created = get(user.id());
        audit.record(AuditRecord.by(by, "staff.invited", "staff", user.id().toString(), null,
                snapshot(created), null));
        return created;
    }

    /** Creates a platform admin with a password (start-up bootstrap, no actor). */
    @Transactional
    public UUID bootstrapAdmin(String email, String passwordHash) {
        String normalised = SignInTarget.email(email).value();
        Optional<User> existing = users.findByEmail(normalised);
        User user = existing.orElseGet(() -> users.create(null, normalised, "Admin", null, "pt", null));
        if (!users.hasActiveRole(user.id(), Role.PLATFORM_ADMIN)) {
            users.addRole(user.id(), Role.PLATFORM_ADMIN, null, Set.of(), null);
        }
        if (credentials.find(user.id()).isEmpty()) {
            credentials.create(user.id(), passwordHash, null);
        } else {
            credentials.setPassword(user.id(), passwordHash);
        }
        audit.record(AuditRecord.bySystem("staff.bootstrapped", "staff", user.id().toString(), null,
                Map.of("role", Role.PLATFORM_ADMIN.code()), "No platform admin existed at start-up"));
        return user.id();
    }

    @Transactional
    public StaffMember update(UUID id, Role newRole, Boolean active, long version, String reason, CallerScope by) {
        StaffMember before = get(id);
        boolean roleChange = newRole != null && newRole != before.role();
        boolean deactivate = Boolean.FALSE.equals(active) && before.status() != Status.DEACTIVATED;
        boolean reactivate = Boolean.TRUE.equals(active) && before.status() == Status.DEACTIVATED;
        if (id.equals(by.userId()) && (roleChange || deactivate || reactivate)) {
            throw RiseException.of(ErrorCode.STAFF_SELF_CHANGE);
        }
        if (before.version() != version) {
            throw RiseException.of(ErrorCode.CONFLICT_VERSION);
        }
        if (!roleChange && !deactivate && !reactivate) {
            return before;
        }
        if (roleChange) {
            requireStaffRole(newRole);
            users.revokeRoles(id, STAFF_ROLES, by.userId());
            users.addRole(id, newRole, null, Set.of(), by.userId());
        }
        boolean versionOk = (deactivate || reactivate)
                ? credentials.setDeactivated(id, deactivate, version, by.userId())
                : credentials.touch(id, version, by.userId());
        if (!versionOk) {
            throw RiseException.of(ErrorCode.CONFLICT_VERSION);
        }
        if (deactivate) {
            sessions.revokeAll(id, "deactivated");
        }
        StaffMember after = get(id);
        String recordId = id.toString();
        if (roleChange) {
            audit.record(AuditRecord.by(by, "staff.role-changed", "staff", recordId,
                    Map.of("role", before.role() == null ? "" : before.role().code()),
                    Map.of("role", newRole.code()), reason));
        }
        if (deactivate) {
            audit.record(AuditRecord.by(by, "staff.deactivated", "staff", recordId,
                    Map.of("status", statusCode(before.status())), Map.of("status", statusCode(after.status())),
                    reason));
        }
        if (reactivate) {
            audit.record(AuditRecord.by(by, "staff.reactivated", "staff", recordId,
                    Map.of("status", statusCode(before.status())), Map.of("status", statusCode(after.status())),
                    reason));
        }
        return after;
    }

    public static String statusCode(Status status) {
        return status.name().toLowerCase();
    }

    private Optional<StaffMember> find(UUID id) {
        return jdbc.sql(SELECT + " WHERE u.id = :id").param("id", id).query(this::member).optional();
    }

    private StaffMember member(java.sql.ResultSet rs, int n) throws java.sql.SQLException {
        OffsetDateTime lockedUntil = rs.getObject("locked_until", OffsetDateTime.class);
        Status status;
        if (rs.getObject("deactivated_at") != null || !"active".equals(rs.getString("user_status"))) {
            status = Status.DEACTIVATED;
        } else if (!rs.getBoolean("has_password")) {
            status = Status.INVITED;
        } else if (lockedUntil != null && lockedUntil.isAfter(OffsetDateTime.now(clock))) {
            status = Status.LOCKED;
        } else {
            status = Status.ACTIVE;
        }
        return new StaffMember(rs.getObject("id", UUID.class), rs.getString("email"), rs.getString("first_name"),
                rs.getString("last_name"), Role.fromCode(rs.getString("staff_role")).orElse(null), status,
                rs.getObject("last_sign_in_at", OffsetDateTime.class), rs.getObject("created_at", OffsetDateTime.class),
                rs.getLong("version"));
    }

    private static Map<String, Object> snapshot(StaffMember m) {
        Map<String, Object> values = new LinkedHashMap<>();
        values.put("email", m.email());
        values.put("firstName", m.firstName());
        values.put("role", m.role() == null ? null : m.role().code());
        values.put("status", statusCode(m.status()));
        return values;
    }

    private static void requireStaffRole(Role role) {
        if (role == null || !role.isStaff()) {
            throw RiseException.invalidFields(List.of(new RiseException.FieldProblem("role", "must be a staff role")));
        }
    }

    private static String blankToNull(String value) {
        return value == null || value.isBlank() ? null : value.trim();
    }
}
