import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rise_api/api.dart';
import 'package:rise_auth/rise_auth.dart';

const app = RiseAppInfo(kind: AppKind.customer, version: '0.2.0', storeUrl: 'https://example.invalid');

Map<String, dynamic> sessionJson(String access, String refresh) => {
      'accessToken': access,
      'accessExpiresAt': '2026-12-01T12:15:00Z',
      'refreshToken': refresh,
      'refreshExpiresAt': '2026-12-31T12:00:00Z',
      'user': {
        'id': '0190a3c4-0000-7000-8000-000000000001',
        'firstName': 'Ana',
        'language': 'pt',
        'profileComplete': true,
        'roles': <Object>[],
        'permissions': <Object>[],
      },
    };

StoredSession stored({String access = 'a1', String refresh = 'r1'}) => StoredSession(
      accessToken: access,
      accessExpiresAt: DateTime.utc(2026, 12, 1, 12, 15),
      refreshToken: refresh,
      refreshExpiresAt: DateTime.utc(2026, 12, 31),
    );

http.Response json(int status, Object body) =>
    http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});

void main() {
  final now = DateTime.utc(2026, 12, 1, 12);

  test('every request sends X-App, Accept-Language and the bearer token', () async {
    late http.Request seen;
    final client = RiseApiClient(
      basePath: 'https://api.test/api/v1',
      app: app,
      store: MemoryTokenStore(stored()),
      now: () => now,
      httpClient: MockClient((r) async {
        seen = r;
        return json(200, sessionJson('a1', 'r1')['user'] as Object);
      }),
    );
    await MeApi(client).getMe();
    expect(seen.headers['X-App'], 'customer/0.2.0');
    expect(seen.headers['Accept-Language'], 'pt');
    expect(seen.headers['Authorization'], 'Bearer a1');
  });

  test('a 401 refreshes once with rotation and retries; concurrent calls share the refresh', () async {
    var refreshes = 0;
    final store = MemoryTokenStore(stored());
    final client = RiseApiClient(
      basePath: 'https://api.test/api/v1',
      app: app,
      store: store,
      now: () => now,
      httpClient: MockClient((r) async {
        if (r.url.path.endsWith('/auth/refresh')) {
          refreshes++;
          expect(jsonDecode(r.body)['refreshToken'], 'r1');
          await Future<void>.delayed(const Duration(milliseconds: 10));
          return json(200, sessionJson('a2', 'r2'));
        }
        if (r.headers['Authorization'] == 'Bearer a1') {
          return json(401, {'type': 't', 'title': 't', 'status': 401, 'code': 'AUTH_REQUIRED'});
        }
        return json(200, sessionJson('a2', 'r2')['user'] as Object);
      }),
    );
    final results = await Future.wait([MeApi(client).getMe(), MeApi(client).getMe()]);
    expect(results.every((m) => m?.firstName == 'Ana'), isTrue);
    expect(refreshes, 1);
    expect(store.session?.refreshToken, 'r2');
  });

  test('a reused refresh token ends the session', () async {
    final store = MemoryTokenStore(stored(access: 'old'));
    final client = RiseApiClient(
      basePath: 'https://api.test/api/v1',
      app: app,
      store: store,
      now: () => now,
      httpClient: MockClient((r) async {
        if (r.url.path.endsWith('/auth/refresh')) {
          return json(401, {'type': 't', 'title': 't', 'status': 401, 'code': 'AUTH_REFRESH_REUSED'});
        }
        return json(401, {'type': 't', 'title': 't', 'status': 401, 'code': 'AUTH_REQUIRED'});
      }),
    );
    final ended = client.events.first;
    await expectLater(MeApi(client).getMe(), throwsA(isA<ApiException>()));
    final event = await ended;
    expect(event, isA<SessionEnded>());
    expect((event as SessionEnded).problem.code, ProblemCode.refreshReused);
    expect(store.session, isNull);
  });

  test('APP_UPDATE_REQUIRED (426) is announced', () async {
    final client = RiseApiClient(
      basePath: 'https://api.test/api/v1',
      app: app,
      store: MemoryTokenStore(),
      httpClient: MockClient(
        (r) async => json(426, {'type': 't', 'title': 't', 'status': 426, 'code': 'APP_UPDATE_REQUIRED'}),
      ),
    );
    final event = client.events.first;
    await expectLater(
      AuthApi(client).requestCode(CodeRequest(target: '+258841234567', app: AppKind.customer)),
      throwsA(isA<ApiException>()),
    );
    expect(await event, isA<UpdateRequiredEvent>());
  });

  test('no network becomes a NETWORK problem and marks the app offline', () async {
    final client = RiseApiClient(
      basePath: 'https://api.test/api/v1',
      app: app,
      store: MemoryTokenStore(),
      httpClient: MockClient((r) async => throw http.ClientException('no route')),
    );
    final gateway = ApiAuthGateway(client);
    await expectLater(
      gateway.requestCode('+258841234567'),
      throwsA(isA<RiseProblem>().having((p) => p.code, 'code', ProblemCode.network)),
    );
    expect(client.online.value, isFalse);
  });

  test('problems keep the code, detail, retryAfterSeconds and attemptsLeft', () {
    final p = RiseProblem.from(ApiException(
      400,
      jsonEncode({'code': 'AUTH_CODE_INVALID', 'status': 400, 'detail': 'Código errado.', 'attemptsLeft': 2}),
    ));
    expect(p.code, ProblemCode.codeInvalid);
    expect(p.attemptsLeft, 2);
    expect(p.detail, 'Código errado.');
    final locked = RiseProblem.from(ApiException(423, jsonEncode({'code': 'AUTH_CODE_LOCKED', 'retryAfterSeconds': 300})));
    expect(locked.retryAfterSeconds, 300);
  });

  test('verify stores the session bound to one installation id', () async {
    final store = MemoryTokenStore();
    String? installation;
    final client = RiseApiClient(
      basePath: 'https://api.test/api/v1',
      app: app,
      store: store,
      httpClient: MockClient((r) async {
        installation = (jsonDecode(r.body)['device'] as Map)['installationId'] as String;
        return json(200, sessionJson('a1', 'r1'));
      }),
    );
    final gateway = ApiAuthGateway(client);
    await gateway.verifyCode('+258841234567', '4821');
    final first = installation;
    await gateway.verifyCode('+258841234567', '4821');
    expect(installation, first);
    expect(store.session?.refreshToken, 'r1');
  });

  test('versions compare numerically', () {
    expect(compareVersions('0.10.0', '0.9.3'), 1);
    expect(compareVersions('0.2.0', '0.2.0+5'), 0);
    expect(compareVersions('0.1.9', '0.2'), -1);
  });

  test('redirects follow the auth state', () {
    expect(riseRedirect(const AuthChecking(), '/'), RiseRoutes.loading);
    expect(riseRedirect(const SignedOut(), '/sign-in/code'), isNull);
    expect(riseRedirect(const SignedOut(), '/'), RiseRoutes.signIn);
    expect(riseRedirect(const UpdateRequired(), '/sign-in'), RiseRoutes.update);
    expect(riseRedirect(const NoAccess('+258841234567'), '/sign-in/code'), RiseRoutes.noAccess);
  });
}
