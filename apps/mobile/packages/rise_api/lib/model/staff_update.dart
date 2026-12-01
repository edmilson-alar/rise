//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of rise_api;

class StaffUpdate {
  /// Returns a new [StaffUpdate] instance.
  StaffUpdate({
    this.role,
    this.active,
    required this.version,
    required this.reason,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  StaffRole? role;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? active;

  /// The version read; an outdated one is refused (CONFLICT_VERSION)
  int version;

  String reason;

  @override
  bool operator ==(Object other) => identical(this, other) || other is StaffUpdate &&
    other.role == role &&
    other.active == active &&
    other.version == version &&
    other.reason == reason;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (role == null ? 0 : role!.hashCode) +
    (active == null ? 0 : active!.hashCode) +
    (version.hashCode) +
    (reason.hashCode);

  @override
  String toString() => 'StaffUpdate[role=$role, active=$active, version=$version, reason=$reason]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.role != null) {
      json[r'role'] = this.role;
    } else {
      json[r'role'] = null;
    }
    if (this.active != null) {
      json[r'active'] = this.active;
    } else {
      json[r'active'] = null;
    }
      json[r'version'] = this.version;
      json[r'reason'] = this.reason;
    return json;
  }

  /// Returns a new [StaffUpdate] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StaffUpdate? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "StaffUpdate[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "StaffUpdate[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return StaffUpdate(
        role: StaffRole.fromJson(json[r'role']),
        active: mapValueOfType<bool>(json, r'active'),
        version: mapValueOfType<int>(json, r'version')!,
        reason: mapValueOfType<String>(json, r'reason')!,
      );
    }
    return null;
  }

  static List<StaffUpdate> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StaffUpdate>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StaffUpdate.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StaffUpdate> mapFromJson(dynamic json) {
    final map = <String, StaffUpdate>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StaffUpdate.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StaffUpdate-objects as value to a dart map
  static Map<String, List<StaffUpdate>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<StaffUpdate>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StaffUpdate.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'version',
    'reason',
  };
}

