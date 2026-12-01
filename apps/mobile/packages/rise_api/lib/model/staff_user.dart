//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of rise_api;

class StaffUser {
  /// Returns a new [StaffUser] instance.
  StaffUser({
    required this.id,
    required this.email,
    required this.firstName,
    this.lastName,
    required this.role,
    required this.status,
    this.lastSignInAt,
    this.createdAt,
    required this.version,
  });

  String id;

  String email;

  String firstName;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? lastName;

  StaffRole role;

  StaffUserStatusEnum status;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DateTime? lastSignInAt;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  DateTime? createdAt;

  int version;

  @override
  bool operator ==(Object other) => identical(this, other) || other is StaffUser &&
    other.id == id &&
    other.email == email &&
    other.firstName == firstName &&
    other.lastName == lastName &&
    other.role == role &&
    other.status == status &&
    other.lastSignInAt == lastSignInAt &&
    other.createdAt == createdAt &&
    other.version == version;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (email.hashCode) +
    (firstName.hashCode) +
    (lastName == null ? 0 : lastName!.hashCode) +
    (role.hashCode) +
    (status.hashCode) +
    (lastSignInAt == null ? 0 : lastSignInAt!.hashCode) +
    (createdAt == null ? 0 : createdAt!.hashCode) +
    (version.hashCode);

  @override
  String toString() => 'StaffUser[id=$id, email=$email, firstName=$firstName, lastName=$lastName, role=$role, status=$status, lastSignInAt=$lastSignInAt, createdAt=$createdAt, version=$version]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'email'] = this.email;
      json[r'firstName'] = this.firstName;
    if (this.lastName != null) {
      json[r'lastName'] = this.lastName;
    } else {
      json[r'lastName'] = null;
    }
      json[r'role'] = this.role;
      json[r'status'] = this.status;
    if (this.lastSignInAt != null) {
      json[r'lastSignInAt'] = this.lastSignInAt!.toUtc().toIso8601String();
    } else {
      json[r'lastSignInAt'] = null;
    }
    if (this.createdAt != null) {
      json[r'createdAt'] = this.createdAt!.toUtc().toIso8601String();
    } else {
      json[r'createdAt'] = null;
    }
      json[r'version'] = this.version;
    return json;
  }

  /// Returns a new [StaffUser] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StaffUser? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "StaffUser[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "StaffUser[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return StaffUser(
        id: mapValueOfType<String>(json, r'id')!,
        email: mapValueOfType<String>(json, r'email')!,
        firstName: mapValueOfType<String>(json, r'firstName')!,
        lastName: mapValueOfType<String>(json, r'lastName'),
        role: StaffRole.fromJson(json[r'role'])!,
        status: StaffUserStatusEnum.fromJson(json[r'status'])!,
        lastSignInAt: mapDateTime(json, r'lastSignInAt', r''),
        createdAt: mapDateTime(json, r'createdAt', r''),
        version: mapValueOfType<int>(json, r'version')!,
      );
    }
    return null;
  }

  static List<StaffUser> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StaffUser>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StaffUser.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StaffUser> mapFromJson(dynamic json) {
    final map = <String, StaffUser>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StaffUser.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StaffUser-objects as value to a dart map
  static Map<String, List<StaffUser>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<StaffUser>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StaffUser.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'email',
    'firstName',
    'role',
    'status',
    'version',
  };
}


class StaffUserStatusEnum {
  /// Instantiate a new enum with the provided [value].
  const StaffUserStatusEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const invited = StaffUserStatusEnum._(r'invited');
  static const active = StaffUserStatusEnum._(r'active');
  static const locked = StaffUserStatusEnum._(r'locked');
  static const deactivated = StaffUserStatusEnum._(r'deactivated');

  /// List of all possible values in this [enum][StaffUserStatusEnum].
  static const values = <StaffUserStatusEnum>[
    invited,
    active,
    locked,
    deactivated,
  ];

  static StaffUserStatusEnum? fromJson(dynamic value) => StaffUserStatusEnumTypeTransformer().decode(value);

  static List<StaffUserStatusEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StaffUserStatusEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StaffUserStatusEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [StaffUserStatusEnum] to String,
/// and [decode] dynamic data back to [StaffUserStatusEnum].
class StaffUserStatusEnumTypeTransformer {
  factory StaffUserStatusEnumTypeTransformer() => _instance ??= const StaffUserStatusEnumTypeTransformer._();

  const StaffUserStatusEnumTypeTransformer._();

  String encode(StaffUserStatusEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a StaffUserStatusEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  StaffUserStatusEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'invited': return StaffUserStatusEnum.invited;
        case r'active': return StaffUserStatusEnum.active;
        case r'locked': return StaffUserStatusEnum.locked;
        case r'deactivated': return StaffUserStatusEnum.deactivated;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [StaffUserStatusEnumTypeTransformer] instance.
  static StaffUserStatusEnumTypeTransformer? _instance;
}


