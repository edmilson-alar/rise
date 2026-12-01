//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of rise_api;

class GuestSession {
  /// Returns a new [GuestSession] instance.
  GuestSession({
    required this.guestToken,
    required this.guestId,
  });

  /// Sent as `X-Guest-Token` on guest cart and address calls
  String guestToken;

  String guestId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is GuestSession &&
    other.guestToken == guestToken &&
    other.guestId == guestId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (guestToken.hashCode) +
    (guestId.hashCode);

  @override
  String toString() => 'GuestSession[guestToken=$guestToken, guestId=$guestId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'guestToken'] = this.guestToken;
      json[r'guestId'] = this.guestId;
    return json;
  }

  /// Returns a new [GuestSession] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static GuestSession? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "GuestSession[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "GuestSession[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return GuestSession(
        guestToken: mapValueOfType<String>(json, r'guestToken')!,
        guestId: mapValueOfType<String>(json, r'guestId')!,
      );
    }
    return null;
  }

  static List<GuestSession> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <GuestSession>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = GuestSession.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, GuestSession> mapFromJson(dynamic json) {
    final map = <String, GuestSession>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = GuestSession.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of GuestSession-objects as value to a dart map
  static Map<String, List<GuestSession>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<GuestSession>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = GuestSession.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'guestToken',
    'guestId',
  };
}

