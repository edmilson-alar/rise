//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of rise_api;

class AppConfig {
  /// Returns a new [AppConfig] instance.
  AppConfig({
    required this.app,
    required this.minimumVersion,
    required this.latestVersion,
  });

  AppKind app;

  String minimumVersion;

  String latestVersion;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AppConfig &&
    other.app == app &&
    other.minimumVersion == minimumVersion &&
    other.latestVersion == latestVersion;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (app.hashCode) +
    (minimumVersion.hashCode) +
    (latestVersion.hashCode);

  @override
  String toString() => 'AppConfig[app=$app, minimumVersion=$minimumVersion, latestVersion=$latestVersion]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'app'] = this.app;
      json[r'minimumVersion'] = this.minimumVersion;
      json[r'latestVersion'] = this.latestVersion;
    return json;
  }

  /// Returns a new [AppConfig] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AppConfig? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "AppConfig[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "AppConfig[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return AppConfig(
        app: AppKind.fromJson(json[r'app'])!,
        minimumVersion: mapValueOfType<String>(json, r'minimumVersion')!,
        latestVersion: mapValueOfType<String>(json, r'latestVersion')!,
      );
    }
    return null;
  }

  static List<AppConfig> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AppConfig>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AppConfig.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AppConfig> mapFromJson(dynamic json) {
    final map = <String, AppConfig>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AppConfig.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AppConfig-objects as value to a dart map
  static Map<String, List<AppConfig>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AppConfig>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AppConfig.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'app',
    'minimumVersion',
    'latestVersion',
  };
}

