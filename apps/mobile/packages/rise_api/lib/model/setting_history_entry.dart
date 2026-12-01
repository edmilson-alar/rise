//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of rise_api;

class SettingHistoryEntry {
  /// Returns a new [SettingHistoryEntry] instance.
  SettingHistoryEntry({
    required this.value,
    this.previousValue,
    this.reason,
    required this.changedAt,
    this.changedBy,
  });

  String value;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? previousValue;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? reason;

  DateTime changedAt;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? changedBy;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SettingHistoryEntry &&
    other.value == value &&
    other.previousValue == previousValue &&
    other.reason == reason &&
    other.changedAt == changedAt &&
    other.changedBy == changedBy;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (value.hashCode) +
    (previousValue == null ? 0 : previousValue!.hashCode) +
    (reason == null ? 0 : reason!.hashCode) +
    (changedAt.hashCode) +
    (changedBy == null ? 0 : changedBy!.hashCode);

  @override
  String toString() => 'SettingHistoryEntry[value=$value, previousValue=$previousValue, reason=$reason, changedAt=$changedAt, changedBy=$changedBy]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'value'] = this.value;
    if (this.previousValue != null) {
      json[r'previousValue'] = this.previousValue;
    } else {
      json[r'previousValue'] = null;
    }
    if (this.reason != null) {
      json[r'reason'] = this.reason;
    } else {
      json[r'reason'] = null;
    }
      json[r'changedAt'] = this.changedAt.toUtc().toIso8601String();
    if (this.changedBy != null) {
      json[r'changedBy'] = this.changedBy;
    } else {
      json[r'changedBy'] = null;
    }
    return json;
  }

  /// Returns a new [SettingHistoryEntry] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SettingHistoryEntry? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "SettingHistoryEntry[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "SettingHistoryEntry[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return SettingHistoryEntry(
        value: mapValueOfType<String>(json, r'value')!,
        previousValue: mapValueOfType<String>(json, r'previousValue'),
        reason: mapValueOfType<String>(json, r'reason'),
        changedAt: mapDateTime(json, r'changedAt', r'')!,
        changedBy: mapValueOfType<String>(json, r'changedBy'),
      );
    }
    return null;
  }

  static List<SettingHistoryEntry> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SettingHistoryEntry>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SettingHistoryEntry.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SettingHistoryEntry> mapFromJson(dynamic json) {
    final map = <String, SettingHistoryEntry>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SettingHistoryEntry.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SettingHistoryEntry-objects as value to a dart map
  static Map<String, List<SettingHistoryEntry>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SettingHistoryEntry>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SettingHistoryEntry.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'value',
    'changedAt',
  };
}

