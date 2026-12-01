//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of rise_api;

class Setting {
  /// Returns a new [Setting] instance.
  Setting({
    required this.key,
    required this.group,
    required this.label,
    required this.type,
    this.unit,
    required this.value,
    required this.defaultValue,
    this.min,
    this.max,
    this.options = const [],
    this.changedAt,
    this.changedBy,
    required this.version,
  });

  String key;

  String group;

  String label;

  SettingTypeEnum type;

  /// seconds, minutes, centavos, percent
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? unit;

  /// Current value as text (money in centavos, durations in the unit)
  String value;

  String defaultValue;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? min;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? max;

  /// Allowed values for enum settings
  List<String> options;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DateTime? changedAt;

  /// Name of who changed it last
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? changedBy;

  int version;

  @override
  bool operator ==(Object other) => identical(this, other) || other is Setting &&
    other.key == key &&
    other.group == group &&
    other.label == label &&
    other.type == type &&
    other.unit == unit &&
    other.value == value &&
    other.defaultValue == defaultValue &&
    other.min == min &&
    other.max == max &&
    _deepEquality.equals(other.options, options) &&
    other.changedAt == changedAt &&
    other.changedBy == changedBy &&
    other.version == version;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (key.hashCode) +
    (group.hashCode) +
    (label.hashCode) +
    (type.hashCode) +
    (unit == null ? 0 : unit!.hashCode) +
    (value.hashCode) +
    (defaultValue.hashCode) +
    (min == null ? 0 : min!.hashCode) +
    (max == null ? 0 : max!.hashCode) +
    (options.hashCode) +
    (changedAt == null ? 0 : changedAt!.hashCode) +
    (changedBy == null ? 0 : changedBy!.hashCode) +
    (version.hashCode);

  @override
  String toString() => 'Setting[key=$key, group=$group, label=$label, type=$type, unit=$unit, value=$value, defaultValue=$defaultValue, min=$min, max=$max, options=$options, changedAt=$changedAt, changedBy=$changedBy, version=$version]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'key'] = this.key;
      json[r'group'] = this.group;
      json[r'label'] = this.label;
      json[r'type'] = this.type;
    if (this.unit != null) {
      json[r'unit'] = this.unit;
    } else {
      json[r'unit'] = null;
    }
      json[r'value'] = this.value;
      json[r'defaultValue'] = this.defaultValue;
    if (this.min != null) {
      json[r'min'] = this.min;
    } else {
      json[r'min'] = null;
    }
    if (this.max != null) {
      json[r'max'] = this.max;
    } else {
      json[r'max'] = null;
    }
      json[r'options'] = this.options;
    if (this.changedAt != null) {
      json[r'changedAt'] = this.changedAt!.toUtc().toIso8601String();
    } else {
      json[r'changedAt'] = null;
    }
    if (this.changedBy != null) {
      json[r'changedBy'] = this.changedBy;
    } else {
      json[r'changedBy'] = null;
    }
      json[r'version'] = this.version;
    return json;
  }

  /// Returns a new [Setting] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static Setting? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "Setting[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "Setting[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return Setting(
        key: mapValueOfType<String>(json, r'key')!,
        group: mapValueOfType<String>(json, r'group')!,
        label: mapValueOfType<String>(json, r'label')!,
        type: SettingTypeEnum.fromJson(json[r'type'])!,
        unit: mapValueOfType<String>(json, r'unit'),
        value: mapValueOfType<String>(json, r'value')!,
        defaultValue: mapValueOfType<String>(json, r'defaultValue')!,
        min: mapValueOfType<String>(json, r'min'),
        max: mapValueOfType<String>(json, r'max'),
        options: json[r'options'] is Iterable
            ? (json[r'options'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        changedAt: mapDateTime(json, r'changedAt', r''),
        changedBy: mapValueOfType<String>(json, r'changedBy'),
        version: mapValueOfType<int>(json, r'version')!,
      );
    }
    return null;
  }

  static List<Setting> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Setting>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Setting.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, Setting> mapFromJson(dynamic json) {
    final map = <String, Setting>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = Setting.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of Setting-objects as value to a dart map
  static Map<String, List<Setting>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<Setting>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = Setting.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'key',
    'group',
    'label',
    'type',
    'value',
    'defaultValue',
    'version',
  };
}


class SettingTypeEnum {
  /// Instantiate a new enum with the provided [value].
  const SettingTypeEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const integer = SettingTypeEnum._(r'integer');
  static const duration = SettingTypeEnum._(r'duration');
  static const money = SettingTypeEnum._(r'money');
  static const percent = SettingTypeEnum._(r'percent');
  static const enum_ = SettingTypeEnum._(r'enum');
  static const boolean = SettingTypeEnum._(r'boolean');

  /// List of all possible values in this [enum][SettingTypeEnum].
  static const values = <SettingTypeEnum>[
    integer,
    duration,
    money,
    percent,
    enum_,
    boolean,
  ];

  static SettingTypeEnum? fromJson(dynamic value) => SettingTypeEnumTypeTransformer().decode(value);

  static List<SettingTypeEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SettingTypeEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SettingTypeEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [SettingTypeEnum] to String,
/// and [decode] dynamic data back to [SettingTypeEnum].
class SettingTypeEnumTypeTransformer {
  factory SettingTypeEnumTypeTransformer() => _instance ??= const SettingTypeEnumTypeTransformer._();

  const SettingTypeEnumTypeTransformer._();

  String encode(SettingTypeEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a SettingTypeEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  SettingTypeEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'integer': return SettingTypeEnum.integer;
        case r'duration': return SettingTypeEnum.duration;
        case r'money': return SettingTypeEnum.money;
        case r'percent': return SettingTypeEnum.percent;
        case r'enum': return SettingTypeEnum.enum_;
        case r'boolean': return SettingTypeEnum.boolean;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [SettingTypeEnumTypeTransformer] instance.
  static SettingTypeEnumTypeTransformer? _instance;
}


