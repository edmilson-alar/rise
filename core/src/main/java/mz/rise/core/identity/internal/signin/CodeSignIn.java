package mz.rise.core.identity.internal.signin;

import java.time.Clock;
import java.util.Optional;
import java.util.Set;

import mz.rise.core.identity.api.GuestSignedIn;
import mz.rise.core.identity.api.OneTimeCodeSender.Channel;
import mz.rise.core.identity.internal.SignInTarget;
import mz.rise.core.identity.internal.UserRepository;
import mz.rise.core.identity.internal.UserRepository.User;
import mz.rise.core.identity.internal.code.CodeDelivery;
import mz.rise.core.identity.internal.code.CodeLimiter;
import mz.rise.core.identity.internal.code.OneTimeCodes;
import mz.rise.core.identity.internal.session.SessionService;
import mz.rise.core.identity.internal.session.SessionService.DeviceInfo;
import mz.rise.core.identity.internal.session.SessionService.Tokens;
import mz.rise.core.identity.internal.token.TokenService;
import mz.rise.core.platform.api.ErrorCode;
import mz.rise.core.platform.api.RiseException;
import mz.rise.core.platform.api.SettingKey;
import mz.rise.core.platform.api.Settings;
import mz.rise.core.platform.api.security.Role;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

/**
 * Sign-in with a phone or email and a one-time code (CUS-1, COU-2, merchant users).
 * Customer and courier apps create the account when the target is new; the merchant apps
 * only admit users holding a merchant role; blocked or deleted users are refused (BR-4).
 */
@Service
public class CodeSignIn {

    private static final Logger log = LoggerFactory.getLogger(CodeSignIn.class);
    private static final Set<String> CODE_APPS = Set.of("customer", "courier", "merchant", "merchant-portal");
    private static final Set<String> MERCHANT_APPS = Set.of("merchant", "merchant-portal");

    /** What the app shows after a code was sent. */
    public record CodeSent(String target, Channel channel, int codeLength, long expiresInSeconds,
            long resendAfterSeconds) {
    }

    public record SignedIn(Tokens tokens, User user, boolean isNewUser) {
    }

    private final CodeLimiter limiter;
    private final OneTimeCodes codes;
    private final CodeDelivery delivery;
    private final UserRepository users;
    private final SessionService sessions;
    private final TokenService tokens;
    private final Settings settings;
    private final ApplicationEventPublisher events;
    private final TransactionTemplate tx;
    private final Clock clock;

    public CodeSignIn(CodeLimiter limiter, OneTimeCodes codes, CodeDelivery delivery, UserRepository users,
            SessionService sessions, TokenService tokens, Settings settings, ApplicationEventPublisher events,
            TransactionTemplate tx, Clock clock) {
        this.limiter = limiter;
        this.codes = codes;
        this.delivery = delivery;
        this.users = users;
        this.sessions = sessions;
        this.tokens = tokens;
        this.settings = settings;
        this.events = events;
        this.tx = tx;
        this.clock = clock;
    }

    public CodeSent request(String rawTarget, Channel requested, String app, String language) {
        requireCodeApp(app);
        SignInTarget target = SignInTarget.parse(rawTarget);
        limiter.acceptRequest(target);
        int length = settings.intValue(SettingKey.AUTH_CODE_LENGTH);
        Channel first = CodeDelivery.channels(target, requested).getFirst();
        OneTimeCodes.Issued issued = codes.issue(target, OneTimeCodes.PURPOSE_SIGN_IN, app, first, length, null);
        Channel used = delivery.send(app, target, requested, issued.code(), language);
        if (used != first) {
            codes.recordChannel(issued.id(), used);
        }
        return new CodeSent(target.value(), used, length,
                settings.duration(SettingKey.AUTH_CODE_VALIDITY).toSeconds(),
                settings.duration(SettingKey.AUTH_CODE_RESEND_INTERVAL).toSeconds());
    }

    public SignedIn verify(String rawTarget, String code, String app, DeviceInfo device, String guestToken,
            String language) {
        requireCodeApp(app);
        SignInTarget target = SignInTarget.parse(rawTarget);
        long locked = limiter.lockedFor(target);
        if (locked > 0) {
            throw RiseException.retryAfter(ErrorCode.AUTH_CODE_LOCKED, locked);
        }
        codes.verifyLatest(target, OneTimeCodes.PURPOSE_SIGN_IN, code, lock -> limiter.lock(target, lock));
        SignedIn result = tx.execute(s -> admit(target, app, device, language));
        if (guestToken != null && !guestToken.isBlank()) {
            tokens.verify(guestToken)
                    .filter(c -> TokenService.TYPE_GUEST.equals(c.type()))
                    .ifPresentOrElse(
                            c -> events.publishEvent(new GuestSignedIn(c.subject(), result.user().id(), clock.instant())),
                            () -> log.info("Ignoring an invalid guest token at sign-in"));
        }
        return result;
    }

    private SignedIn admit(SignInTarget target, String app, DeviceInfo device, String language) {
        Optional<User> existing = users.findByTarget(target);
        boolean isNew = false;
        User user;
        if (existing.isPresent()) {
            user = existing.get();
            if (!user.isActive()) {
                throw RiseException.of(ErrorCode.AUTH_USER_BLOCKED);
            }
        } else {
            if (MERCHANT_APPS.contains(app)) {
                throw RiseException.of(ErrorCode.AUTH_NO_ACCESS);
            }
            user = users.create(target.isPhone() ? target.value() : null, target.isPhone() ? null : target.value(),
                    "", null, language, null);
            isNew = true;
        }
        if (MERCHANT_APPS.contains(app)
                && users.grants(user.id()).stream().noneMatch(g -> g.role().isMerchant())) {
            throw RiseException.of(ErrorCode.AUTH_NO_ACCESS);
        }
        if ("customer".equals(app) && !users.hasActiveRole(user.id(), Role.CUSTOMER)) {
            users.addRole(user.id(), Role.CUSTOMER, null, Set.of(), user.id());
        }
        users.markSignedIn(user.id());
        Tokens issued = sessions.open(user.id(), app, device);
        return new SignedIn(issued, users.findById(user.id()).orElseThrow(), isNew);
    }

    private static void requireCodeApp(String app) {
        if (!CODE_APPS.contains(app)) {
            // Rise Admin signs in with email, password and code (POST /auth/staff/login)
            throw RiseException.of(ErrorCode.AUTH_NO_ACCESS);
        }
    }
}
