//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of rise_api;

class AuditEntryPage {
  /// Returns a new [AuditEntryPage] instance.
  AuditEntryPage({
    this.items = const [],
    required this.page,
    required this.size,
    required this.total,
  });

  List<AuditEntry> items;

  int page;

  int size;

  int total;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AuditEntryPage &&
    _deepEquality.equals(other.items, items) &&
    other.page == page &&
    other.size == size &&
    other.total == total;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (items.hashCode) +
    (page.hashCode) +
    (size.hashCode) +
    (total.hashCode);

  @override
  String toString() => 'AuditEntryPage[items=$items, page=$page, size=$size, total=$total]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'items'] = this.items;
      json[r'page'] = this.page;
      json[r'size'] = this.size;
      json[r'total'] = this.total;
    return json;
  }

  /// Returns a new [AuditEntryPage] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AuditEntryPage? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "AuditEntryPage[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "AuditEntryPage[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return AuditEntryPage(
        items: AuditEntry.listFromJson(json[r'items']),
        page: mapValueOfType<int>(json, r'page')!,
        size: mapValueOfType<int>(json, r'size')!,
        total: mapValueOfType<int>(json, r'total')!,
      );
    }
    return null;
  }

  static List<AuditEntryPage> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AuditEntryPage>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AuditEntryPage.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AuditEntryPage> mapFromJson(dynamic json) {
    final map = <String, AuditEntryPage>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AuditEntryPage.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AuditEntryPage-objects as value to a dart map
  static Map<String, List<AuditEntryPage>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AuditEntryPage>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AuditEntryPage.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'items',
    'page',
    'size',
    'total',
  };
}

