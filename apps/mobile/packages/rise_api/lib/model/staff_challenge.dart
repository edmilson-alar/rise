//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of rise_api;

class StaffChallenge {
  /// Returns a new [StaffChallenge] instance.
  StaffChallenge({
    required this.challengeId,
    required this.sentTo,
    required this.codeLength,
    required this.expiresInSeconds,
  });

  String challengeId;

  /// Masked email the code went to
  String sentTo;

  int codeLength;

  int expiresInSeconds;

  @override
  bool operator ==(Object other) => identical(this, other) || other is StaffChallenge &&
    other.challengeId == challengeId &&
    other.sentTo == sentTo &&
    other.codeLength == codeLength &&
    other.expiresInSeconds == expiresInSeconds;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (challengeId.hashCode) +
    (sentTo.hashCode) +
    (codeLength.hashCode) +
    (expiresInSeconds.hashCode);

  @override
  String toString() => 'StaffChallenge[challengeId=$challengeId, sentTo=$sentTo, codeLength=$codeLength, expiresInSeconds=$expiresInSeconds]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'challengeId'] = this.challengeId;
      json[r'sentTo'] = this.sentTo;
      json[r'codeLength'] = this.codeLength;
      json[r'expiresInSeconds'] = this.expiresInSeconds;
    return json;
  }

  /// Returns a new [StaffChallenge] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StaffChallenge? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "StaffChallenge[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "StaffChallenge[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return StaffChallenge(
        challengeId: mapValueOfType<String>(json, r'challengeId')!,
        sentTo: mapValueOfType<String>(json, r'sentTo')!,
        codeLength: mapValueOfType<int>(json, r'codeLength')!,
        expiresInSeconds: mapValueOfType<int>(json, r'expiresInSeconds')!,
      );
    }
    return null;
  }

  static List<StaffChallenge> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StaffChallenge>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StaffChallenge.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StaffChallenge> mapFromJson(dynamic json) {
    final map = <String, StaffChallenge>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StaffChallenge.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StaffChallenge-objects as value to a dart map
  static Map<String, List<StaffChallenge>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<StaffChallenge>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StaffChallenge.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'challengeId',
    'sentTo',
    'codeLength',
    'expiresInSeconds',
  };
}

