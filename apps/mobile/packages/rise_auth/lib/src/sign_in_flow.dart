import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rise_api/api.dart';

import 'auth_state.dart';
import 'problem.dart';

/// The state of one sign-in attempt, across the target and code screens.
class SignInFlowState {
  const SignInFlowState({
    this.target,
    this.isEmail = false,
    this.channel,
    this.codeLength = 4,
    this.resendAfterSeconds = 0,
    this.resendReady = false,
    this.sendSerial = 0,
    this.requesting = false,
    this.verifying = false,
    this.requestProblem,
    this.verifyProblem,
    this.lockedSeconds,
    this.lockSerial = 0,
    this.expired = false,
    this.waitSeconds,
  });

  /// The normalised target the code went to (`+258…` or a lower-case email).
  final String? target;
  final bool isEmail;
  final CodeChannel? channel;
  final int codeLength;
  final int resendAfterSeconds;
  final bool resendReady;

  /// Grows on every code sent, so countdowns restart.
  final int sendSerial;
  final bool requesting;
  final bool verifying;

  /// Shown on the target screen (invalid number, too many requests, network).
  final RiseProblem? requestProblem;

  /// Shown on the code screen (wrong code, blocked, network).
  final RiseProblem? verifyProblem;

  /// While set, code entry is locked and counts down (AUTH_CODE_LOCKED).
  final int? lockedSeconds;
  final int lockSerial;
  final bool expired;

  /// AUTH_TOO_MANY_REQUESTS / AUTH_RESEND_TOO_SOON: how long until another code can be asked.
  final int? waitSeconds;

  bool get locked => lockedSeconds != null;

  SignInFlowState copyWith({
    String? target,
    bool? isEmail,
    CodeChannel? channel,
    int? codeLength,
    int? resendAfterSeconds,
    bool? resendReady,
    int? sendSerial,
    bool? requesting,
    bool? verifying,
    RiseProblem? Function()? requestProblem,
    RiseProblem? Function()? verifyProblem,
    int? Function()? lockedSeconds,
    int? lockSerial,
    bool? expired,
    int? Function()? waitSeconds,
  }) =>
      SignInFlowState(
        target: target ?? this.target,
        isEmail: isEmail ?? this.isEmail,
        channel: channel ?? this.channel,
        codeLength: codeLength ?? this.codeLength,
        resendAfterSeconds: resendAfterSeconds ?? this.resendAfterSeconds,
        resendReady: resendReady ?? this.resendReady,
        sendSerial: sendSerial ?? this.sendSerial,
        requesting: requesting ?? this.requesting,
        verifying: verifying ?? this.verifying,
        requestProblem: requestProblem != null ? requestProblem() : this.requestProblem,
        verifyProblem: verifyProblem != null ? verifyProblem() : this.verifyProblem,
        lockedSeconds: lockedSeconds != null ? lockedSeconds() : this.lockedSeconds,
        lockSerial: lockSerial ?? this.lockSerial,
        expired: expired ?? this.expired,
        waitSeconds: waitSeconds != null ? waitSeconds() : this.waitSeconds,
      );
}

final signInFlowProvider = NotifierProvider<SignInFlowController, SignInFlowState>(SignInFlowController.new);

/// Asks for codes and checks them; maps every Problem code of the contract to a state.
/// The core decides validity, limits and locks; this only shows what it said.
class SignInFlowController extends Notifier<SignInFlowState> {
  @override
  SignInFlowState build() => const SignInFlowState();

  AuthController get _auth => ref.read(authControllerProvider.notifier);

  /// Target screen: send the first code. True when the code screen should open.
  Future<bool> requestCode(String target, {required bool isEmail}) async {
    state = SignInFlowState(isEmail: isEmail, requesting: true, target: target);
    return _send(target, isEmail: isEmail, channel: null);
  }

  /// Code screen: send again (same channel), or force SMS ("Receber por SMS").
  Future<bool> resend({bool sms = false}) async {
    final target = state.target;
    if (target == null) return false;
    state = state.copyWith(requesting: true, verifyProblem: () => null);
    return _send(target, isEmail: state.isEmail, channel: sms ? CodeChannel.sms : null);
  }

  Future<bool> _send(String target, {required bool isEmail, required CodeChannel? channel}) async {
    try {
      final sent = await ref.read(authGatewayProvider).requestCode(target, channel: channel);
      state = state.copyWith(
        target: sent.target,
        isEmail: isEmail,
        channel: sent.channel,
        codeLength: sent.codeLength,
        resendAfterSeconds: sent.resendAfterSeconds,
        resendReady: sent.resendAfterSeconds <= 0,
        sendSerial: state.sendSerial + 1,
        requesting: false,
        requestProblem: () => null,
        verifyProblem: () => null,
        lockedSeconds: () => null,
        expired: false,
        waitSeconds: () => null,
      );
      return true;
    } on RiseProblem catch (p) {
      if (p.code == ProblemCode.updateRequired) _auth.updateRequired();
      // AUTH_CODE_LOCKED can also answer a request during the 5-minute lock.
      final locked = p.code == ProblemCode.codeLocked;
      final wait = (p.code == ProblemCode.tooManyRequests || p.code == ProblemCode.resendTooSoon || locked)
          ? (p.retryAfterSeconds ?? (locked ? 300 : 30))
          : null;
      state = state.copyWith(
        lockedSeconds: locked ? () => wait : null,
        lockSerial: locked ? state.lockSerial + 1 : null,
        requesting: false,
        requestProblem: () => p,
        waitSeconds: () => wait,
        resendReady: wait == null ? state.resendReady : false,
        resendAfterSeconds: wait ?? state.resendAfterSeconds,
        sendSerial: wait == null ? state.sendSerial : state.sendSerial + 1,
      );
      return false;
    }
  }

  void resendReady() => state = state.copyWith(resendReady: true, waitSeconds: () => null);

  void waitOver() => state = state.copyWith(waitSeconds: () => null, requestProblem: () => null);

  void lockOver() =>
      state = state.copyWith(
        lockedSeconds: () => null,
        waitSeconds: () => null,
        expired: true,
        resendReady: true,
        verifyProblem: () => null,
      );

  void clearVerifyProblem() {
    if (state.verifyProblem != null) state = state.copyWith(verifyProblem: () => null);
  }

  /// Checks the code. True on success (the auth state then moves on).
  /// A wrong code is cleared; after a network failure the code stays for a retry.
  Future<bool> verify(String code) async {
    final target = state.target;
    if (target == null || state.verifying || state.locked) return false;
    state = state.copyWith(verifying: true, verifyProblem: () => null);
    try {
      final session = await ref.read(authGatewayProvider).verifyCode(target, code);
      state = state.copyWith(verifying: false);
      await _auth.signedIn(session, target: target);
      return true;
    } on RiseProblem catch (p) {
      switch (p.code) {
        case ProblemCode.codeLocked:
          state = state.copyWith(
            verifying: false,
            verifyProblem: () => p,
            lockedSeconds: () => p.retryAfterSeconds ?? 300,
            lockSerial: state.lockSerial + 1,
          );
        case ProblemCode.codeExpired:
          state = state.copyWith(verifying: false, verifyProblem: () => p, expired: true, resendReady: true);
        case ProblemCode.noAccess:
          state = state.copyWith(verifying: false);
          _auth.noAccess(target);
        case ProblemCode.updateRequired:
          state = state.copyWith(verifying: false);
          _auth.updateRequired();
        default:
          state = state.copyWith(verifying: false, verifyProblem: () => p);
      }
      return false;
    }
  }
}
