import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:rise_api/api.dart';

import 'problem.dart';
import 'token_store.dart';

/// Which app is calling, sent on every request as `X-App: <app>/<version>`.
class RiseAppInfo {
  const RiseAppInfo({required this.kind, required this.version, required this.storeUrl});

  final AppKind kind;
  final String version;

  /// Where "Atualizar a app" sends the user.
  final String storeUrl;

  String get header => '${kind.value}/$version';
}

/// Something the client noticed that the auth state must react to.
sealed class ClientEvent {
  const ClientEvent();
}

/// The session cannot continue (refresh refused, reused, user blocked).
class SessionEnded extends ClientEvent {
  const SessionEnded(this.problem);
  final RiseProblem problem;
}

/// The core answered 426 APP_UPDATE_REQUIRED.
class UpdateRequiredEvent extends ClientEvent {
  const UpdateRequiredEvent();
}

/// The generated client plus what every Rise call needs: `X-App`, `Accept-Language`,
/// the bearer token, refresh with rotation (one refresh at a time), a 15 s timeout and
/// an online flag for the offline banner.
class RiseApiClient extends ApiClient {
  RiseApiClient({
    required super.basePath,
    required this.app,
    required this.store,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 15),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now {
    if (httpClient != null) client = httpClient;
  }

  final RiseAppInfo app;
  final TokenStore store;
  final Duration timeout;
  final DateTime Function() _now;

  /// `pt` or `en`; the core answers `detail` in this language.
  String language = 'pt';

  /// False after a request failed for lack of network, true again after the next answer.
  final ValueNotifier<bool> online = ValueNotifier(true);

  final _events = StreamController<ClientEvent>.broadcast();
  Stream<ClientEvent> get events => _events.stream;

  StoredSession? _session;
  bool _loaded = false;
  Future<StoredSession?>? _refreshing;

  Future<StoredSession?> currentSession() async {
    if (!_loaded) {
      _session = await store.read();
      _loaded = true;
    }
    return _session;
  }

  Future<void> saveSession(Session s) async {
    _session = StoredSession(
      accessToken: s.accessToken,
      accessExpiresAt: s.accessExpiresAt,
      refreshToken: s.refreshToken,
      refreshExpiresAt: s.refreshExpiresAt,
      userJson: s.user.toJson(),
    );
    _loaded = true;
    await store.write(_session!);
  }

  Future<void> saveUser(Me me) async {
    final s = await currentSession();
    if (s == null) return;
    _session = s.withUser(me.toJson());
    await store.write(_session!);
  }

  Future<void> clearSession() async {
    _session = null;
    _loaded = true;
    await store.clear();
  }

  static bool _isPublic(String path) => path.startsWith('/public/') || (path.startsWith('/auth/') && path != '/auth/logout');

  @override
  Future<http.Response> invokeAPI(
    String path,
    String method,
    List<QueryParam> queryParams,
    Object? body,
    Map<String, String> headerParams,
    Map<String, String> formParams,
    String? contentType,
  ) async {
    final public = _isPublic(path);

    Future<http.Response> send() async {
      final headers = {...headerParams, 'X-App': app.header, 'Accept-Language': language};
      if (!public) {
        var s = await currentSession();
        if (s != null && s.accessExpiringAt(_now())) s = await refresh();
        if (s != null) headers['Authorization'] = 'Bearer ${s.accessToken}';
      }
      try {
        final response = await super
            .invokeAPI(path, method, queryParams, body, headers, formParams, contentType)
            .timeout(timeout);
        online.value = true;
        return response;
      } on TimeoutException {
        online.value = false;
        throw const RiseProblem.network();
      } on ApiException catch (e) {
        if (e.innerException != null) {
          online.value = false;
          throw const RiseProblem.network();
        }
        rethrow;
      }
    }

    var response = await send();
    if (response.statusCode == 426) _events.add(const UpdateRequiredEvent());
    if (response.statusCode == 401 && !public && (await currentSession()) != null) {
      final refreshed = await refresh(force: true);
      if (refreshed != null) response = await send();
    }
    return response;
  }

  /// Exchanges the refresh token for a new pair. Concurrent callers share one refresh,
  /// because the old token is single-use (a reuse would revoke the whole session).
  Future<StoredSession?> refresh({bool force = false}) {
    final running = _refreshing;
    if (running != null) return running;
    final future = _doRefresh(force).whenComplete(() => _refreshing = null);
    _refreshing = future;
    return future;
  }

  Future<StoredSession?> _doRefresh(bool force) async {
    final s = await currentSession();
    if (s == null) return null;
    if (!force && !s.accessExpiringAt(_now())) return s;
    if (s.refreshExpiredAt(_now())) {
      await _end(const RiseProblem(status: 401, code: ProblemCode.refreshInvalid));
      return null;
    }
    try {
      final next = await AuthApi(this).refreshSession(RefreshRequest(refreshToken: s.refreshToken));
      if (next == null) return null;
      await saveSession(next);
      return _session;
    } on ApiException catch (e) {
      final p = RiseProblem.from(e);
      if (p.status == 401 || p.status == 403) {
        await _end(p);
        return null;
      }
      throw p;
    }
  }

  Future<void> _end(RiseProblem p) async {
    await clearSession();
    _events.add(SessionEnded(p));
  }
}
