import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rise_api/api.dart';
import 'package:rise_auth/rise_auth.dart';
import 'package:rise_design/rise_design.dart';

import 'home.dart';

/// Keep in step with `version` in pubspec.yaml (sent as `X-App: courier/<version>`).
const String appVersion = '0.2.0';

const courierApp = RiseAppInfo(
  kind: AppKind.courier,
  version: appVersion,
  storeUrl: 'https://play.google.com/store/apps/details?id=mz.co.rise.courier',
);

/// COU-2: phone and code only; short title, one action per step.
const courierSignIn = SignInOptions(
  appName: 'Rise Courier',
  longTitle: false,
);

final courierRouterProvider = Provider<GoRouter>(
  (ref) => buildRiseRouter(ref, options: courierSignIn, home: (_) => const CourierHome()),
);

class CourierApp extends StatelessWidget {
  const CourierApp({super.key});

  @override
  Widget build(BuildContext context) => RiseAuthApp(
        title: 'Rise Courier',
        theme: RiseTheme.light(RiseAudience.courier),
        router: courierRouterProvider,
      );
}
