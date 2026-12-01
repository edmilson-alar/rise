//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of rise_api;


class AdminSettingsApi {
  AdminSettingsApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Change one setting, with a reason (platform admin; audited)
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] key (required):
  ///
  /// * [SettingChange] settingChange (required):
  Future<Response> changeSettingWithHttpInfo(String key, SettingChange settingChange,) async {
    // ignore: prefer_const_declarations
    final path = r'/admin/settings/{key}'
      .replaceAll('{key}', key);

    // ignore: prefer_final_locals
    Object? postBody = settingChange;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'PATCH',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Change one setting, with a reason (platform admin; audited)
  ///
  /// Parameters:
  ///
  /// * [String] key (required):
  ///
  /// * [SettingChange] settingChange (required):
  Future<Setting?> changeSetting(String key, SettingChange settingChange,) async {
    final response = await changeSettingWithHttpInfo(key, settingChange,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Setting',) as Setting;
    
    }
    return null;
  }

  /// Past values of one setting
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] key (required):
  Future<Response> getSettingHistoryWithHttpInfo(String key,) async {
    // ignore: prefer_const_declarations
    final path = r'/admin/settings/{key}/history'
      .replaceAll('{key}', key);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Past values of one setting
  ///
  /// Parameters:
  ///
  /// * [String] key (required):
  Future<List<SettingHistoryEntry>?> getSettingHistory(String key,) async {
    final response = await getSettingHistoryWithHttpInfo(key,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<SettingHistoryEntry>') as List)
        .cast<SettingHistoryEntry>()
        .toList(growable: false);

    }
    return null;
  }

  /// All configurable settings with current values (screen A-21)
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listSettingsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/admin/settings';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// All configurable settings with current values (screen A-21)
  Future<List<Setting>?> listSettings() async {
    final response = await listSettingsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<Setting>') as List)
        .cast<Setting>()
        .toList(growable: false);

    }
    return null;
  }
}
