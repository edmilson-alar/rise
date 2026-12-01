//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of rise_api;


class AuthApi {
  AuthApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Sign out this device (ends the session of the access token)
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> logoutWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/auth/logout';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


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

  /// Sign out this device (ends the session of the access token)
  Future<void> logout() async {
    final response = await logoutWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// Exchange a refresh token for a new token pair (rotation)
  ///
  /// Refresh tokens are single-use. Reusing one revokes the whole session (AUTH_REFRESH_REUSED). Blocked or deactivated users are refused. 
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [RefreshRequest] refreshRequest (required):
  Future<Response> refreshSessionWithHttpInfo(RefreshRequest refreshRequest,) async {
    // ignore: prefer_const_declarations
    final path = r'/auth/refresh';

    // ignore: prefer_final_locals
    Object? postBody = refreshRequest;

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

  /// Exchange a refresh token for a new token pair (rotation)
  ///
  /// Refresh tokens are single-use. Reusing one revokes the whole session (AUTH_REFRESH_REUSED). Blocked or deactivated users are refused. 
  ///
  /// Parameters:
  ///
  /// * [RefreshRequest] refreshRequest (required):
  Future<Session?> refreshSession(RefreshRequest refreshRequest,) async {
    final response = await refreshSessionWithHttpInfo(refreshRequest,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Session',) as Session;
    
    }
    return null;
  }

  /// Send a one-time sign-in code to a phone or email (BR-1, BR-2)
  ///
  /// Phone targets get the code by WhatsApp, falling back to SMS without user action. `channel: sms` forces SMS (\"use SMS instead\"). Email targets get it by email. Limits: 3 requests per 15 minutes, 30 seconds between requests. 
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [CodeRequest] codeRequest (required):
  Future<Response> requestCodeWithHttpInfo(CodeRequest codeRequest,) async {
    // ignore: prefer_const_declarations
    final path = r'/auth/code/request';

    // ignore: prefer_final_locals
    Object? postBody = codeRequest;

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

  /// Send a one-time sign-in code to a phone or email (BR-1, BR-2)
  ///
  /// Phone targets get the code by WhatsApp, falling back to SMS without user action. `channel: sms` forces SMS (\"use SMS instead\"). Email targets get it by email. Limits: 3 requests per 15 minutes, 30 seconds between requests. 
  ///
  /// Parameters:
  ///
  /// * [CodeRequest] codeRequest (required):
  Future<CodeSent?> requestCode(CodeRequest codeRequest,) async {
    final response = await requestCodeWithHttpInfo(codeRequest,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'CodeSent',) as CodeSent;
    
    }
    return null;
  }

  /// First step of staff sign-in, email and password (ADM-1)
  ///
  /// On success an emailed code is sent and a challenge is returned; the second step is POST /auth/staff/verify. 5 wrong passwords lock the account for 15 minutes. 
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [StaffLogin] staffLogin (required):
  Future<Response> staffLoginWithHttpInfo(StaffLogin staffLogin,) async {
    // ignore: prefer_const_declarations
    final path = r'/auth/staff/login';

    // ignore: prefer_final_locals
    Object? postBody = staffLogin;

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

  /// First step of staff sign-in, email and password (ADM-1)
  ///
  /// On success an emailed code is sent and a challenge is returned; the second step is POST /auth/staff/verify. 5 wrong passwords lock the account for 15 minutes. 
  ///
  /// Parameters:
  ///
  /// * [StaffLogin] staffLogin (required):
  Future<StaffChallenge?> staffLogin(StaffLogin staffLogin,) async {
    final response = await staffLoginWithHttpInfo(staffLogin,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'StaffChallenge',) as StaffChallenge;
    
    }
    return null;
  }

  /// Email a link to set a new password (A-01 reset password)
  ///
  /// Always answers 202, so it never reveals whether the email exists.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [StaffPasswordReset] staffPasswordReset (required):
  Future<Response> staffPasswordResetWithHttpInfo(StaffPasswordReset staffPasswordReset,) async {
    // ignore: prefer_const_declarations
    final path = r'/auth/staff/password-reset';

    // ignore: prefer_final_locals
    Object? postBody = staffPasswordReset;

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

  /// Email a link to set a new password (A-01 reset password)
  ///
  /// Always answers 202, so it never reveals whether the email exists.
  ///
  /// Parameters:
  ///
  /// * [StaffPasswordReset] staffPasswordReset (required):
  Future<void> staffPasswordReset(StaffPasswordReset staffPasswordReset,) async {
    final response = await staffPasswordResetWithHttpInfo(staffPasswordReset,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// Set a password from an invitation or reset link
  ///
  /// Passwords need at least 12 characters. Setting one ends all the user's sessions.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [StaffSetPassword] staffSetPassword (required):
  Future<Response> staffSetPasswordWithHttpInfo(StaffSetPassword staffSetPassword,) async {
    // ignore: prefer_const_declarations
    final path = r'/auth/staff/password';

    // ignore: prefer_final_locals
    Object? postBody = staffSetPassword;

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

  /// Set a password from an invitation or reset link
  ///
  /// Passwords need at least 12 characters. Setting one ends all the user's sessions.
  ///
  /// Parameters:
  ///
  /// * [StaffSetPassword] staffSetPassword (required):
  Future<void> staffSetPassword(StaffSetPassword staffSetPassword,) async {
    final response = await staffSetPasswordWithHttpInfo(staffSetPassword,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// Second step of staff sign-in, the emailed code (ADM-1)
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [StaffVerify] staffVerify (required):
  Future<Response> staffVerifyWithHttpInfo(StaffVerify staffVerify,) async {
    // ignore: prefer_const_declarations
    final path = r'/auth/staff/verify';

    // ignore: prefer_final_locals
    Object? postBody = staffVerify;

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

  /// Second step of staff sign-in, the emailed code (ADM-1)
  ///
  /// Parameters:
  ///
  /// * [StaffVerify] staffVerify (required):
  Future<Session?> staffVerify(StaffVerify staffVerify,) async {
    final response = await staffVerifyWithHttpInfo(staffVerify,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Session',) as Session;
    
    }
    return null;
  }

  /// Start a guest session for browsing and building a cart (CUS-2)
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [GuestStart] guestStart (required):
  Future<Response> startGuestSessionWithHttpInfo(GuestStart guestStart,) async {
    // ignore: prefer_const_declarations
    final path = r'/auth/guest';

    // ignore: prefer_final_locals
    Object? postBody = guestStart;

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

  /// Start a guest session for browsing and building a cart (CUS-2)
  ///
  /// Parameters:
  ///
  /// * [GuestStart] guestStart (required):
  Future<GuestSession?> startGuestSession(GuestStart guestStart,) async {
    final response = await startGuestSessionWithHttpInfo(guestStart,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'GuestSession',) as GuestSession;
    
    }
    return null;
  }

  /// Check a one-time code and sign in, creating the account when new (CUS-1)
  ///
  /// Codes: 4 digits, valid 5 minutes; 3 wrong attempts lock verification for 5 minutes. A new phone or email creates a user (customer and courier apps only; `profileComplete` is false until the first name is set with PATCH /me). The merchant app only admits users with a merchant role (AUTH_NO_ACCESS otherwise). With `guestToken`, the guest's carts and addresses move to the account (CUS-2, BR-3). 
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [CodeVerify] codeVerify (required):
  Future<Response> verifyCodeWithHttpInfo(CodeVerify codeVerify,) async {
    // ignore: prefer_const_declarations
    final path = r'/auth/code/verify';

    // ignore: prefer_final_locals
    Object? postBody = codeVerify;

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

  /// Check a one-time code and sign in, creating the account when new (CUS-1)
  ///
  /// Codes: 4 digits, valid 5 minutes; 3 wrong attempts lock verification for 5 minutes. A new phone or email creates a user (customer and courier apps only; `profileComplete` is false until the first name is set with PATCH /me). The merchant app only admits users with a merchant role (AUTH_NO_ACCESS otherwise). With `guestToken`, the guest's carts and addresses move to the account (CUS-2, BR-3). 
  ///
  /// Parameters:
  ///
  /// * [CodeVerify] codeVerify (required):
  Future<Session?> verifyCode(CodeVerify codeVerify,) async {
    final response = await verifyCodeWithHttpInfo(codeVerify,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Session',) as Session;
    
    }
    return null;
  }
}
