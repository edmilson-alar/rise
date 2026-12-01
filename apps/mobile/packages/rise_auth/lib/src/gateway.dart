import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:rise_api/api.dart';

import 'api_client.dart';
import 'problem.dart';

/// Everything the sign-in screens need from the core. The real one goes through the
/// generated `rise_api` client; tests use a fake.
abstract interface class AuthGateway {
  RiseAppInfo get app;
  ValueListenable<bool> get online;
  Stream<ClientEvent> get events;

  Future<CodeSent> requestCode(String target, {CodeChannel? channel});

  /// Signs in and stores the session. Returns the session (with `isNewUser`).
  Future<Session> verifyCode(String target, String code);

  /// The signed-in user from a stored session: fresh from GET /me, or the last saved
  /// copy when offline. Null when there is no session.
  Future<Me?> restore();

  Future<Me> updateFirstName(String firstName);

  /// When the stored session stops working without a refresh (30 days, 12 h for staff).
  Future<DateTime?> sessionUntil();

  Future<void> signOut();

  /// Minimum and latest version for this app; null when it could not be checked.
  Future<AppConfig?> appConfig();
}

class ApiAuthGateway implements AuthGateway {
  ApiAuthGateway(this.client);

  final RiseApiClient client;

  @override
  RiseAppInfo get app => client.app;

  @override
  ValueListenable<bool> get online => client.online;

  @override
  Stream<ClientEvent> get events => client.events;

  AuthApi get _auth => AuthApi(client);
  MeApi get _me => MeApi(client);

  Future<T> _call<T>(Future<T?> Function() f) async {
    try {
      final result = await f();
      if (result == null) throw const RiseProblem(status: 0, code: ProblemCode.unknown);
      return result;
    } on Object catch (e) {
      throw RiseProblem.from(e);
    }
  }

  @override
  Future<CodeSent> requestCode(String target, {CodeChannel? channel}) =>
      _call(() => _auth.requestCode(CodeRequest(target: target, channel: channel, app: app.kind)));

  @override
  Future<Session> verifyCode(String target, String code) async {
    final device = Device(
      installationId: await client.store.installationId(),
      platform: defaultTargetPlatform == TargetPlatform.iOS ? DevicePlatformEnum.ios : DevicePlatformEnum.android,
      appVersion: app.version,
    );
    final session = await _call(
      () => _auth.verifyCode(CodeVerify(target: target, code: code, app: app.kind, device: device)),
    );
    await client.saveSession(session);
    return session;
  }

  @override
  Future<Me?> restore() async {
    final stored = await client.currentSession();
    if (stored == null) return null;
    try {
      final me = await _call(_me.getMe);
      await client.saveUser(me);
      return me;
    } on RiseProblem catch (p) {
      if (p.isNetwork && stored.userJson != null) return Me.fromJson(stored.userJson);
      if (p.status == 401) return null;
      rethrow;
    }
  }

  @override
  Future<Me> updateFirstName(String firstName) async {
    final me = await _call(() => _me.updateMe(MeUpdate(firstName: firstName)));
    await client.saveUser(me);
    return me;
  }

  @override
  Future<DateTime?> sessionUntil() async => (await client.currentSession())?.refreshExpiresAt;

  @override
  Future<void> signOut() async {
    try {
      if (await client.currentSession() != null) await _auth.logout();
    } on Object {
      // Signing out works offline: the local session is removed either way.
    }
    await client.clearSession();
  }

  @override
  Future<AppConfig?> appConfig() async {
    try {
      return await PlatformApi(client).getAppConfig(app.kind);
    } on Object {
      return null;
    }
  }
}

/// `0.10.0` > `0.9.3`. Missing parts count as 0; anything after `+` or `-` is ignored.
int compareVersions(String a, String b) {
  List<int> parts(String v) => v.split(RegExp(r'[+-]')).first.split('.').map((p) => int.tryParse(p) ?? 0).toList();
  final x = parts(a), y = parts(b);
  for (var i = 0; i < 3; i++) {
    final d = (i < x.length ? x[i] : 0) - (i < y.length ? y[i] : 0);
    if (d != 0) return d.sign;
  }
  return 0;
}
