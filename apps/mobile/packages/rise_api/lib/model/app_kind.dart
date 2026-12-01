//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of rise_api;


class AppKind {
  /// Instantiate a new enum with the provided [value].
  const AppKind._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const customer = AppKind._(r'customer');
  static const courier = AppKind._(r'courier');
  static const merchant = AppKind._(r'merchant');
  static const merchantPortal = AppKind._(r'merchant-portal');
  static const admin = AppKind._(r'admin');

  /// List of all possible values in this [enum][AppKind].
  static const values = <AppKind>[
    customer,
    courier,
    merchant,
    merchantPortal,
    admin,
  ];

  static AppKind? fromJson(dynamic value) => AppKindTypeTransformer().decode(value);

  static List<AppKind> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AppKind>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AppKind.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [AppKind] to String,
/// and [decode] dynamic data back to [AppKind].
class AppKindTypeTransformer {
  factory AppKindTypeTransformer() => _instance ??= const AppKindTypeTransformer._();

  const AppKindTypeTransformer._();

  String encode(AppKind data) => data.value;

  /// Decodes a [dynamic value][data] to a AppKind.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  AppKind? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'customer': return AppKind.customer;
        case r'courier': return AppKind.courier;
        case r'merchant': return AppKind.merchant;
        case r'merchant-portal': return AppKind.merchantPortal;
        case r'admin': return AppKind.admin;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [AppKindTypeTransformer] instance.
  static AppKindTypeTransformer? _instance;
}

