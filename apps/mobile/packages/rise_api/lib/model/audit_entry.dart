//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of rise_api;

class AuditEntry {
  /// Returns a new [AuditEntry] instance.
  AuditEntry({
    required this.id,
    required this.at,
    this.actorId,
    required this.actorName,
    required this.action,
    required this.recordType,
    this.recordId,
    this.before = const {},
    this.after = const {},
    this.reason,
    this.ip,
  });

  String id;

  DateTime at;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? actorId;

  /// The user's name, or \"System\"
  String actorName;

  String action;

  String recordType;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? recordId;

  Map<String, Object> before;

  Map<String, Object> after;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? reason;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? ip;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AuditEntry &&
    other.id == id &&
    other.at == at &&
    other.actorId == actorId &&
    other.actorName == actorName &&
    other.action == action &&
    other.recordType == recordType &&
    other.recordId == recordId &&
    _deepEquality.equals(other.before, before) &&
    _deepEquality.equals(other.after, after) &&
    other.reason == reason &&
    other.ip == ip;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (at.hashCode) +
    (actorId == null ? 0 : actorId!.hashCode) +
    (actorName.hashCode) +
    (action.hashCode) +
    (recordType.hashCode) +
    (recordId == null ? 0 : recordId!.hashCode) +
    (before.hashCode) +
    (after.hashCode) +
    (reason == null ? 0 : reason!.hashCode) +
    (ip == null ? 0 : ip!.hashCode);

  @override
  String toString() => 'AuditEntry[id=$id, at=$at, actorId=$actorId, actorName=$actorName, action=$action, recordType=$recordType, recordId=$recordId, before=$before, after=$after, reason=$reason, ip=$ip]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'at'] = this.at.toUtc().toIso8601String();
    if (this.actorId != null) {
      json[r'actorId'] = this.actorId;
    } else {
      json[r'actorId'] = null;
    }
      json[r'actorName'] = this.actorName;
      json[r'action'] = this.action;
      json[r'recordType'] = this.recordType;
    if (this.recordId != null) {
      json[r'recordId'] = this.recordId;
    } else {
      json[r'recordId'] = null;
    }
      json[r'before'] = this.before;
      json[r'after'] = this.after;
    if (this.reason != null) {
      json[r'reason'] = this.reason;
    } else {
      json[r'reason'] = null;
    }
    if (this.ip != null) {
      json[r'ip'] = this.ip;
    } else {
      json[r'ip'] = null;
    }
    return json;
  }

  /// Returns a new [AuditEntry] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AuditEntry? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "AuditEntry[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "AuditEntry[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return AuditEntry(
        id: mapValueOfType<String>(json, r'id')!,
        at: mapDateTime(json, r'at', r'')!,
        actorId: mapValueOfType<String>(json, r'actorId'),
        actorName: mapValueOfType<String>(json, r'actorName')!,
        action: mapValueOfType<String>(json, r'action')!,
        recordType: mapValueOfType<String>(json, r'recordType')!,
        recordId: mapValueOfType<String>(json, r'recordId'),
        before: mapCastOfType<String, Object>(json, r'before') ?? const {},
        after: mapCastOfType<String, Object>(json, r'after') ?? const {},
        reason: mapValueOfType<String>(json, r'reason'),
        ip: mapValueOfType<String>(json, r'ip'),
      );
    }
    return null;
  }

  static List<AuditEntry> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AuditEntry>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AuditEntry.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AuditEntry> mapFromJson(dynamic json) {
    final map = <String, AuditEntry>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AuditEntry.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AuditEntry-objects as value to a dart map
  static Map<String, List<AuditEntry>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AuditEntry>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AuditEntry.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'at',
    'actorName',
    'action',
    'recordType',
  };
}

