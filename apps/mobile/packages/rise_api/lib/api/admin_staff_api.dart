//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of rise_api;


class AdminStaffApi {
  AdminStaffApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// One staff user
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  Future<Response> getStaffWithHttpInfo(String id,) async {
    // ignore: prefer_const_declarations
    final path = r'/admin/staff/{id}'
      .replaceAll('{id}', id);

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

  /// One staff user
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  Future<StaffUser?> getStaff(String id,) async {
    final response = await getStaffWithHttpInfo(id,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StaffUser',) as StaffUser;
    
    }
    return null;
  }

  /// Invite a staff user; they get an email to set a password
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [StaffInvite] staffInvite (required):
  Future<Response> inviteStaffWithHttpInfo(StaffInvite staffInvite,) async {
    // ignore: prefer_const_declarations
    final path = r'/admin/staff';

    // ignore: prefer_final_locals
    Object? postBody = staffInvite;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Invite a staff user; they get an email to set a password
  ///
  /// Parameters:
  ///
  /// * [StaffInvite] staffInvite (required):
  Future<StaffUser?> inviteStaff(StaffInvite staffInvite,) async {
    final response = await inviteStaffWithHttpInfo(staffInvite,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StaffUser',) as StaffUser;
    
    }
    return null;
  }

  /// Staff users (platform admin)
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [int] page:
  ///   Zero-based page number
  ///
  /// * [int] size:
  ///
  /// * [String] q:
  ///   Search name or email
  Future<Response> listStaffWithHttpInfo({ int? page, int? size, String? q, }) async {
    // ignore: prefer_const_declarations
    final path = r'/admin/staff';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (page != null) {
      queryParams.addAll(_queryParams('', 'page', page));
    }
    if (size != null) {
      queryParams.addAll(_queryParams('', 'size', size));
    }
    if (q != null) {
      queryParams.addAll(_queryParams('', 'q', q));
    }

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

  /// Staff users (platform admin)
  ///
  /// Parameters:
  ///
  /// * [int] page:
  ///   Zero-based page number
  ///
  /// * [int] size:
  ///
  /// * [String] q:
  ///   Search name or email
  Future<StaffUserPage?> listStaff({ int? page, int? size, String? q, }) async {
    final response = await listStaffWithHttpInfo( page: page, size: size, q: q, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StaffUserPage',) as StaffUserPage;
    
    }
    return null;
  }

  /// Change a staff user's role or deactivate/reactivate them
  ///
  /// Nobody can change their own role or deactivate themselves. Deactivation ends all the user's sessions (access lost within 1 minute). Audited. 
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [StaffUpdate] staffUpdate (required):
  Future<Response> updateStaffWithHttpInfo(String id, StaffUpdate staffUpdate,) async {
    // ignore: prefer_const_declarations
    final path = r'/admin/staff/{id}'
      .replaceAll('{id}', id);

    // ignore: prefer_final_locals
    Object? postBody = staffUpdate;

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

  /// Change a staff user's role or deactivate/reactivate them
  ///
  /// Nobody can change their own role or deactivate themselves. Deactivation ends all the user's sessions (access lost within 1 minute). Audited. 
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [StaffUpdate] staffUpdate (required):
  Future<StaffUser?> updateStaff(String id, StaffUpdate staffUpdate,) async {
    final response = await updateStaffWithHttpInfo(id, staffUpdate,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StaffUser',) as StaffUser;
    
    }
    return null;
  }
}
