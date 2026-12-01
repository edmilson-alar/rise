//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of rise_api;


class AdminAuditApi {
  AdminAuditApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Search the audit log (finance officer, platform admin); entries are never edited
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
  /// * [String] actorId:
  ///
  /// * [String] recordType:
  ///
  /// * [String] recordId:
  ///
  /// * [String] action:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  Future<Response> listAuditEntriesWithHttpInfo({ int? page, int? size, String? actorId, String? recordType, String? recordId, String? action, DateTime? from, DateTime? to, }) async {
    // ignore: prefer_const_declarations
    final path = r'/admin/audit';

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
    if (actorId != null) {
      queryParams.addAll(_queryParams('', 'actorId', actorId));
    }
    if (recordType != null) {
      queryParams.addAll(_queryParams('', 'recordType', recordType));
    }
    if (recordId != null) {
      queryParams.addAll(_queryParams('', 'recordId', recordId));
    }
    if (action != null) {
      queryParams.addAll(_queryParams('', 'action', action));
    }
    if (from != null) {
      queryParams.addAll(_queryParams('', 'from', from));
    }
    if (to != null) {
      queryParams.addAll(_queryParams('', 'to', to));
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

  /// Search the audit log (finance officer, platform admin); entries are never edited
  ///
  /// Parameters:
  ///
  /// * [int] page:
  ///   Zero-based page number
  ///
  /// * [int] size:
  ///
  /// * [String] actorId:
  ///
  /// * [String] recordType:
  ///
  /// * [String] recordId:
  ///
  /// * [String] action:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  Future<AuditEntryPage?> listAuditEntries({ int? page, int? size, String? actorId, String? recordType, String? recordId, String? action, DateTime? from, DateTime? to, }) async {
    final response = await listAuditEntriesWithHttpInfo( page: page, size: size, actorId: actorId, recordType: recordType, recordId: recordId, action: action, from: from, to: to, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'AuditEntryPage',) as AuditEntryPage;
    
    }
    return null;
  }
}
