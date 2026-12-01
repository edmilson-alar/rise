package mz.rise.core.identity.internal.staff;

import java.time.Clock;
import java.time.Duration;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.Optional;
import java.util.UUID;

import mz.rise.core.identity.internal.Secrets;
import mz.rise.core.platform.api.Ids;

import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

/** Staff passwords, lockouts and single-use invitation/reset tokens ({@code staff_credential}, {@code staff_token}). */
@Repository
public class StaffCredentials {

    public static final String INVITATION = "invitation";
    public static final String PASSWORD_RESET = "password-reset";

    public record Credential(UUID userId, String passwordHash, int failedAttempts, OffsetDateTime lockedUntil,
            OffsetDateTime deactivatedAt, long version) {

        public boolean deactivated() {
            return deactivatedAt != null;
        }
    }

    public record Token(UUID id, UUID userId, String purpose, OffsetDateTime expiresAt, OffsetDateTime usedAt) {
    }

    private final JdbcClient jdbc;
    private final Clock clock;

    public StaffCredentials(JdbcClient jdbc, Clock clock) {
        this.jdbc = jdbc;
        this.clock = clock;
    }

    public Optional<Credential> find(UUID userId) {
        return jdbc.sql("""
                SELECT user_id, password_hash, failed_attempts, locked_until, deactivated_at, version
                FROM identity.staff_credential WHERE user_id = :id""")
                .param("id", userId)
                .query((rs, n) -> new Credential(rs.getObject("user_id", UUID.class), rs.getString("password_hash"),
                        rs.getInt("failed_attempts"), rs.getObject("locked_until", OffsetDateTime.class),
                        rs.getObject("deactivated_at", OffsetDateTime.class), rs.getLong("version")))
                .optional();
    }

    public void create(UUID userId, String passwordHash, UUID by) {
        OffsetDateTime now = now();
        jdbc.sql("""
                INSERT INTO identity.staff_credential (user_id, password_hash, password_changed_at, version,
                    created_at, updated_at, created_by, updated_by)
                VALUES (:id, :hash, :changed, 0, :now, :now, :by, :by)""")
                .param("id", userId).param("hash", passwordHash).param("changed", passwordHash == null ? null : now)
                .param("now", now).param("by", by)
                .update();
    }

    /** Counts a wrong password; locks when the limit is reached. Returns the new lock end, if locked. */
    public Optional<OffsetDateTime> recordFailure(UUID userId, int maxFailures, Duration lock) {
        OffsetDateTime now = now();
        int failures = jdbc.sql("""
                UPDATE identity.staff_credential SET failed_attempts = failed_attempts + 1, updated_at = :now
                WHERE user_id = :id RETURNING failed_attempts""")
                .param("id", userId).param("now", now).query(Integer.class).single();
        if (failures < maxFailures) {
            return Optional.empty();
        }
        OffsetDateTime until = now.plus(lock);
        jdbc.sql("""
                UPDATE identity.staff_credential SET failed_attempts = 0, locked_until = :until, updated_at = :now
                WHERE user_id = :id""")
                .param("id", userId).param("until", until).param("now", now).update();
        return Optional.of(until);
    }

    public void clearFailures(UUID userId) {
        jdbc.sql("UPDATE identity.staff_credential SET failed_attempts = 0, locked_until = NULL WHERE user_id = :id")
                .param("id", userId).update();
    }

    public void setPassword(UUID userId, String passwordHash) {
        OffsetDateTime now = now();
        jdbc.sql("""
                UPDATE identity.staff_credential SET password_hash = :hash, password_changed_at = :now,
                    failed_attempts = 0, locked_until = NULL, version = version + 1, updated_at = :now,
                    updated_by = :id
                WHERE user_id = :id""")
                .param("id", userId).param("hash", passwordHash).param("now", now).update();
    }

    /** Sets or clears the deactivation, checking the version read by the admin. */
    public boolean setDeactivated(UUID userId, boolean deactivated, long expectedVersion, UUID by) {
        OffsetDateTime now = now();
        return jdbc.sql("""
                UPDATE identity.staff_credential SET deactivated_at = :at, version = version + 1,
                    updated_at = :now, updated_by = :by
                WHERE user_id = :id AND version = :version""")
                .param("id", userId).param("at", deactivated ? now : null).param("now", now).param("by", by)
                .param("version", expectedVersion)
                .update() == 1;
    }

    /** Bumps the version (role change), checking the version read by the admin. */
    public boolean touch(UUID userId, long expectedVersion, UUID by) {
        OffsetDateTime now = now();
        return jdbc.sql("""
                UPDATE identity.staff_credential SET version = version + 1, updated_at = :now, updated_by = :by
                WHERE user_id = :id AND version = :version""")
                .param("id", userId).param("now", now).param("by", by).param("version", expectedVersion)
                .update() == 1;
    }

    /** Creates a single-use link token and returns its plain value (only its hash is stored). */
    public String issueToken(UUID userId, String purpose, Duration validity, UUID by) {
        String token = Secrets.token(32);
        OffsetDateTime now = now();
        jdbc.sql("""
                INSERT INTO identity.staff_token (id, user_id, purpose, token_hash, expires_at, created_at, created_by)
                VALUES (:id, :user, :purpose, :hash, :expires, :now, :by)""")
                .param("id", Ids.newId()).param("user", userId).param("purpose", purpose)
                .param("hash", Secrets.sha256(token)).param("expires", now.plus(validity)).param("now", now)
                .param("by", by)
                .update();
        return token;
    }

    public Optional<Token> findToken(String token) {
        return jdbc.sql("""
                SELECT id, user_id, purpose, expires_at, used_at FROM identity.staff_token
                WHERE token_hash = :hash FOR UPDATE""")
                .param("hash", Secrets.sha256(token))
                .query((rs, n) -> new Token(rs.getObject("id", UUID.class), rs.getObject("user_id", UUID.class),
                        rs.getString("purpose"), rs.getObject("expires_at", OffsetDateTime.class),
                        rs.getObject("used_at", OffsetDateTime.class)))
                .optional();
    }

    /** Marks every open link token of the user as used. */
    public void useTokens(UUID userId) {
        jdbc.sql("UPDATE identity.staff_token SET used_at = :now WHERE user_id = :id AND used_at IS NULL")
                .param("id", userId).param("now", now()).update();
    }

    public boolean anyActivePlatformAdmin() {
        return jdbc.sql("""
                SELECT EXISTS (SELECT 1 FROM identity.role_assignment a
                    JOIN identity.staff_credential c ON c.user_id = a.user_id
                    JOIN identity.app_user u ON u.id = a.user_id
                    WHERE a.role = 'platform-admin' AND a.revoked_at IS NULL AND c.deactivated_at IS NULL
                      AND u.status = 'active')""")
                .query(Boolean.class).single();
    }

    private OffsetDateTime now() {
        return OffsetDateTime.now(clock).withOffsetSameInstant(ZoneOffset.UTC);
    }
}
