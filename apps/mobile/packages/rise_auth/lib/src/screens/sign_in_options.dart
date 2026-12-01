import 'package:rise_design/rise_design.dart';
import 'package:rise_l10n/rise_l10n.dart';

/// How the app offers email next to the phone number.
enum EmailOption {
  /// Phone only (Rise Courier, COU-2).
  none,

  /// A text button under the field switches to email (Rise, C-02).
  link,

  /// Phone and email as two equal choices (Rise Merchant, M-01).
  tabs,
}

/// What differs between the apps' sign-in screens. Sizes come from the theme's audience.
class SignInOptions {
  const SignInOptions({
    required this.appName,
    this.tagline,
    this.email = EmailOption.none,
    this.longTitle = true,
    this.rememberNote = false,
  });

  final String appName;

  /// The line under the app name on the brand panel.
  final String Function(RiseStrings s)? tagline;

  RiseBrand brandFor(RiseStrings s) => RiseBrand(appName: appName, tagline: tagline?.call(s));
  final EmailOption email;

  /// "Entrar ou criar conta" (apps that create accounts) or just "Entrar".
  final bool longTitle;

  /// Shows "this device stays signed in for 30 days" on the code screen (merchant).
  final bool rememberNote;
}
