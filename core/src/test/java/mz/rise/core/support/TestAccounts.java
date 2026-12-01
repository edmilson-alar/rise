package mz.rise.core.support;

import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.concurrent.atomic.AtomicInteger;

import mz.rise.core.identity.internal.UserRepository;
import mz.rise.core.identity.internal.UserRepository.User;
import mz.rise.core.identity.internal.code.FakeEmailSender;
import mz.rise.core.identity.internal.code.FakeOneTimeCodeSender;
import mz.rise.core.identity.internal.session.SessionCache;
import mz.rise.core.identity.internal.session.SessionService;
import mz.rise.core.identity.internal.session.SessionService.DeviceInfo;
import mz.rise.core.identity.internal.session.SessionService.Tokens;
import mz.rise.core.identity.internal.staff.StaffCredentials;
import mz.rise.core.identity.internal.token.TokenService;
import mz.rise.core.platform.api.Ids;
import mz.rise.core.platform.api.security.Role;
import mz.rise.core.platform.internal.settings.SettingsService;

import org.springframework.boot.test.context.TestComponent;
import org.springframework.security.crypto.password.PasswordEncoder;

/** Creates users with roles and signed-in sessions for tests, and reads the fake codes. */
@TestComponent
public class TestAccounts {

    private static final AtomicInteger PHONE = new AtomicInteger((int) (System.nanoTime() % 1_000_000));

    public static final UUID MERCHANT = UUID.fromString("01938000-0000-7000-8000-00000000a001");
    public static final UUID STORE = UUID.fromString("01938000-0000-7000-8000-00000000b001");

    public record Account(User user, Tokens tokens) {

        public String token() {
            return tokens.accessToken();
        }

        public UUID id() {
            return user.id();
        }
    }

    private final UserRepository users;
    private final SessionService sessions;
    private final SessionCache sessionCache;
    private final SettingsService settings;
    private final StaffCredentials credentials;
    private final PasswordEncoder passwords;
    private final TokenService tokens;
    private final FakeOneTimeCodeSender codes;
    private final FakeEmailSender emails;

    public TestAccounts(UserRepository users, SessionService sessions, SessionCache sessionCache,
            SettingsService settings, StaffCredentials credentials, PasswordEncoder passwords, TokenService tokens,
            FakeOneTimeCodeSender codes, FakeEmailSender emails) {
        this.users = users;
        this.sessions = sessions;
        this.sessionCache = sessionCache;
        this.settings = settings;
        this.credentials = credentials;
        this.passwords = passwords;
        this.tokens = tokens;
        this.codes = codes;
        this.emails = emails;
    }

    /** A fresh valid Mozambican mobile number (prefix 84). */
    public static String newPhone() {
        return "+25884" + String.format("%07d", PHONE.incrementAndGet() % 10_000_000);
    }

    public static String newEmail() {
        return "user" + PHONE.incrementAndGet() + "@example.test";
    }

    /** A user holding the role (with merchant and store for merchant roles) and a session in a matching app. */
    public Account withRole(Role role) {
        if (role == Role.GUEST) {
            throw new IllegalArgumentException("use guestToken()");
        }
        User user;
        if (role.isStaff()) {
            user = users.create(null, newEmail(), "Staff", role.code(), "pt", null);
            credentials.create(user.id(), passwords.encode("test-only-password-123"), null);
        } else {
            user = users.create(newPhone(), null, "Test", role.code(), "pt", null);
        }
        UUID merchant = role.isMerchant() ? MERCHANT : null;
        Set<UUID> stores = role.hasStores() ? Set.of(STORE) : Set.of();
        users.addRole(user.id(), role, merchant, stores, null);
        return new Account(user, signIn(user.id(), appFor(role)));
    }

    public Tokens signIn(UUID userId, String app) {
        return sessions.open(userId, app, new DeviceInfo("test-" + Ids.newId(), "web", "0.2.0"));
    }

    public String guestToken() {
        return tokens.guestToken(Ids.newId()).token();
    }

    public String lastCode(String target) {
        return codes.lastCodeFor(target).orElseThrow(() -> new AssertionError("no code sent to " + target));
    }

    public String lastLinkToken(String email) {
        String link = emails.lastMessageTo(email).orElseThrow(() -> new AssertionError("no email to " + email)).link();
        return link.substring(link.indexOf("token=") + "token=".length());
    }

    public void resetCaches() {
        sessionCache.clear();
        settings.invalidate();
    }

    public static String appFor(Role role) {
        return switch (role.audience()) {
            case STAFF -> "admin";
            case MERCHANT -> "merchant";
            case COURIER -> "courier";
            default -> "customer";
        };
    }

    public static Map<String, Object> codeRequest(String target, String app) {
        return Map.of("target", target, "app", app);
    }

    public static Map<String, Object> codeVerify(String target, String code, String app) {
        return Map.of("target", target, "code", code, "app", app, "device", TestApi.device());
    }
}
