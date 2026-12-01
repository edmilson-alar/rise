package mz.rise.core.identity.internal.code;

import java.time.Clock;
import java.time.Duration;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.function.Consumer;
import java.util.UUID;

import mz.rise.core.identity.api.OneTimeCodeSender.Channel;
import mz.rise.core.identity.internal.Secrets;
import mz.rise.core.identity.internal.SignInTarget;
import mz.rise.core.platform.api.ErrorCode;
import mz.rise.core.platform.api.Ids;
import mz.rise.core.platform.api.RiseException;
import mz.rise.core.platform.api.SettingKey;
import mz.rise.core.platform.api.Settings;

import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Service;

/**
 * Issues and checks one-time codes ({@code identity.one_time_code}). Codes are stored as
 * hashes, expire after the validity setting and allow a few wrong attempts. Wrong attempts
 * are written immediately (not rolled back with the failed request).
 */
@Service
public class OneTimeCodes {

    public static final String PURPOSE_SIGN_IN = "sign-in";
    public static final String PURPOSE_STAFF = "staff-sign-in";

    /** A code that was issued. */
    public record Issued(UUID id, String code, OffsetDateTime expiresAt) {
    }

    /** Outcome of a wrong attempt. */
    public record Failure(int attemptsLeft) {
    }

    private record Row(UUID id, UUID userId, String codeHash, OffsetDateTime expiresAt, int attempts,
            OffsetDateTime consumedAt) {
    }

    private final JdbcClient jdbc;
    private final Settings settings;
    private final Clock clock;

    public OneTimeCodes(JdbcClient jdbc, Settings settings, Clock clock) {
        this.jdbc = jdbc;
        this.settings = settings;
        this.clock = clock;
    }

    /** Creates a new code for the target and retires the previous ones of the same purpose. */
    public Issued issue(SignInTarget target, String purpose, String app, Channel channel, int length, UUID userId) {
        OffsetDateTime now = now();
        jdbc.sql("""
                UPDATE identity.one_time_code SET consumed_at = :now
                WHERE target = :target AND purpose = :purpose AND consumed_at IS NULL""")
                .param("now", now).param("target", target.value()).param("purpose", purpose)
                .update();
        UUID id = Ids.newId();
        String code = Secrets.digits(length);
        OffsetDateTime expires = now.plus(settings.duration(SettingKey.AUTH_CODE_VALIDITY));
        jdbc.sql("""
                INSERT INTO identity.one_time_code (id, target, target_type, purpose, user_id, app, code_hash,
                    channel, expires_at, attempts, created_at)
                VALUES (:id, :target, :type, :purpose, :user, :app, :hash, :channel, :expires, 0, :now)""")
                .param("id", id).param("target", target.value()).param("type", target.type().code())
                .param("purpose", purpose).param("user", userId).param("app", app)
                .param("hash", hash(id, code)).param("channel", channel.code()).param("expires", expires)
                .param("now", now)
                .update();
        return new Issued(id, code, expires);
    }

    public void recordChannel(UUID id, Channel channel) {
        jdbc.sql("UPDATE identity.one_time_code SET channel = :channel WHERE id = :id")
                .param("id", id).param("channel", channel.code()).update();
    }

    /**
     * Checks the latest code of a target. Throws AUTH_CODE_INVALID (with attempts left),
     * AUTH_CODE_EXPIRED, or AUTH_CODE_LOCKED when the last attempt was used up.
     *
     * @param onLock called with the lock duration when the attempts are used up
     */
    public void verifyLatest(SignInTarget target, String purpose, String code, Consumer<Duration> onLock) {
        Row row = jdbc.sql("""
                SELECT id, user_id, code_hash, expires_at, attempts, consumed_at FROM identity.one_time_code
                WHERE target = :target AND purpose = :purpose ORDER BY created_at DESC, id DESC LIMIT 1""")
                .param("target", target.value()).param("purpose", purpose)
                .query(OneTimeCodes::row).optional()
                .orElseThrow(() -> RiseException.of(ErrorCode.AUTH_CODE_INVALID));
        check(row, code, onLock);
    }

    /**
     * Checks a staff challenge (the code row id). Unknown or used challenges are
     * AUTH_CHALLENGE_INVALID; after the last wrong attempt the challenge ends.
     *
     * @return the user the challenge was issued for
     */
    public UUID verifyChallenge(UUID challengeId, String code) {
        Row row = jdbc.sql("""
                SELECT id, user_id, code_hash, expires_at, attempts, consumed_at FROM identity.one_time_code
                WHERE id = :id AND purpose = :purpose""")
                .param("id", challengeId).param("purpose", PURPOSE_STAFF)
                .query(OneTimeCodes::row).optional()
                .orElseThrow(() -> RiseException.of(ErrorCode.AUTH_CHALLENGE_INVALID));
        if (row.consumedAt() != null) {
            throw RiseException.of(ErrorCode.AUTH_CHALLENGE_INVALID);
        }
        check(row, code, lock -> {
            throw RiseException.of(ErrorCode.AUTH_CHALLENGE_INVALID);
        });
        return row.userId();
    }

    private void check(Row row, String code, Consumer<Duration> onLock) {
        OffsetDateTime now = now();
        if (row.consumedAt() != null) {
            throw RiseException.of(ErrorCode.AUTH_CODE_INVALID);
        }
        if (!row.expiresAt().isAfter(now)) {
            throw RiseException.of(ErrorCode.AUTH_CODE_EXPIRED);
        }
        int max = settings.intValue(SettingKey.AUTH_CODE_MAX_ATTEMPTS);
        if (code == null || !Secrets.sameHash(row.codeHash(), row.id() + ":" + code.trim())) {
            int attempts = jdbc.sql("""
                    UPDATE identity.one_time_code SET attempts = attempts + 1 WHERE id = :id RETURNING attempts""")
                    .param("id", row.id()).query(Integer.class).single();
            if (attempts >= max) {
                Duration lock = settings.duration(SettingKey.AUTH_CODE_LOCK);
                jdbc.sql("""
                        UPDATE identity.one_time_code SET consumed_at = :now, locked_until = :until WHERE id = :id""")
                        .param("now", now).param("until", now.plus(lock)).param("id", row.id())
                        .update();
                onLock.accept(lock);
                throw RiseException.retryAfter(ErrorCode.AUTH_CODE_LOCKED, lock.toSeconds());
            }
            throw RiseException.attemptsLeft(ErrorCode.AUTH_CODE_INVALID, max - attempts);
        }
        int used = jdbc.sql("""
                UPDATE identity.one_time_code SET consumed_at = :now WHERE id = :id AND consumed_at IS NULL""")
                .param("now", now).param("id", row.id()).update();
        if (used != 1) {
            throw RiseException.of(ErrorCode.AUTH_CODE_INVALID);
        }
    }

    private static String hash(UUID id, String code) {
        return Secrets.sha256(id + ":" + code);
    }

    private static Row row(java.sql.ResultSet rs, int n) throws java.sql.SQLException {
        return new Row(rs.getObject("id", UUID.class), rs.getObject("user_id", UUID.class), rs.getString("code_hash"),
                rs.getObject("expires_at", OffsetDateTime.class), rs.getInt("attempts"),
                rs.getObject("consumed_at", OffsetDateTime.class));
    }

    private OffsetDateTime now() {
        return OffsetDateTime.now(clock).withOffsetSameInstant(ZoneOffset.UTC);
    }
}
