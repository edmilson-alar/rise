package mz.rise.core.identity.internal.staff;

import java.time.Clock;
import java.time.Duration;
import java.time.OffsetDateTime;
import java.util.Optional;
import java.util.UUID;

import mz.rise.core.identity.api.EmailSender;
import mz.rise.core.identity.api.EmailSender.EmailMessage;
import mz.rise.core.identity.api.OneTimeCodeSender;
import mz.rise.core.identity.api.OneTimeCodeSender.Channel;
import mz.rise.core.identity.api.OneTimeCodeSender.CodeMessage;
import mz.rise.core.identity.internal.SignInTarget;
import mz.rise.core.identity.internal.UserRepository;
import mz.rise.core.identity.internal.UserRepository.User;
import mz.rise.core.identity.internal.code.OneTimeCodes;
import mz.rise.core.identity.internal.session.SessionService;
import mz.rise.core.identity.internal.session.SessionService.DeviceInfo;
import mz.rise.core.identity.internal.session.SessionService.Tokens;
import mz.rise.core.identity.internal.staff.StaffCredentials.Credential;
import mz.rise.core.platform.api.ErrorCode;
import mz.rise.core.platform.api.RiseException;
import mz.rise.core.platform.api.SettingKey;
import mz.rise.core.platform.api.Settings;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

/**
 * Staff sign-in (ADM-1): email and Argon2id password, then a 6-digit code sent by email.
 * Too many wrong passwords lock the account; invitation and reset links set the password.
 */
@Service
public class StaffSignIn {

    private static final Logger log = LoggerFactory.getLogger(StaffSignIn.class);

    public static final int CODE_LENGTH = 6;
    public static final int MIN_PASSWORD_LENGTH = 12;
    public static final int MAX_PASSWORD_LENGTH = 256;
    public static final Duration INVITATION_VALIDITY = Duration.ofHours(72);
    public static final Duration RESET_VALIDITY = Duration.ofHours(1);

    public record Challenge(UUID challengeId, String sentTo, int codeLength, long expiresInSeconds) {
    }

    public record SignedIn(Tokens tokens, User user) {
    }

    private final UserRepository users;
    private final StaffCredentials credentials;
    private final OneTimeCodes codes;
    private final OneTimeCodeSender codeSender;
    private final EmailSender emails;
    private final SessionService sessions;
    private final PasswordEncoder passwords;
    private final Settings settings;
    private final TransactionTemplate tx;
    private final Clock clock;
    private final String adminUrl;
    private final String dummyHash;

    public StaffSignIn(UserRepository users, StaffCredentials credentials, OneTimeCodes codes,
            OneTimeCodeSender codeSender, EmailSender emails, SessionService sessions, PasswordEncoder passwords,
            Settings settings, TransactionTemplate tx, Clock clock,
            @Value("${rise.admin-url:http://localhost:5174}") String adminUrl) {
        this.users = users;
        this.credentials = credentials;
        this.codes = codes;
        this.codeSender = codeSender;
        this.emails = emails;
        this.sessions = sessions;
        this.passwords = passwords;
        this.settings = settings;
        this.tx = tx;
        this.clock = clock;
        this.adminUrl = adminUrl.endsWith("/") ? adminUrl.substring(0, adminUrl.length() - 1) : adminUrl;
        this.dummyHash = passwords.encode("rise-dummy-password-for-timing");
    }

    /** Step 1: email and password. On success a code is emailed and a challenge returned. */
    public Challenge login(String rawEmail, String password) {
        Optional<User> found = findStaffUser(rawEmail);
        Optional<Credential> credential = found.flatMap(u -> credentials.find(u.id()));
        if (credential.isEmpty() || credential.get().passwordHash() == null) {
            passwords.matches(password == null ? "" : password, dummyHash);
            throw RiseException.of(ErrorCode.AUTH_BAD_CREDENTIALS);
        }
        User user = found.get();
        Credential cred = credential.get();
        OffsetDateTime now = OffsetDateTime.now(clock);
        if (cred.lockedUntil() != null && cred.lockedUntil().isAfter(now)) {
            throw RiseException.retryAfter(ErrorCode.AUTH_ACCOUNT_LOCKED,
                    Duration.between(now, cred.lockedUntil()).toSeconds());
        }
        if (password == null || !passwords.matches(password, cred.passwordHash())) {
            Duration lock = settings.duration(SettingKey.AUTH_STAFF_LOCKOUT_DURATION);
            Optional<OffsetDateTime> locked = credentials.recordFailure(user.id(),
                    settings.intValue(SettingKey.AUTH_STAFF_LOCKOUT_FAILURES), lock);
            if (locked.isPresent()) {
                log.warn("Staff account {} locked after too many wrong passwords", user.id());
                throw RiseException.retryAfter(ErrorCode.AUTH_ACCOUNT_LOCKED, lock.toSeconds());
            }
            throw RiseException.of(ErrorCode.AUTH_BAD_CREDENTIALS);
        }
        if (!user.isActive() || cred.deactivated()) {
            throw RiseException.of(ErrorCode.AUTH_USER_BLOCKED);
        }
        if (users.grants(user.id()).stream().noneMatch(g -> g.role().isStaff())) {
            throw RiseException.of(ErrorCode.AUTH_NO_ACCESS);
        }
        credentials.clearFailures(user.id());
        SignInTarget target = SignInTarget.email(user.email());
        OneTimeCodes.Issued issued = codes.issue(target, OneTimeCodes.PURPOSE_STAFF, SessionService.STAFF_APP,
                Channel.EMAIL, CODE_LENGTH, user.id());
        codeSender.send(new CodeMessage(SessionService.STAFF_APP, Channel.EMAIL, target.value(), issued.code(),
                user.language()));
        return new Challenge(issued.id(), target.masked(), CODE_LENGTH,
                settings.duration(SettingKey.AUTH_CODE_VALIDITY).toSeconds());
    }

    /** Step 2: the emailed code. */
    public SignedIn verify(UUID challengeId, String code, DeviceInfo device) {
        UUID userId = codes.verifyChallenge(challengeId, code);
        User user = users.findById(userId).orElseThrow(() -> RiseException.of(ErrorCode.AUTH_CHALLENGE_INVALID));
        Credential cred = credentials.find(userId).orElseThrow(() -> RiseException.of(ErrorCode.AUTH_CHALLENGE_INVALID));
        OffsetDateTime now = OffsetDateTime.now(clock);
        if (cred.lockedUntil() != null && cred.lockedUntil().isAfter(now)) {
            throw RiseException.retryAfter(ErrorCode.AUTH_ACCOUNT_LOCKED,
                    Duration.between(now, cred.lockedUntil()).toSeconds());
        }
        if (!user.isActive() || cred.deactivated()) {
            throw RiseException.of(ErrorCode.AUTH_USER_BLOCKED);
        }
        return tx.execute(s -> {
            users.markSignedIn(userId);
            Tokens tokens = sessions.open(userId, SessionService.STAFF_APP, device);
            return new SignedIn(tokens, users.findById(userId).orElseThrow());
        });
    }

    /** Emails a reset link when the address belongs to active staff; silent otherwise. */
    public void requestPasswordReset(String rawEmail) {
        Optional<User> found;
        try {
            found = findStaffUser(rawEmail);
        } catch (RiseException e) {
            return;
        }
        found.filter(User::isActive).ifPresent(user -> credentials.find(user.id())
                .filter(c -> !c.deactivated())
                .ifPresent(c -> {
                    String token = credentials.issueToken(user.id(), StaffCredentials.PASSWORD_RESET, RESET_VALIDITY,
                            user.id());
                    emails.send(new EmailMessage("staff-password-reset", user.email(), user.firstName(),
                            link(token), user.language()));
                }));
    }

    /** Sets the password from an invitation or reset link; ends every session of the user. */
    public void setPassword(String token, String password) {
        if (password == null || password.length() < MIN_PASSWORD_LENGTH) {
            throw RiseException.of(ErrorCode.AUTH_PASSWORD_WEAK);
        }
        if (password.length() > MAX_PASSWORD_LENGTH) {
            throw RiseException.invalidFields(java.util.List.of(
                    new RiseException.FieldProblem("password", "at most " + MAX_PASSWORD_LENGTH + " characters")));
        }
        String hash = passwords.encode(password);
        tx.executeWithoutResult(s -> {
            StaffCredentials.Token link = credentials.findToken(token == null ? "" : token)
                    .orElseThrow(() -> RiseException.of(ErrorCode.AUTH_LINK_INVALID));
            if (link.usedAt() != null || !link.expiresAt().isAfter(OffsetDateTime.now(clock))) {
                throw RiseException.of(ErrorCode.AUTH_LINK_INVALID);
            }
            User user = users.findById(link.userId()).orElseThrow(() -> RiseException.of(ErrorCode.AUTH_LINK_INVALID));
            Credential cred = credentials.find(user.id()).orElseThrow(() -> RiseException.of(ErrorCode.AUTH_LINK_INVALID));
            if (!user.isActive() || cred.deactivated()) {
                throw RiseException.of(ErrorCode.AUTH_LINK_INVALID);
            }
            credentials.setPassword(user.id(), hash);
            credentials.useTokens(user.id());
            sessions.revokeAll(user.id(), "password-changed");
        });
    }

    String link(String token) {
        return adminUrl + "/set-password?token=" + token;
    }

    private Optional<User> findStaffUser(String rawEmail) {
        SignInTarget email;
        try {
            email = SignInTarget.email(rawEmail);
        } catch (RiseException e) {
            throw RiseException.of(ErrorCode.AUTH_BAD_CREDENTIALS);
        }
        return users.findByEmail(email.value());
    }
}
