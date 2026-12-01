import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rise_api/api.dart';
import 'package:rise_auth/rise_auth.dart';
import 'package:rise_design/rise_design.dart';

import 'home.dart';

/// Keep in step with `version` in pubspec.yaml (sent as `X-App: customer/<version>`).
const String appVersion = '0.2.0';

const customerApp = RiseAppInfo(
  kind: AppKind.customer,
  version: appVersion,
  storeUrl: 'https://play.google.com/store/apps/details?id=mz.co.rise.customer',
);

/// C-02 offers email as an alternative; new accounts give their first name.
const customerSignIn = SignInOptions(
  appName: 'Rise',
  email: EmailOption.link,
);

final customerRouterProvider = Provider<GoRouter>(
  (ref) => buildRiseRouter(ref, options: customerSignIn, home: (_) => const CustomerHome()),
);

class CustomerApp extends StatelessWidget {
  const CustomerApp({super.key});

  @override
  Widget build(BuildContext context) => RiseAuthApp(
        title: 'Rise',
        theme: RiseTheme.light(RiseAudience.customer),
        router: customerRouterProvider,
      );
}
