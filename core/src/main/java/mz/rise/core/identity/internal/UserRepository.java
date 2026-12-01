package mz.rise.core.identity.internal;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.Clock;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.Collection;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

import mz.rise.core.platform.api.Ids;
import mz.rise.core.platform.api.security.CallerScope.Grant;
import mz.rise.core.platform.api.security.Role;

import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

/** Users and their role assignments ({@code identity.app_user}, {@code role_assignment}, {@code role_assignment_store}). */
@Repository
public class UserRepository {

    /** A user as stored. */
    public record User(UUID id, String phone, String email, String firstName, String lastName, String language,
            String status, long version, OffsetDateTime lastSignInAt, OffsetDateTime createdAt) {

        public boolean isActive() {
            return "active".equals(status);
        }

        public boolean profileComplete() {
            return firstName != null && !firstName.isBlank();
        }

        public String displayName() {
            String name = (firstName == null ? "" : firstName) + (lastName == null ? "" : " " + lastName);
            return name.isBlank() ? (email != null ? email : SignInTarget.mask(phone)) : name.trim();
        }
    }

    private static final String USER_COLUMNS = """
            id, phone, email, first_name, last_name, language, status, version, last_sign_in_at, created_at""";

    private final JdbcClient jdbc;
    private final Clock clock;

    public UserRepository(JdbcClient jdbc, Clock clock) {
        this.jdbc = jdbc;
        this.clock = clock;
    }

    public Optional<User> findById(UUID id) {
        return jdbc.sql("SELECT " + USER_COLUMNS + " FROM identity.app_user WHERE id = :id")
                .param("id", id).query(UserRepository::user).optional();
    }

    public Optional<User> findByTarget(SignInTarget target) {
        String column = target.isPhone() ? "phone" : "email";
        return jdbc.sql("SELECT " + USER_COLUMNS + " FROM identity.app_user WHERE " + column + " = :value")
                .param("value", target.value()).query(UserRepository::user).optional();
    }

    public Optional<User> findByEmail(String email) {
        return jdbc.sql("SELECT " + USER_COLUMNS + " FROM identity.app_user WHERE email = :email")
                .param("email", email).query(UserRepository::user).optional();
    }

    public User create(String phone, String email, String firstName, String lastName, String language,
            UUID createdBy) {
        UUID id = Ids.newId();
        OffsetDateTime now = now();
        jdbc.sql("""
                INSERT INTO identity.app_user (id, phone, email, first_name, last_name, language, status,
                    version, created_at, updated_at, created_by, updated_by)
                VALUES (:id, :phone, :email, :first, :last, :language, 'active', 0, :now, :now, :by, :by)""")
                .param("id", id).param("phone", phone).param("email", email)
                .param("first", firstName == null ? "" : firstName).param("last", lastName)
                .param("language", language).param("now", now).param("by", createdBy)
                .update();
        return findById(id).orElseThrow();
    }

    public void updateProfile(UUID id, String firstName, String lastName, String language) {
        jdbc.sql("""
                UPDATE identity.app_user SET first_name = :first, last_name = :last, language = :language,
                    version = version + 1, updated_at = :now, updated_by = :id
                WHERE id = :id""")
                .param("id", id).param("first", firstName).param("last", lastName).param("language", language)
                .param("now", now())
                .update();
    }

    public void markSignedIn(UUID id) {
        jdbc.sql("UPDATE identity.app_user SET last_sign_in_at = :now WHERE id = :id")
                .param("id", id).param("now", now()).update();
    }

    /** Active role assignments of a user, with merchant and stores. */
    public List<Grant> grants(UUID userId) {
        return grantsOf(List.of(userId)).getOrDefault(userId, List.of());
    }

    public Map<UUID, List<Grant>> grantsOf(Collection<UUID> userIds) {
        if (userIds.isEmpty()) {
            return Map.of();
        }
        record Row(UUID assignmentId, UUID userId, String role, UUID merchantId, UUID storeId) {
        }
        List<Row> rows = jdbc.sql("""
                SELECT a.id, a.user_id, a.role, a.merchant_id, s.store_id
                FROM identity.role_assignment a
                LEFT JOIN identity.role_assignment_store s ON s.role_assignment_id = a.id
                WHERE a.user_id IN (:ids) AND a.revoked_at IS NULL
                ORDER BY a.created_at, a.id""")
                .param("ids", userIds)
                .query((rs, n) -> new Row(rs.getObject("id", UUID.class), rs.getObject("user_id", UUID.class),
                        rs.getString("role"), rs.getObject("merchant_id", UUID.class),
                        rs.getObject("store_id", UUID.class)))
                .list();
        Map<UUID, Map<UUID, Object[]>> byUser = new LinkedHashMap<>();
        for (Row row : rows) {
            Object[] entry = byUser.computeIfAbsent(row.userId(), k -> new LinkedHashMap<>())
                    .computeIfAbsent(row.assignmentId(), k -> new Object[] {row.role(), row.merchantId(),
                        new HashSet<UUID>()});
            if (row.storeId() != null) {
                @SuppressWarnings("unchecked")
                Set<UUID> stores = (Set<UUID>) entry[2];
                stores.add(row.storeId());
            }
        }
        Map<UUID, List<Grant>> result = new LinkedHashMap<>();
        byUser.forEach((user, assignments) -> {
            List<Grant> grants = new ArrayList<>();
            for (Object[] a : assignments.values()) {
                @SuppressWarnings("unchecked")
                Set<UUID> stores = (Set<UUID>) a[2];
                Role.fromCode((String) a[0]).ifPresent(role -> grants.add(new Grant(role, (UUID) a[1], stores)));
            }
            result.put(user, grants);
        });
        return result;
    }

    public UUID addRole(UUID userId, Role role, UUID merchantId, Set<UUID> storeIds, UUID by) {
        UUID id = Ids.newId();
        OffsetDateTime now = now();
        jdbc.sql("""
                INSERT INTO identity.role_assignment (id, user_id, role, merchant_id, version, created_at,
                    updated_at, created_by, updated_by)
                VALUES (:id, :user, :role, :merchant, 0, :now, :now, :by, :by)""")
                .param("id", id).param("user", userId).param("role", role.code()).param("merchant", merchantId)
                .param("now", now).param("by", by)
                .update();
        for (UUID store : storeIds) {
            jdbc.sql("""
                    INSERT INTO identity.role_assignment_store (role_assignment_id, store_id, created_at, created_by)
                    VALUES (:id, :store, :now, :by)""")
                    .param("id", id).param("store", store).param("now", now).param("by", by)
                    .update();
        }
        return id;
    }

    /** Revokes the active assignments of the given roles (kept for history). */
    public void revokeRoles(UUID userId, Collection<Role> roles, UUID by) {
        jdbc.sql("""
                UPDATE identity.role_assignment SET revoked_at = :now, version = version + 1,
                    updated_at = :now, updated_by = :by
                WHERE user_id = :user AND role IN (:roles) AND revoked_at IS NULL""")
                .param("user", userId).param("roles", roles.stream().map(Role::code).toList())
                .param("now", now()).param("by", by)
                .update();
    }

    public boolean hasActiveRole(UUID userId, Role role) {
        return grants(userId).stream().anyMatch(g -> g.role() == role);
    }

    private OffsetDateTime now() {
        return OffsetDateTime.now(clock).withOffsetSameInstant(ZoneOffset.UTC);
    }

    static User user(ResultSet rs, int row) throws SQLException {
        return new User(rs.getObject("id", UUID.class), rs.getString("phone"), rs.getString("email"),
                rs.getString("first_name"), rs.getString("last_name"), rs.getString("language"),
                rs.getString("status"), rs.getLong("version"),
                rs.getObject("last_sign_in_at", OffsetDateTime.class),
                rs.getObject("created_at", OffsetDateTime.class));
    }
}
