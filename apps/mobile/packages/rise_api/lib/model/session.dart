//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of rise_api;

class Session {
  /// Returns a new [Session] instance.
  Session({
    required this.accessToken,
    required this.accessExpiresAt,
    required this.refreshToken,
    required this.refreshExpiresAt,
    this.isNewUser,
    required this.user,
  });

  String accessToken;

  DateTime accessExpiresAt;

  String refreshToken;

  DateTime refreshExpiresAt;

  /// True when this sign-in created the account
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? isNewUser;

  Me user;

  @override
  bool operator ==(Object other) => identical(this, other) || other is Session &&
    other.accessToken == accessToken &&
    other.accessExpiresAt == accessExpiresAt &&
    other.refreshToken == refreshToken &&
    other.refreshExpiresAt == refreshExpiresAt &&
    other.isNewUser == isNewUser &&
    other.user == user;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (accessToken.hashCode) +
    (accessExpiresAt.hashCode) +
    (refreshToken.hashCode) +
    (refreshExpiresAt.hashCode) +
    (isNewUser == null ? 0 : isNewUser!.hashCode) +
    (user.hashCode);

  @override
  String toString() => 'Session[accessToken=$accessToken, accessExpiresAt=$accessExpiresAt, refreshToken=$refreshToken, refreshExpiresAt=$refreshExpiresAt, isNewUser=$isNewUser, user=$user]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'accessToken'] = this.accessToken;
      json[r'accessExpiresAt'] = this.accessExpiresAt.toUtc().toIso8601String();
      json[r'refreshToken'] = this.refreshToken;
      json[r'refreshExpiresAt'] = this.refreshExpiresAt.toUtc().toIso8601String();
    if (this.isNewUser != null) {
      json[r'isNewUser'] = this.isNewUser;
    } else {
      json[r'isNewUser'] = null;
    }
      json[r'user'] = this.user;
    return json;
  }

  /// Returns a new [Session] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static Session? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "Session[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "Session[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return Session(
        accessToken: mapValueOfType<String>(json, r'accessToken')!,
        accessExpiresAt: mapDateTime(json, r'accessExpiresAt', r'')!,
        refreshToken: mapValueOfType<String>(json, r'refreshToken')!,
        refreshExpiresAt: mapDateTime(json, r'refreshExpiresAt', r'')!,
        isNewUser: mapValueOfType<bool>(json, r'isNewUser'),
        user: Me.fromJson(json[r'user'])!,
      );
    }
    return null;
  }

  static List<Session> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Session>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Session.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, Session> mapFromJson(dynamic json) {
    final map = <String, Session>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = Session.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of Session-objects as value to a dart map
  static Map<String, List<Session>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<Session>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = Session.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'accessToken',
    'accessExpiresAt',
    'refreshToken',
    'refreshExpiresAt',
    'user',
  };
}

