import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rise_api/api.dart';

import 'api_client.dart';
import 'gateway.dart';
import 'problem.dart';

/// Where the app stands with the signed-in user. The router redirects from it.
sealed class AuthState {
  const AuthState();
}

class AuthChecking extends AuthState {
  const AuthChecking();
}

class SignedOut extends AuthState {
  const SignedOut({this.reason});

  /// Why the previous session ended (shown as a banner on the sign-in screen).
  final RiseProblem? reason;
}

/// A new account that still needs its first name (CUS-1 criterion 6).
class ProfileNeeded extends AuthState {
  const ProfileNeeded(this.me);
  final Me me;
}

class SignedIn extends AuthState {
  const SignedIn(this.me, {this.until});
  final Me me;

  /// When the stored session ends without use (merchant: "remembered 30 days").
  final DateTime? until;
}

/// Signed in to the core, but not allowed into this app (merchant without a store role).
class NoAccess extends AuthState {
  const NoAccess(this.target);
  final String target;
}

class UpdateRequired extends AuthState {
  const UpdateRequired({this.minimumVersion});
  final String? minimumVersion;
}

/// What differs between the apps' sign-in. The core still decides who may sign in.
class AuthPolicy {
  const AuthPolicy({required this.asksFirstName, this.admits});

  /// Customer app: a new account gives only the first name.
  final bool asksFirstName;

  /// Who this app lets in after /me; null lets every signed-in user in.
  final bool Function(Me me)? admits;

  static const customer = AuthPolicy(asksFirstName: true);
  static const courier = AuthPolicy(asksFirstName: false);
  static final merchant = AuthPolicy(asksFirstName: false, admits: hasMerchantRole);

  static bool hasMerchantRole(Me me) => me.roles.any(
        (g) => g.role == Role.merchantOwner || g.role == Role.storeManager || g.role == Role.storeStaff,
      );
}

final authGatewayProvider = Provider<AuthGateway>((ref) => throw UnimplementedError('Override authGatewayProvider'));
final authPolicyProvider = Provider<AuthPolicy>((ref) => AuthPolicy.customer);

final authControllerProvider = NotifierProvider<AuthController, AuthState>(AuthController.new);

class AuthController extends Notifier<AuthState> {
  StreamSubscription<ClientEvent>? _events;

  AuthGateway get _gateway => ref.read(authGatewayProvider);
  AuthPolicy get _policy => ref.read(authPolicyProvider);

  @override
  AuthState build() {
    _events = _gateway.events.listen(_onEvent);
    ref.onDispose(() => _events?.cancel());
    Future.microtask(restore);
    return const AuthChecking();
  }

  void _onEvent(ClientEvent event) {
    switch (event) {
      case UpdateRequiredEvent():
        state = const UpdateRequired();
      case SessionEnded(:final problem):
        state = SignedOut(reason: problem);
    }
  }

  /// On start: check the minimum version, then reopen a stored session.
  Future<void> restore() async {
    final config = await _gateway.appConfig();
    if (config != null && compareVersions(_gateway.app.version, config.minimumVersion) < 0) {
      state = UpdateRequired(minimumVersion: config.minimumVersion);
      return;
    }
    try {
      final me = await _gateway.restore();
      state = me == null ? const SignedOut() : await _stateFor(me, target: me.phone ?? me.email ?? '');
    } on RiseProblem catch (p) {
      state = p.code == ProblemCode.updateRequired ? const UpdateRequired() : SignedOut(reason: p);
    }
  }

  Future<AuthState> _stateFor(Me me, {required String target}) async {
    final admits = _policy.admits;
    if (admits != null && !admits(me)) {
      await _gateway.signOut();
      return NoAccess(target);
    }
    if (_policy.asksFirstName && !me.profileComplete) return ProfileNeeded(me);
    return SignedIn(me, until: await _gateway.sessionUntil());
  }

  /// Called by the code screen after a successful verification.
  Future<void> signedIn(Session session, {required String target}) async {
    state = await _stateFor(session.user, target: target);
  }

  void profileCompleted(Me me) {
    state = SignedIn(me);
  }

  void noAccess(String target) => state = NoAccess(target);

  void updateRequired() => state = const UpdateRequired();

  /// Back to the sign-in screen (after "no access", or to use another number).
  void restart() => state = const SignedOut();

  Future<void> signOut() async {
    await _gateway.signOut();
    state = const SignedOut();
  }
}
