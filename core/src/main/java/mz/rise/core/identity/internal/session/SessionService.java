package mz.rise.core.identity.internal.session;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.Base64;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import mz.rise.core.identity.internal.Secrets;
import mz.rise.core.identity.internal.UserRepository;
import mz.rise.core.identity.internal.UserRepository.User;
import mz.rise.core.identity.internal.token.TokenService;
import mz.rise.core.platform.api.ErrorCode;
import mz.rise.core.platform.api.Ids;
import mz.rise.core.platform.api.RiseException;
import mz.rise.core.platform.api.SettingKey;
import mz.rise.core.platform.api.Settings;

import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

/**
 * Sessions and refresh tokens. A session is bound to the device that signed in. Refresh
 * tokens are opaque ({@code <session>.<secret>}), stored as a hash, valid 30 days (12 hours
 * for staff) and replaced on every use; presenting a replaced token again revokes the
 * whole session (AUTH_REFRESH_REUSED).
 */
@Service
public class SessionService {

    public static final Duration REFRESH_LIFETIME = Duration.ofDays(30);
    public static final Duration STAFF_REFRESH_LIFETIME = Duration.ofHours(12);
    public static final String STAFF_APP = "admin";

    /** The device that signs in, as sent by the app. */
    public record DeviceInfo(String installationId, String platform, String appVersion) {
    }

    /** New token pair. */
    public record Tokens(UUID sessionId, UUID userId, String accessToken, Instant accessExpiresAt,
            String refreshToken, Instant refreshExpiresAt) {
    }

    private record SessionRow(UUID id, UUID userId, String app, String refreshHash, OffsetDateTime expiresAt,
            OffsetDateTime lastActivityAt, OffsetDateTime revokedAt) {
    }

    private final JdbcClient jdbc;
    private final TokenService tokens;
    private final UserRepository users;
    private final SessionCache cache;
    private final Settings settings;
    private final TransactionTemplate tx;
    private final Clock clock;

    public SessionService(JdbcClient jdbc, TokenService tokens, UserRepository users, SessionCache cache,
            Settings settings, TransactionTemplate tx, Clock clock) {
        this.jdbc = jdbc;
        this.tokens = tokens;
        this.users = users;
        this.cache = cache;
        this.settings = settings;
        this.tx = tx;
        this.clock = clock;
    }

    /** Opens a session for the user on the device and app. */
    public Tokens open(UUID userId, String app, DeviceInfo device) {
        OffsetDateTime now = now();
        UUID deviceId = jdbc.sql("""
                INSERT INTO identity.device (id, user_id, app, installation_id, platform, app_version, last_seen_at,
                    version, created_at, updated_at, created_by, updated_by)
                VALUES (:id, :user, :app, :installation, :platform, :version, :now, 0, :now, :now, :user, :user)
                ON CONFLICT (user_id, app, installation_id) DO UPDATE SET platform = EXCLUDED.platform,
                    app_version = EXCLUDED.app_version, last_seen_at = EXCLUDED.last_seen_at,
                    updated_at = EXCLUDED.updated_at, version = identity.device.version + 1
                RETURNING id""")
                .param("id", Ids.newId()).param("user", userId).param("app", app)
                .param("installation", device.installationId()).param("platform", device.platform())
                .param("version", device.appVersion()).param("now", now)
                .query(UUID.class).single();
        UUID sessionId = Ids.newId();
        String refresh = newRefreshToken(sessionId);
        OffsetDateTime expires = now.plus(lifetime(app));
        jdbc.sql("""
                INSERT INTO identity.session (id, user_id, device_id, app, refresh_token_hash, expires_at,
                    last_activity_at, created_at, updated_at)
                VALUES (:id, :user, :device, :app, :hash, :expires, :now, :now, :now)""")
                .param("id", sessionId).param("user", userId).param("device", deviceId).param("app", app)
                .param("hash", Secrets.sha256(refresh)).param("expires", expires).param("now", now)
                .update();
        return tokens(sessionId, userId, app, refresh, expires);
    }

    /** Exchanges a refresh token for a new pair (rotation). */
    public Tokens refresh(String refreshToken) {
        UUID sessionId = sessionIdOf(refreshToken).orElseThrow(() -> RiseException.of(ErrorCode.AUTH_REFRESH_INVALID));
        SessionRow session = find(sessionId).orElseThrow(() -> RiseException.of(ErrorCode.AUTH_REFRESH_INVALID));
        OffsetDateTime now = now();
        if (session.revokedAt() != null || !session.expiresAt().isAfter(now)) {
            throw RiseException.of(ErrorCode.AUTH_REFRESH_INVALID);
        }
        if (!Secrets.sameHash(session.refreshHash(), refreshToken)) {
            revoke(sessionId, "refresh-reused");
            throw RiseException.of(ErrorCode.AUTH_REFRESH_REUSED);
        }
        User user = users.findById(session.userId()).orElseThrow(() -> RiseException.of(ErrorCode.AUTH_REFRESH_INVALID));
        if (!user.isActive()) {
            revoke(sessionId, "blocked");
            throw RiseException.of(ErrorCode.AUTH_USER_BLOCKED).withStatus(org.springframework.http.HttpStatus.UNAUTHORIZED);
        }
        if (STAFF_APP.equals(session.app())) {
            Duration inactivity = settings.duration(SettingKey.AUTH_STAFF_INACTIVITY);
            if (session.lastActivityAt().plus(inactivity).isBefore(now)) {
                revoke(sessionId, "inactivity");
                throw RiseException.of(ErrorCode.AUTH_REFRESH_INVALID);
            }
            if (isStaffDeactivated(user.id())) {
                revoke(sessionId, "deactivated");
                throw RiseException.of(ErrorCode.AUTH_USER_BLOCKED)
                        .withStatus(org.springframework.http.HttpStatus.UNAUTHORIZED);
            }
        }
        String next = newRefreshToken(sessionId);
        OffsetDateTime expires = now.plus(lifetime(session.app()));
        int updated = jdbc.sql("""
                UPDATE identity.session SET refresh_token_hash = :next, expires_at = :expires, updated_at = :now
                WHERE id = :id AND refresh_token_hash = :current AND revoked_at IS NULL""")
                .param("next", Secrets.sha256(next)).param("expires", expires).param("now", now)
                .param("id", sessionId).param("current", session.refreshHash())
                .update();
        if (updated != 1) {
            // another request rotated it first: the same token was used twice
            revoke(sessionId, "refresh-reused");
            throw RiseException.of(ErrorCode.AUTH_REFRESH_REUSED);
        }
        return tokens(sessionId, session.userId(), session.app(), next, expires);
    }

    public void revoke(UUID sessionId, String reason) {
        tx.executeWithoutResult(s -> jdbc.sql("""
                UPDATE identity.session SET revoked_at = :now, revoked_reason = :reason, updated_at = :now
                WHERE id = :id AND revoked_at IS NULL""")
                .param("id", sessionId).param("reason", reason).param("now", now())
                .update());
        cache.evict(sessionId);
    }

    /** Ends every session of the user (deactivation, block, password change). */
    public void revokeAll(UUID userId, String reason) {
        List<UUID> ids = jdbc.sql("""
                UPDATE identity.session SET revoked_at = :now, revoked_reason = :reason, updated_at = :now
                WHERE user_id = :user AND revoked_at IS NULL RETURNING id""")
                .param("user", userId).param("reason", reason).param("now", now())
                .query(UUID.class).list();
        ids.forEach(cache::evict);
    }

    private boolean isStaffDeactivated(UUID userId) {
        return jdbc.sql("SELECT deactivated_at IS NOT NULL FROM identity.staff_credential WHERE user_id = :id")
                .param("id", userId).query(Boolean.class).optional().orElse(true);
    }

    private Optional<SessionRow> find(UUID id) {
        return jdbc.sql("""
                SELECT id, user_id, app, refresh_token_hash, expires_at, last_activity_at, revoked_at
                FROM identity.session WHERE id = :id""")
                .param("id", id)
                .query((rs, n) -> new SessionRow(rs.getObject("id", UUID.class), rs.getObject("user_id", UUID.class),
                        rs.getString("app"), rs.getString("refresh_token_hash"),
                        rs.getObject("expires_at", OffsetDateTime.class),
                        rs.getObject("last_activity_at", OffsetDateTime.class),
                        rs.getObject("revoked_at", OffsetDateTime.class)))
                .optional();
    }

    private Tokens tokens(UUID sessionId, UUID userId, String app, String refresh, OffsetDateTime refreshExpires) {
        TokenService.Issued access = tokens.accessToken(userId, sessionId, app);
        return new Tokens(sessionId, userId, access.token(), access.expiresAt(), refresh, refreshExpires.toInstant());
    }

    private static Duration lifetime(String app) {
        return STAFF_APP.equals(app) ? STAFF_REFRESH_LIFETIME : REFRESH_LIFETIME;
    }

    private static String newRefreshToken(UUID sessionId) {
        java.nio.ByteBuffer id = java.nio.ByteBuffer.allocate(16);
        id.putLong(sessionId.getMostSignificantBits()).putLong(sessionId.getLeastSignificantBits());
        return Base64.getUrlEncoder().withoutPadding().encodeToString(id.array()) + "." + Secrets.token(32);
    }

    static Optional<UUID> sessionIdOf(String refreshToken) {
        if (refreshToken == null) {
            return Optional.empty();
        }
        int dot = refreshToken.indexOf('.');
        if (dot <= 0) {
            return Optional.empty();
        }
        try {
            java.nio.ByteBuffer id = java.nio.ByteBuffer.wrap(Base64.getUrlDecoder().decode(refreshToken.substring(0, dot)));
            if (id.remaining() != 16) {
                return Optional.empty();
            }
            return Optional.of(new UUID(id.getLong(), id.getLong()));
        } catch (IllegalArgumentException e) {
            return Optional.empty();
        }
    }

    private OffsetDateTime now() {
        return OffsetDateTime.now(clock).withOffsetSameInstant(ZoneOffset.UTC);
    }
}
