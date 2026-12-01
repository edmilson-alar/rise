//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of rise_api;

class GuestStart {
  /// Returns a new [GuestStart] instance.
  GuestStart({
    required this.device,
  });

  Device device;

  @override
  bool operator ==(Object other) => identical(this, other) || other is GuestStart &&
    other.device == device;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (device.hashCode);

  @override
  String toString() => 'GuestStart[device=$device]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'device'] = this.device;
    return json;
  }

  /// Returns a new [GuestStart] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static GuestStart? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "GuestStart[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "GuestStart[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return GuestStart(
        device: Device.fromJson(json[r'device'])!,
      );
    }
    return null;
  }

  static List<GuestStart> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <GuestStart>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = GuestStart.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, GuestStart> mapFromJson(dynamic json) {
    final map = <String, GuestStart>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = GuestStart.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of GuestStart-objects as value to a dart map
  static Map<String, List<GuestStart>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<GuestStart>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = GuestStart.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'device',
  };
}

