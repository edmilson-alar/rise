import 'package:rise_l10n/rise_l10n.dart';

import '../problem.dart';

/// The sentence a screen shows for a problem: the core's `detail` when it is the best
/// explanation, our own words when the screen adds live numbers (attempts, countdowns).
String problemMessage(RiseStrings s, RiseProblem p) {
  switch (p.code) {
    case ProblemCode.network:
      return s.errorNetwork;
    case ProblemCode.invalidPhone:
      return p.detail ?? s.invalidPhone;
    case ProblemCode.invalidEmail:
      return p.detail ?? s.invalidEmail;
    case ProblemCode.codeInvalid:
      final left = p.attemptsLeft;
      return left != null ? s.codeWrong(left) : (p.detail ?? s.codeWrong(1));
    case ProblemCode.codeExpired:
      return s.codeExpired;
    case ProblemCode.userBlocked:
      return p.detail ?? s.userBlocked;
    case ProblemCode.refreshInvalid:
    case ProblemCode.refreshReused:
    case ProblemCode.authRequired:
      return s.sessionEnded;
    default:
      return p.detail ?? s.errorGeneric;
  }
}
