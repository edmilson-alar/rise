//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of rise_api;

class CodeSent {
  /// Returns a new [CodeSent] instance.
  CodeSent({
    required this.target,
    required this.channel,
    required this.codeLength,
    required this.expiresInSeconds,
    required this.resendAfterSeconds,
  });

  /// The normalised target (phone as +258…, email lower-case)
  String target;

  CodeChannel channel;

  int codeLength;

  int expiresInSeconds;

  int resendAfterSeconds;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CodeSent &&
    other.target == target &&
    other.channel == channel &&
    other.codeLength == codeLength &&
    other.expiresInSeconds == expiresInSeconds &&
    other.resendAfterSeconds == resendAfterSeconds;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (target.hashCode) +
    (channel.hashCode) +
    (codeLength.hashCode) +
    (expiresInSeconds.hashCode) +
    (resendAfterSeconds.hashCode);

  @override
  String toString() => 'CodeSent[target=$target, channel=$channel, codeLength=$codeLength, expiresInSeconds=$expiresInSeconds, resendAfterSeconds=$resendAfterSeconds]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'target'] = this.target;
      json[r'channel'] = this.channel;
      json[r'codeLength'] = this.codeLength;
      json[r'expiresInSeconds'] = this.expiresInSeconds;
      json[r'resendAfterSeconds'] = this.resendAfterSeconds;
    return json;
  }

  /// Returns a new [CodeSent] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CodeSent? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "CodeSent[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "CodeSent[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return CodeSent(
        target: mapValueOfType<String>(json, r'target')!,
        channel: CodeChannel.fromJson(json[r'channel'])!,
        codeLength: mapValueOfType<int>(json, r'codeLength')!,
        expiresInSeconds: mapValueOfType<int>(json, r'expiresInSeconds')!,
        resendAfterSeconds: mapValueOfType<int>(json, r'resendAfterSeconds')!,
      );
    }
    return null;
  }

  static List<CodeSent> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CodeSent>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CodeSent.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CodeSent> mapFromJson(dynamic json) {
    final map = <String, CodeSent>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CodeSent.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CodeSent-objects as value to a dart map
  static Map<String, List<CodeSent>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CodeSent>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CodeSent.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'target',
    'channel',
    'codeLength',
    'expiresInSeconds',
    'resendAfterSeconds',
  };
}

