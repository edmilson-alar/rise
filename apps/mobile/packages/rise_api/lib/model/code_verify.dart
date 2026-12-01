//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of rise_api;

class CodeVerify {
  /// Returns a new [CodeVerify] instance.
  CodeVerify({
    required this.target,
    required this.code,
    required this.app,
    required this.device,
    this.guestToken,
  });

  String target;

  String code;

  AppKind app;

  Device device;

  /// The guest session to merge into the account (CUS-2)
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? guestToken;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CodeVerify &&
    other.target == target &&
    other.code == code &&
    other.app == app &&
    other.device == device &&
    other.guestToken == guestToken;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (target.hashCode) +
    (code.hashCode) +
    (app.hashCode) +
    (device.hashCode) +
    (guestToken == null ? 0 : guestToken!.hashCode);

  @override
  String toString() => 'CodeVerify[target=$target, code=$code, app=$app, device=$device, guestToken=$guestToken]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'target'] = this.target;
      json[r'code'] = this.code;
      json[r'app'] = this.app;
      json[r'device'] = this.device;
    if (this.guestToken != null) {
      json[r'guestToken'] = this.guestToken;
    } else {
      json[r'guestToken'] = null;
    }
    return json;
  }

  /// Returns a new [CodeVerify] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CodeVerify? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "CodeVerify[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "CodeVerify[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return CodeVerify(
        target: mapValueOfType<String>(json, r'target')!,
        code: mapValueOfType<String>(json, r'code')!,
        app: AppKind.fromJson(json[r'app'])!,
        device: Device.fromJson(json[r'device'])!,
        guestToken: mapValueOfType<String>(json, r'guestToken'),
      );
    }
    return null;
  }

  static List<CodeVerify> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CodeVerify>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CodeVerify.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CodeVerify> mapFromJson(dynamic json) {
    final map = <String, CodeVerify>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CodeVerify.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CodeVerify-objects as value to a dart map
  static Map<String, List<CodeVerify>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CodeVerify>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CodeVerify.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'target',
    'code',
    'app',
    'device',
  };
}

