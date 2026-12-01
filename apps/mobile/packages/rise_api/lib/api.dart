//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

library rise_api;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:http/http.dart';
import 'package:intl/intl.dart';
import 'package:meta/meta.dart';

part 'api_client.dart';
part 'api_helper.dart';
part 'api_exception.dart';
part 'auth/authentication.dart';
part 'auth/api_key_auth.dart';
part 'auth/oauth.dart';
part 'auth/http_basic_auth.dart';
part 'auth/http_bearer_auth.dart';

part 'api/admin_audit_api.dart';
part 'api/admin_settings_api.dart';
part 'api/admin_staff_api.dart';
part 'api/auth_api.dart';
part 'api/me_api.dart';
part 'api/platform_api.dart';

part 'model/app_config.dart';
part 'model/app_kind.dart';
part 'model/audit_entry.dart';
part 'model/audit_entry_page.dart';
part 'model/code_channel.dart';
part 'model/code_request.dart';
part 'model/code_sent.dart';
part 'model/code_verify.dart';
part 'model/device.dart';
part 'model/field_error.dart';
part 'model/guest_session.dart';
part 'model/guest_start.dart';
part 'model/language.dart';
part 'model/me.dart';
part 'model/me_update.dart';
part 'model/ping.dart';
part 'model/problem.dart';
part 'model/refresh_request.dart';
part 'model/role.dart';
part 'model/role_grant.dart';
part 'model/session.dart';
part 'model/setting.dart';
part 'model/setting_change.dart';
part 'model/setting_history_entry.dart';
part 'model/staff_challenge.dart';
part 'model/staff_invite.dart';
part 'model/staff_login.dart';
part 'model/staff_password_reset.dart';
part 'model/staff_role.dart';
part 'model/staff_set_password.dart';
part 'model/staff_update.dart';
part 'model/staff_user.dart';
part 'model/staff_user_page.dart';
part 'model/staff_verify.dart';


/// An [ApiClient] instance that uses the default values obtained from
/// the OpenAPI specification file.
var defaultApiClient = ApiClient();

const _delimiters = {'csv': ',', 'ssv': ' ', 'tsv': '\t', 'pipes': '|'};
const _dateEpochMarker = 'epoch';
const _deepEquality = DeepCollectionEquality();
final _dateFormatter = DateFormat('yyyy-MM-dd');
final _regList = RegExp(r'^List<(.*)>$');
final _regSet = RegExp(r'^Set<(.*)>$');
final _regMap = RegExp(r'^Map<String,(.*)>$');

bool _isEpochMarker(String? pattern) => pattern == _dateEpochMarker || pattern == '/$_dateEpochMarker/';
