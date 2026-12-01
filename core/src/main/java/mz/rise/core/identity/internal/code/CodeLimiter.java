package mz.rise.core.identity.internal.code;

import java.time.Duration;
import java.util.concurrent.TimeUnit;

import mz.rise.core.identity.internal.Secrets;
import mz.rise.core.identity.internal.SignInTarget;
import mz.rise.core.platform.api.ErrorCode;
import mz.rise.core.platform.api.RiseException;
import mz.rise.core.platform.api.SettingKey;
import mz.rise.core.platform.api.Settings;

import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;

/**
 * BR-2 limits kept in Redis (shared by every core instance): at most N code requests per
 * window, a minimum wait between requests, and the lock after too many wrong codes.
 * Keys hold a hash of the target, never the phone number or email.
 */
@Component
public class CodeLimiter {

    private final StringRedisTemplate redis;
    private final Settings settings;

    public CodeLimiter(StringRedisTemplate redis, Settings settings) {
        this.redis = redis;
        this.settings = settings;
    }

    /** Refuses the request when the target is locked, asked too recently or too often; otherwise counts it. */
    public void acceptRequest(SignInTarget target) {
        String id = key(target);
        long locked = ttl("otp:lock:" + id);
        if (locked > 0) {
            throw RiseException.retryAfter(ErrorCode.AUTH_CODE_LOCKED, locked).withStatus(HttpStatus.TOO_MANY_REQUESTS);
        }
        long wait = ttl("otp:resend:" + id);
        if (wait > 0) {
            throw RiseException.retryAfter(ErrorCode.AUTH_RESEND_TOO_SOON, wait);
        }
        String countKey = "otp:count:" + id;
        String count = redis.opsForValue().get(countKey);
        int max = settings.intValue(SettingKey.AUTH_CODE_MAX_REQUESTS);
        if (count != null && Integer.parseInt(count) >= max) {
            throw RiseException.retryAfter(ErrorCode.AUTH_TOO_MANY_REQUESTS, Math.max(1, ttl(countKey)));
        }
        Long now = redis.opsForValue().increment(countKey);
        if (now != null && now == 1) {
            redis.expire(countKey, settings.duration(SettingKey.AUTH_CODE_REQUEST_WINDOW));
        }
        Duration resend = settings.duration(SettingKey.AUTH_CODE_RESEND_INTERVAL);
        redis.opsForValue().set("otp:resend:" + id, "1", resend);
    }

    /** Seconds until verification is unlocked, or 0. */
    public long lockedFor(SignInTarget target) {
        return Math.max(0, ttl("otp:lock:" + key(target)));
    }

    public void lock(SignInTarget target, Duration duration) {
        redis.opsForValue().set("otp:lock:" + key(target), "1", duration);
    }

    private long ttl(String key) {
        Long seconds = redis.getExpire(key, TimeUnit.SECONDS);
        return seconds == null ? -2 : seconds;
    }

    public static String key(SignInTarget target) {
        return Secrets.sha256("rise-otp:" + target.value()).substring(0, 32);
    }
}
