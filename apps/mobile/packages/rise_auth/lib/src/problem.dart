import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:rise_api/api.dart';

/// Stable problem codes from the contract (Problem schema) that the apps react to.
abstract final class ProblemCode {
  static const network = 'NETWORK';
  static const unknown = 'UNKNOWN';
  static const invalidPhone = 'AUTH_INVALID_PHONE';
  static const invalidEmail = 'AUTH_INVALID_EMAIL';
  static const tooManyRequests = 'AUTH_TOO_MANY_REQUESTS';
  static const resendTooSoon = 'AUTH_RESEND_TOO_SOON';
  static const codeInvalid = 'AUTH_CODE_INVALID';
  static const codeExpired = 'AUTH_CODE_EXPIRED';
  static const codeLocked = 'AUTH_CODE_LOCKED';
  static const userBlocked = 'AUTH_USER_BLOCKED';
  static const noAccess = 'AUTH_NO_ACCESS';
  static const refreshInvalid = 'AUTH_REFRESH_INVALID';
  static const refreshReused = 'AUTH_REFRESH_REUSED';
  static const authRequired = 'AUTH_REQUIRED';
  static const validationFailed = 'VALIDATION_FAILED';
  static const updateRequired = 'APP_UPDATE_REQUIRED';
}

/// An RFC 7807 problem from the core, or a network failure, in one shape the screens use.
class RiseProblem implements Exception {
  const RiseProblem({
    required this.status,
    required this.code,
    this.detail,
    this.retryAfterSeconds,
    this.attemptsLeft,
  });

  const RiseProblem.network() : this(status: 0, code: ProblemCode.network);

  final int status;
  final String code;

  /// The message for the user, already in their language. Show it when present.
  final String? detail;
  final int? retryAfterSeconds;
  final int? attemptsLeft;

  bool get isNetwork => code == ProblemCode.network;

  /// Turns whatever a call threw into a problem.
  factory RiseProblem.from(Object error) {
    if (error is RiseProblem) return error;
    if (error is SocketException || error is TimeoutException || error is http.ClientException) {
      return const RiseProblem.network();
    }
    if (error is ApiException) {
      final inner = error.innerException;
      if (inner != null) return const RiseProblem.network();
      final body = error.message;
      if (body != null && body.isNotEmpty) {
        try {
          final json = jsonDecode(body);
          if (json is Map<String, dynamic>) {
            return RiseProblem(
              status: (json['status'] as num?)?.toInt() ?? error.code,
              code: json['code'] as String? ?? ProblemCode.unknown,
              detail: json['detail'] as String?,
              retryAfterSeconds: (json['retryAfterSeconds'] as num?)?.toInt(),
              attemptsLeft: (json['attemptsLeft'] as num?)?.toInt(),
            );
          }
        } on FormatException {
          // Not a problem body: fall through.
        }
      }
      return RiseProblem(status: error.code, code: ProblemCode.unknown);
    }
    return const RiseProblem(status: 0, code: ProblemCode.unknown);
  }

  @override
  String toString() => 'RiseProblem($status $code${detail == null ? '' : ': $detail'})';
}
