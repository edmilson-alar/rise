//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of rise_api;

class StaffUserPage {
  /// Returns a new [StaffUserPage] instance.
  StaffUserPage({
    this.items = const [],
    required this.page,
    required this.size,
    required this.total,
  });

  List<StaffUser> items;

  int page;

  int size;

  int total;

  @override
  bool operator ==(Object other) => identical(this, other) || other is StaffUserPage &&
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
  String toString() => 'StaffUserPage[items=$items, page=$page, size=$size, total=$total]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'items'] = this.items;
      json[r'page'] = this.page;
      json[r'size'] = this.size;
      json[r'total'] = this.total;
    return json;
  }

  /// Returns a new [StaffUserPage] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StaffUserPage? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "StaffUserPage[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "StaffUserPage[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return StaffUserPage(
        items: StaffUser.listFromJson(json[r'items']),
        page: mapValueOfType<int>(json, r'page')!,
        size: mapValueOfType<int>(json, r'size')!,
        total: mapValueOfType<int>(json, r'total')!,
      );
    }
    return null;
  }

  static List<StaffUserPage> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StaffUserPage>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StaffUserPage.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StaffUserPage> mapFromJson(dynamic json) {
    final map = <String, StaffUserPage>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StaffUserPage.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StaffUserPage-objects as value to a dart map
  static Map<String, List<StaffUserPage>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<StaffUserPage>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StaffUserPage.listFromJson(entry.value, growable: growable,);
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

