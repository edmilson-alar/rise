/// A fake core for widget tests, golden images and previews of the Rise apps.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:rise_api/api.dart';

import 'rise_auth.dart';

Me fakeMe({
  String firstName = 'Ana',
  bool profileComplete = true,
  List<Role> roles = const [],
  String? phone = '+258841234567',
  String? email,
}) =>
    Me(
      id: '0190a3c4-0000-7000-8000-000000000001',
      firstName: profileComplete ? firstName : '',
      phone: phone,
      email: email,
      language: Language.pt,
      profileComplete: profileComplete,
      roles: [for (final r in roles) RoleGrant(role: r)],
      permissions: const [],
    );

Session fakeSession(Me me, {bool isNewUser = false, Duration refreshFor = const Duration(days: 30)}) {
  final now = DateTime.utc(2026, 12, 1, 12);
  return Session(
    accessToken: 'access-token',
    accessExpiresAt: now.add(const Duration(minutes: 15)),
    refreshToken: 'refresh-token',
    refreshExpiresAt: now.add(refreshFor),
    isNewUser: isNewUser,
    user: me,
  );
}

RiseProblem fakeProblem(String code, {int status = 400, String? detail, int? retryAfterSeconds, int? attemptsLeft}) =>
    RiseProblem(
      status: status,
      code: code,
      detail: detail,
      retryAfterSeconds: retryAfterSeconds,
      attemptsLeft: attemptsLeft,
    );

/// Answers like the core would; override the callbacks to script a scenario.
class FakeAuthGateway implements AuthGateway {
  FakeAuthGateway({
    RiseAppInfo? app,
    this.restored,
    this.minimumVersion = '0.1.0',
    this.goodCode = '4821',
    Me? signsInAs,
    this.isNewUser = false,
  })  : app = app ?? RiseAppInfo(kind: AppKind.customer, version: '0.2.0', storeUrl: 'https://example.invalid'),
        signsInAs = signsInAs ?? fakeMe();

  @override
  final RiseAppInfo app;

  /// The user of a stored session (null: nobody signed in on this device).
  Me? restored;
  String minimumVersion;
  String goodCode;
  Me signsInAs;
  bool isNewUser;
  DateTime? until = DateTime.utc(2026, 12, 31, 12);

  final ValueNotifier<bool> onlineNotifier = ValueNotifier(true);
  final StreamController<ClientEvent> eventsController = StreamController.broadcast();

  final List<(String, CodeChannel?)> requests = [];
  final List<String> attempts = [];
  int signOuts = 0;

  /// Scripted answers; when null the defaults below apply.
  Future<CodeSent> Function(String target, CodeChannel? channel)? onRequest;
  Future<Session> Function(String target, String code)? onVerify;
  Future<Me> Function(String firstName)? onUpdateName;

  int _wrong = 0;

  @override
  ValueListenable<bool> get online => onlineNotifier;

  @override
  Stream<ClientEvent> get events => eventsController.stream;

  @override
  Future<CodeSent> requestCode(String target, {CodeChannel? channel}) async {
    requests.add((target, channel));
    if (onRequest != null) return onRequest!(target, channel);
    final email = target.contains('@');
    return CodeSent(
      target: email ? target.toLowerCase() : target,
      channel: email ? CodeChannel.email : (channel ?? CodeChannel.whatsapp),
      codeLength: 4,
      expiresInSeconds: 300,
      resendAfterSeconds: 30,
    );
  }

  @override
  Future<Session> verifyCode(String target, String code) async {
    attempts.add(code);
    if (onVerify != null) return onVerify!(target, code);
    if (code == goodCode) return fakeSession(signsInAs, isNewUser: isNewUser);
    _wrong++;
    if (_wrong >= 3) {
      throw fakeProblem(ProblemCode.codeLocked, status: 423, retryAfterSeconds: 300);
    }
    throw fakeProblem(ProblemCode.codeInvalid, attemptsLeft: 3 - _wrong);
  }

  @override
  Future<Me?> restore() async => restored;

  @override
  Future<Me> updateFirstName(String firstName) async {
    if (onUpdateName != null) return onUpdateName!(firstName);
    return fakeMe(firstName: firstName);
  }

  @override
  Future<DateTime?> sessionUntil() async => until;

  @override
  Future<void> signOut() async => signOuts++;

  @override
  Future<AppConfig?> appConfig() async =>
      AppConfig(app: app.kind, minimumVersion: minimumVersion, latestVersion: app.version);
}
