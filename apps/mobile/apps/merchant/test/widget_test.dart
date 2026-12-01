import 'package:flutter_test/flutter_test.dart';
import 'package:rise_api/api.dart';

import 'package:merchant/main.dart';

class _FakePlatformApi extends PlatformApi {
  _FakePlatformApi() : super(ApiClient());

  @override
  Future<Ping?> ping() async => Ping(status: 'ok', service: 'rise-core', version: '0.1.0');
}

void main() {
  testWidgets('starter screen shows the app name and the API status', (tester) async {
    await tester.pumpWidget(RiseApp(api: _FakePlatformApi()));
    expect(find.text('Rise Merchant'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Servidor: ok (rise-core 0.1.0)'), findsOneWidget);
  });
}
