//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of rise_api;

class StaffVerify {
  /// Returns a new [StaffVerify] instance.
  StaffVerify({
    required this.challengeId,
    required this.code,
    required this.device,
  });

  String challengeId;

  String code;

  Device device;

  @override
  bool operator ==(Object other) => identical(this, other) || other is StaffVerify &&
    other.challengeId == challengeId &&
    other.code == code &&
    other.device == device;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (challengeId.hashCode) +
    (code.hashCode) +
    (device.hashCode);

  @override
  String toString() => 'StaffVerify[challengeId=$challengeId, code=$code, device=$device]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'challengeId'] = this.challengeId;
      json[r'code'] = this.code;
      json[r'device'] = this.device;
    return json;
  }

  /// Returns a new [StaffVerify] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StaffVerify? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "StaffVerify[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "StaffVerify[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return StaffVerify(
        challengeId: mapValueOfType<String>(json, r'challengeId')!,
        code: mapValueOfType<String>(json, r'code')!,
        device: Device.fromJson(json[r'device'])!,
      );
    }
    return null;
  }

  static List<StaffVerify> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StaffVerify>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StaffVerify.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StaffVerify> mapFromJson(dynamic json) {
    final map = <String, StaffVerify>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StaffVerify.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StaffVerify-objects as value to a dart map
  static Map<String, List<StaffVerify>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<StaffVerify>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StaffVerify.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'challengeId',
    'code',
    'device',
  };
}

