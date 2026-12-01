//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of rise_api;

/// Roles from the Permissions tab: customer, courier, store-staff, store-manager, merchant-owner, operations-agent, finance-officer, platform-admin. 
class Role {
  /// Instantiate a new enum with the provided [value].
  const Role._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const customer = Role._(r'customer');
  static const courier = Role._(r'courier');
  static const storeStaff = Role._(r'store-staff');
  static const storeManager = Role._(r'store-manager');
  static const merchantOwner = Role._(r'merchant-owner');
  static const operationsAgent = Role._(r'operations-agent');
  static const financeOfficer = Role._(r'finance-officer');
  static const platformAdmin = Role._(r'platform-admin');

  /// List of all possible values in this [enum][Role].
  static const values = <Role>[
    customer,
    courier,
    storeStaff,
    storeManager,
    merchantOwner,
    operationsAgent,
    financeOfficer,
    platformAdmin,
  ];

  static Role? fromJson(dynamic value) => RoleTypeTransformer().decode(value);

  static List<Role> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Role>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Role.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [Role] to String,
/// and [decode] dynamic data back to [Role].
class RoleTypeTransformer {
  factory RoleTypeTransformer() => _instance ??= const RoleTypeTransformer._();

  const RoleTypeTransformer._();

  String encode(Role data) => data.value;

  /// Decodes a [dynamic value][data] to a Role.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  Role? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'customer': return Role.customer;
        case r'courier': return Role.courier;
        case r'store-staff': return Role.storeStaff;
        case r'store-manager': return Role.storeManager;
        case r'merchant-owner': return Role.merchantOwner;
        case r'operations-agent': return Role.operationsAgent;
        case r'finance-officer': return Role.financeOfficer;
        case r'platform-admin': return Role.platformAdmin;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [RoleTypeTransformer] instance.
  static RoleTypeTransformer? _instance;
}

