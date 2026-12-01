//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of rise_api;

class StaffSetPassword {
  /// Returns a new [StaffSetPassword] instance.
  StaffSetPassword({
    required this.token,
    required this.password,
  });

  /// From the invitation or reset link
  String token;

  String password;

  @override
  bool operator ==(Object other) => identical(this, other) || other is StaffSetPassword &&
    other.token == token &&
    other.password == password;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (token.hashCode) +
    (password.hashCode);

  @override
  String toString() => 'StaffSetPassword[token=$token, password=$password]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'token'] = this.token;
      json[r'password'] = this.password;
    return json;
  }

  /// Returns a new [StaffSetPassword] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StaffSetPassword? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "StaffSetPassword[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "StaffSetPassword[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return StaffSetPassword(
        token: mapValueOfType<String>(json, r'token')!,
        password: mapValueOfType<String>(json, r'password')!,
      );
    }
    return null;
  }

  static List<StaffSetPassword> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StaffSetPassword>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StaffSetPassword.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StaffSetPassword> mapFromJson(dynamic json) {
    final map = <String, StaffSetPassword>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StaffSetPassword.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StaffSetPassword-objects as value to a dart map
  static Map<String, List<StaffSetPassword>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<StaffSetPassword>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StaffSetPassword.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'token',
    'password',
  };
}

