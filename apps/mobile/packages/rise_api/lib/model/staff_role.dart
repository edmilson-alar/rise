//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of rise_api;


class StaffRole {
  /// Instantiate a new enum with the provided [value].
  const StaffRole._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const operationsAgent = StaffRole._(r'operations-agent');
  static const financeOfficer = StaffRole._(r'finance-officer');
  static const platformAdmin = StaffRole._(r'platform-admin');

  /// List of all possible values in this [enum][StaffRole].
  static const values = <StaffRole>[
    operationsAgent,
    financeOfficer,
    platformAdmin,
  ];

  static StaffRole? fromJson(dynamic value) => StaffRoleTypeTransformer().decode(value);

  static List<StaffRole> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StaffRole>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StaffRole.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [StaffRole] to String,
/// and [decode] dynamic data back to [StaffRole].
class StaffRoleTypeTransformer {
  factory StaffRoleTypeTransformer() => _instance ??= const StaffRoleTypeTransformer._();

  const StaffRoleTypeTransformer._();

  String encode(StaffRole data) => data.value;

  /// Decodes a [dynamic value][data] to a StaffRole.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  StaffRole? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'operations-agent': return StaffRole.operationsAgent;
        case r'finance-officer': return StaffRole.financeOfficer;
        case r'platform-admin': return StaffRole.platformAdmin;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [StaffRoleTypeTransformer] instance.
  static StaffRoleTypeTransformer? _instance;
}

