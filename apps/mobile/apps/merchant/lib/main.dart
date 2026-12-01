import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rise_auth/rise_auth.dart';

import 'app.dart';

/// API address, set per environment at build time:
/// flutter run --dart-define=API_BASE_URL=https://.../api/v1
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://rise-api.91-108-113-173.sslip.io/api/v1',
);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final client = RiseApiClient(basePath: apiBaseUrl, app: merchantApp, store: SecureTokenStore());
  runApp(ProviderScope(
    overrides: [
      authGatewayProvider.overrideWithValue(ApiAuthGateway(client)),
      authPolicyProvider.overrideWithValue(AuthPolicy.merchant),
    ],
    child: const MerchantApp(),
  ));
}
