import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rise_api/api.dart';
import 'package:rise_auth/rise_auth.dart';
import 'package:rise_design/rise_design.dart';
import 'package:rise_l10n/rise_l10n.dart';

import 'home.dart';

/// Keep in step with `version` in pubspec.yaml (sent as `X-App: merchant/<version>`).
const String appVersion = '0.2.0';

const merchantApp = RiseAppInfo(
  kind: AppKind.merchant,
  version: appVersion,
  storeUrl: 'https://play.google.com/store/apps/details?id=mz.co.rise.merchant',
);

/// M-01/M-02: phone or email as equal choices; the device is remembered 30 days.
const merchantSignIn = SignInOptions(
  appName: 'Rise Merchant',
  tagline: _tagline,
  email: EmailOption.tabs,
  longTitle: false,
  rememberNote: true,
);

String _tagline(RiseStrings s) => s.merchantTagline;

final merchantRouterProvider = Provider<GoRouter>(
  (ref) => buildRiseRouter(ref, options: merchantSignIn, home: (_) => const MerchantHome()),
);

class MerchantApp extends StatelessWidget {
  const MerchantApp({super.key});

  @override
  Widget build(BuildContext context) => RiseAuthApp(
        title: 'Rise Merchant',
        theme: RiseTheme.light(RiseAudience.merchant),
        router: merchantRouterProvider,
      );
}
