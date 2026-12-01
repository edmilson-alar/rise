//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of rise_api;


class CodeChannel {
  /// Instantiate a new enum with the provided [value].
  const CodeChannel._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const whatsapp = CodeChannel._(r'whatsapp');
  static const sms = CodeChannel._(r'sms');
  static const email = CodeChannel._(r'email');

  /// List of all possible values in this [enum][CodeChannel].
  static const values = <CodeChannel>[
    whatsapp,
    sms,
    email,
  ];

  static CodeChannel? fromJson(dynamic value) => CodeChannelTypeTransformer().decode(value);

  static List<CodeChannel> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CodeChannel>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CodeChannel.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [CodeChannel] to String,
/// and [decode] dynamic data back to [CodeChannel].
class CodeChannelTypeTransformer {
  factory CodeChannelTypeTransformer() => _instance ??= const CodeChannelTypeTransformer._();

  const CodeChannelTypeTransformer._();

  String encode(CodeChannel data) => data.value;

  /// Decodes a [dynamic value][data] to a CodeChannel.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  CodeChannel? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'whatsapp': return CodeChannel.whatsapp;
        case r'sms': return CodeChannel.sms;
        case r'email': return CodeChannel.email;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [CodeChannelTypeTransformer] instance.
  static CodeChannelTypeTransformer? _instance;
}

