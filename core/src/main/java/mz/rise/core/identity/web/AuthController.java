package mz.rise.core.identity.web;

import mz.rise.contract.api.AuthApi;
import mz.rise.contract.model.CodeChannel;
import mz.rise.contract.model.CodeRequest;
import mz.rise.contract.model.CodeSent;
import mz.rise.contract.model.CodeVerify;
import mz.rise.contract.model.GuestSession;
import mz.rise.contract.model.GuestStart;
import mz.rise.contract.model.RefreshRequest;
import mz.rise.contract.model.Session;
import mz.rise.contract.model.StaffChallenge;
import mz.rise.contract.model.StaffLogin;
import mz.rise.contract.model.StaffPasswordReset;
import mz.rise.contract.model.StaffSetPassword;
import mz.rise.contract.model.StaffVerify;
import mz.rise.core.identity.api.OneTimeCodeSender.Channel;
import mz.rise.core.identity.internal.UserRepository;
import mz.rise.core.identity.internal.session.SessionService;
import mz.rise.core.identity.internal.session.SessionService.Tokens;
import mz.rise.core.identity.internal.signin.CodeSignIn;
import mz.rise.core.identity.internal.staff.StaffSignIn;
import mz.rise.core.identity.internal.token.TokenService;
import mz.rise.core.platform.api.ErrorCode;
import mz.rise.core.platform.api.Ids;
import mz.rise.core.platform.api.RiseException;
import mz.rise.core.platform.api.security.AuthenticatedEndpoint;
import mz.rise.core.platform.api.security.CallerScope;
import mz.rise.core.platform.api.security.Callers;
import mz.rise.core.platform.api.security.PublicEndpoint;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.RestController;

/** Sign-in for every app (CUS-1, CUS-2, COU-2, ADM-1), token refresh and sign-out. */
@RestController
class AuthController implements AuthApi {

    private final CodeSignIn codeSignIn;
    private final StaffSignIn staffSignIn;
    private final SessionService sessions;
    private final TokenService tokens;
    private final UserRepository users;
    private final ApiMapper mapper;

    AuthController(CodeSignIn codeSignIn, StaffSignIn staffSignIn, SessionService sessions, TokenService tokens,
            UserRepository users, ApiMapper mapper) {
        this.codeSignIn = codeSignIn;
        this.staffSignIn = staffSignIn;
        this.sessions = sessions;
        this.tokens = tokens;
        this.users = users;
        this.mapper = mapper;
    }

    @Override
    @PublicEndpoint
    public ResponseEntity<CodeSent> requestCode(CodeRequest request) {
        Channel requested = request.getChannel() == CodeChannel.SMS ? Channel.SMS : null;
        CodeSignIn.CodeSent sent = codeSignIn.request(request.getTarget(), requested, request.getApp().getValue(),
                ApiMapper.language());
        return ResponseEntity.status(HttpStatus.ACCEPTED).body(new CodeSent()
                .target(sent.target())
                .channel(CodeChannel.fromValue(sent.channel().code()))
                .codeLength(sent.codeLength())
                .expiresInSeconds((int) sent.expiresInSeconds())
                .resendAfterSeconds((int) sent.resendAfterSeconds()));
    }

    @Override
    @PublicEndpoint
    public ResponseEntity<Session> verifyCode(CodeVerify request) {
        CodeSignIn.SignedIn signedIn = codeSignIn.verify(request.getTarget(), request.getCode(),
                request.getApp().getValue(), ApiMapper.device(request.getDevice()), request.getGuestToken(),
                ApiMapper.language());
        return ResponseEntity.ok(mapper.session(signedIn.tokens(), signedIn.user(), signedIn.isNewUser()));
    }

    @Override
    @PublicEndpoint
    public ResponseEntity<GuestSession> startGuestSession(GuestStart request) {
        var guestId = Ids.newId();
        return ResponseEntity.ok(new GuestSession()
                .guestId(guestId)
                .guestToken(tokens.guestToken(guestId).token()));
    }

    @Override
    @PublicEndpoint
    public ResponseEntity<StaffChallenge> staffLogin(StaffLogin request) {
        StaffSignIn.Challenge challenge = staffSignIn.login(request.getEmail(), request.getPassword());
        return ResponseEntity.ok(new StaffChallenge()
                .challengeId(challenge.challengeId())
                .sentTo(challenge.sentTo())
                .codeLength(challenge.codeLength())
                .expiresInSeconds((int) challenge.expiresInSeconds()));
    }

    @Override
    @PublicEndpoint
    public ResponseEntity<Session> staffVerify(StaffVerify request) {
        StaffSignIn.SignedIn signedIn = staffSignIn.verify(request.getChallengeId(), request.getCode(),
                ApiMapper.device(request.getDevice()));
        return ResponseEntity.ok(mapper.session(signedIn.tokens(), signedIn.user(), false));
    }

    @Override
    @PublicEndpoint
    public ResponseEntity<Void> staffPasswordReset(StaffPasswordReset request) {
        staffSignIn.requestPasswordReset(request.getEmail());
        return ResponseEntity.status(HttpStatus.ACCEPTED).build();
    }

    @Override
    @PublicEndpoint
    public ResponseEntity<Void> staffSetPassword(StaffSetPassword request) {
        staffSignIn.setPassword(request.getToken(), request.getPassword());
        return ResponseEntity.noContent().build();
    }

    @Override
    @PublicEndpoint
    public ResponseEntity<Session> refreshSession(RefreshRequest request) {
        Tokens next = sessions.refresh(request.getRefreshToken());
        var user = users.findById(next.userId()).orElseThrow(() -> RiseException.of(ErrorCode.AUTH_REFRESH_INVALID));
        return ResponseEntity.ok(mapper.session(next, user, null));
    }

    @Override
    @AuthenticatedEndpoint
    public ResponseEntity<Void> logout() {
        CallerScope caller = Callers.require();
        sessions.revoke(caller.sessionId(), "logout");
        return ResponseEntity.noContent().build();
    }
}
