package mz.rise.core.identity.internal.session;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

import mz.rise.core.identity.internal.UserRepository;
import mz.rise.core.platform.api.SettingKey;
import mz.rise.core.platform.api.Settings;
import mz.rise.core.platform.api.security.CallerScope;
import mz.rise.core.platform.api.security.CallerScope.Grant;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Component;

/**
 * Checks per request that the session of an access token is still valid and loads the
 * caller's current roles, cached for at most 30 seconds. Revoking a session, deactivating
 * staff or blocking a user therefore takes effect within that time even for unexpired access
 * tokens (ADM-2 criterion 2). A cache miss also records session activity, used for the staff
 * inactivity sign-out (ADM-1 criterion 3).
 */
@Component
public class SessionCache {

    private record Entry(Optional<CallerScope> caller, Instant loadedAt) {
    }

    private record SessionState(UUID userId, String app, OffsetDateTime lastActivityAt, boolean usable,
            String userStatus, String firstName, String lastName, String email, String phone,
            OffsetDateTime staffDeactivatedAt) {
    }

    private final Map<UUID, Entry> entries = new ConcurrentHashMap<>();
    private final JdbcClient jdbc;
    private final UserRepository users;
    private final Settings settings;
    private final Clock clock;
    private final Duration ttl;

    public SessionCache(JdbcClient jdbc, UserRepository users, Settings settings, Clock clock,
            @Value("${rise.security.session-cache-ttl:30s}") Duration ttl) {
        this.jdbc = jdbc;
        this.users = users;
        this.settings = settings;
        this.clock = clock;
        this.ttl = ttl;
    }

    /** The caller of an access token, or empty when its session ended. */
    public Optional<CallerScope> resolve(UUID sessionId, UUID userId) {
        Instant now = clock.instant();
        Entry entry = entries.get(sessionId);
        if (entry == null || entry.loadedAt().plus(ttl).isBefore(now)) {
            entry = new Entry(load(sessionId), now);
            entries.put(sessionId, entry);
            if (entries.size() > 50_000) {
                entries.entrySet().removeIf(e -> e.getValue().loadedAt().plus(ttl).isBefore(now));
            }
        }
        return entry.caller().filter(c -> c.userId().equals(userId));
    }

    public void evict(UUID sessionId) {
        entries.remove(sessionId);
    }

    public void clear() {
        entries.clear();
    }

    private Optional<CallerScope> load(UUID sessionId) {
        OffsetDateTime now = OffsetDateTime.now(clock).withOffsetSameInstant(ZoneOffset.UTC);
        Optional<SessionState> found = jdbc.sql("""
                SELECT s.user_id, s.app, s.last_activity_at,
                    (s.revoked_at IS NULL AND s.expires_at > :now) AS usable,
                    u.status, u.first_name, u.last_name, u.email, u.phone, c.deactivated_at
                FROM identity.session s
                JOIN identity.app_user u ON u.id = s.user_id
                LEFT JOIN identity.staff_credential c ON c.user_id = s.user_id
                WHERE s.id = :id""")
                .param("id", sessionId).param("now", now)
                .query((rs, n) -> new SessionState(rs.getObject("user_id", UUID.class), rs.getString("app"),
                        rs.getObject("last_activity_at", OffsetDateTime.class), rs.getBoolean("usable"),
                        rs.getString("status"), rs.getString("first_name"), rs.getString("last_name"),
                        rs.getString("email"), rs.getString("phone"),
                        rs.getObject("deactivated_at", OffsetDateTime.class)))
                .optional();
        if (found.isEmpty()) {
            return Optional.empty();
        }
        SessionState s = found.get();
        if (!s.usable() || !"active".equals(s.userStatus())) {
            return Optional.empty();
        }
        boolean staffSession = SessionService.STAFF_APP.equals(s.app());
        if (staffSession && s.lastActivityAt().plus(settings.duration(SettingKey.AUTH_STAFF_INACTIVITY)).isBefore(now)) {
            jdbc.sql("""
                    UPDATE identity.session SET revoked_at = :now, revoked_reason = 'inactivity', updated_at = :now
                    WHERE id = :id AND revoked_at IS NULL""")
                    .param("id", sessionId).param("now", now).update();
            return Optional.empty();
        }
        jdbc.sql("UPDATE identity.session SET last_activity_at = :now WHERE id = :id")
                .param("id", sessionId).param("now", now).update();
        List<Grant> grants = users.grants(s.userId()).stream()
                .filter(g -> !g.role().isStaff() || s.staffDeactivatedAt() == null)
                .toList();
        String name = ((s.firstName() == null ? "" : s.firstName()) + " "
                + (s.lastName() == null ? "" : s.lastName())).trim();
        if (name.isEmpty()) {
            name = s.email() != null ? s.email() : "User";
        }
        return Optional.of(new CallerScope(s.userId(), sessionId, s.app(), name, grants));
    }
}
