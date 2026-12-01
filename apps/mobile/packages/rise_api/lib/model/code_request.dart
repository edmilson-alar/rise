//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of rise_api;

class CodeRequest {
  /// Returns a new [CodeRequest] instance.
  CodeRequest({
    required this.target,
    this.channel,
    required this.app,
  });

  /// Mozambican mobile number (84–87, 9 digits, with or without +258) or an email address
  String target;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  CodeChannel? channel;

  AppKind app;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CodeRequest &&
    other.target == target &&
    other.channel == channel &&
    other.app == app;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (target.hashCode) +
    (channel == null ? 0 : channel!.hashCode) +
    (app.hashCode);

  @override
  String toString() => 'CodeRequest[target=$target, channel=$channel, app=$app]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'target'] = this.target;
    if (this.channel != null) {
      json[r'channel'] = this.channel;
    } else {
      json[r'channel'] = null;
    }
      json[r'app'] = this.app;
    return json;
  }

  /// Returns a new [CodeRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CodeRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "CodeRequest[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "CodeRequest[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return CodeRequest(
        target: mapValueOfType<String>(json, r'target')!,
        channel: CodeChannel.fromJson(json[r'channel']),
        app: AppKind.fromJson(json[r'app'])!,
      );
    }
    return null;
  }

  static List<CodeRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CodeRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CodeRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CodeRequest> mapFromJson(dynamic json) {
    final map = <String, CodeRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CodeRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CodeRequest-objects as value to a dart map
  static Map<String, List<CodeRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CodeRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CodeRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'target',
    'app',
  };
}

