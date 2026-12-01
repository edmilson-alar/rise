import 'dart:convert';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The tokens of the signed-in user, plus the last known user for opening offline.
class StoredSession {
  const StoredSession({
    required this.accessToken,
    required this.accessExpiresAt,
    required this.refreshToken,
    required this.refreshExpiresAt,
    this.userJson,
  });

  final String accessToken;
  final DateTime accessExpiresAt;
  final String refreshToken;
  final DateTime refreshExpiresAt;
  final Map<String, dynamic>? userJson;

  /// Refresh a little before the access token runs out, so calls do not bounce on 401.
  bool accessExpiringAt(DateTime now) => !now.isBefore(accessExpiresAt.subtract(const Duration(seconds: 30)));
  bool refreshExpiredAt(DateTime now) => !now.isBefore(refreshExpiresAt);

  StoredSession withUser(Map<String, dynamic>? user) => StoredSession(
        accessToken: accessToken,
        accessExpiresAt: accessExpiresAt,
        refreshToken: refreshToken,
        refreshExpiresAt: refreshExpiresAt,
        userJson: user,
      );

  Map<String, dynamic> toJson() => {
        'accessToken': accessToken,
        'accessExpiresAt': accessExpiresAt.toUtc().toIso8601String(),
        'refreshToken': refreshToken,
        'refreshExpiresAt': refreshExpiresAt.toUtc().toIso8601String(),
        if (userJson != null) 'user': userJson,
      };

  static StoredSession? fromJson(Map<String, dynamic> json) {
    try {
      return StoredSession(
        accessToken: json['accessToken'] as String,
        accessExpiresAt: DateTime.parse(json['accessExpiresAt'] as String),
        refreshToken: json['refreshToken'] as String,
        refreshExpiresAt: DateTime.parse(json['refreshExpiresAt'] as String),
        userJson: json['user'] as Map<String, dynamic>?,
      );
    } on Object {
      return null;
    }
  }
}

/// Where the session and the installation id live on the device.
abstract interface class TokenStore {
  Future<StoredSession?> read();
  Future<void> write(StoredSession session);
  Future<void> clear();

  /// A random id created once per installation; sessions are bound to it.
  Future<String> installationId();
}

String newInstallationId() {
  final r = Random.secure();
  return List.generate(16, (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
}

/// Keystore (Android) / Keychain (iOS) storage.
class SecureTokenStore implements TokenStore {
  SecureTokenStore([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static const _sessionKey = 'rise.session';
  static const _installationKey = 'rise.installationId';

  @override
  Future<StoredSession?> read() async {
    final raw = await _storage.read(key: _sessionKey);
    if (raw == null) return null;
    try {
      return StoredSession.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> write(StoredSession session) => _storage.write(key: _sessionKey, value: jsonEncode(session.toJson()));

  @override
  Future<void> clear() => _storage.delete(key: _sessionKey);

  @override
  Future<String> installationId() async {
    final existing = await _storage.read(key: _installationKey);
    if (existing != null) return existing;
    final id = newInstallationId();
    await _storage.write(key: _installationKey, value: id);
    return id;
  }
}

/// For tests and previews.
class MemoryTokenStore implements TokenStore {
  MemoryTokenStore([this.session]);

  StoredSession? session;
  String? _installationId;

  @override
  Future<StoredSession?> read() async => session;

  @override
  Future<void> write(StoredSession session) async => this.session = session;

  @override
  Future<void> clear() async => session = null;

  @override
  Future<String> installationId() async => _installationId ??= newInstallationId();
}
