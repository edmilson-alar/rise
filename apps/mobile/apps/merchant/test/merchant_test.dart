import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rise_api/api.dart';
import 'package:rise_auth/rise_auth.dart';
import 'package:rise_auth/testing.dart';

import 'support.dart';

void main() {
  Future<FakeAuthGateway> toCode(WidgetTester tester, {FakeAuthGateway? g, Size size = phone, bool email = false}) async {
    final gateway = await startApp(tester, gateway: g, size: size);
    if (email) {
      await tapText(tester, 'Email');
      await typeEmail(tester, 'joao@lojadoze.co.mz');
    } else {
      await typePhone(tester, '841234567');
    }
    await tapText(tester, 'Receber código');
    return gateway;
  }

  FakeAuthGateway noAccess() =>
      merchantGateway()..onVerify = (_, _) async => throw fakeProblem(ProblemCode.noAccess, status: 403);

  group('behaviour', () {
    testWidgets('M_01_offers_phone_or_email', (tester) async {
      final g = await toCode(tester, email: true);
      expect(g.requests.single.$1, 'joao@lojadoze.co.mz');
      expect(find.text('Enviámos um código de 4 dígitos para joao@lojadoze.co.mz.'), findsOneWidget);
    });

    testWidgets('M_02_says_the_device_is_remembered_for_30_days', (tester) async {
      await toCode(tester);
      expect(find.text('Este aparelho fica com a sessão iniciada durante 30 dias.'), findsOneWidget);
      await typeCode(tester, '4821');
      expect(find.text('Olá, João'), findsOneWidget);
      expect(find.text('Sessão iniciada neste aparelho até 31 dez 2026.'), findsOneWidget);
    });

    testWidgets('AUTH_NO_ACCESS_explains_how_to_get_an_invitation', (tester) async {
      await toCode(tester, g: noAccess());
      await typeCode(tester, '4821');
      expect(find.text('Sem acesso a nenhuma loja'), findsOneWidget);
      expect(
        find.text(
          '+258 84 123 4567 não está ligado a nenhuma loja na Rise. Peça ao dono da loja para o convidar e depois entre de novo.',
        ),
        findsOneWidget,
      );
      await tapText(tester, 'Entrar com outro número ou email');
      expect(find.text('Entrar'), findsOneWidget);
    });

    testWidgets('a stored session without a merchant role is not let in', (tester) async {
      final g = merchantGateway()..restored = fakeMe(roles: [Role.customer]);
      await startApp(tester, gateway: g);
      expect(find.text('Sem acesso a nenhuma loja'), findsOneWidget);
      expect(g.signOuts, 1);
    });

    testWidgets('M_01_landscape_tablet_shows_the_brand_panel_beside_the_form', (tester) async {
      await startApp(tester, size: tablet);
      final title = tester.getTopLeft(find.text('Entrar'));
      expect(title.dx, greaterThan(1280 * 0.38));
      expect(find.text('Para a equipa da loja'), findsOneWidget);
    });
  });

  group('goldens', () {
    for (final (size, suffix) in [(phone, 'phone'), (tablet, 'tablet')]) {
      testWidgets('M-01 $suffix', (tester) async {
        await startApp(tester, size: size);
        await typePhone(tester, '841234567');
        await golden(tester, 'm01_phone_$suffix');
      });

      testWidgets('M-01 email $suffix', (tester) async {
        await startApp(tester, size: size);
        await tapText(tester, 'Email');
        await typeEmail(tester, 'joao@lojadoze.co.mz');
        await golden(tester, 'm01_email_$suffix');
      });

      testWidgets('M-02 $suffix', (tester) async {
        await toCode(tester, size: size);
        await golden(tester, 'm02_code_$suffix');
      });

      testWidgets('M-02 wrong code $suffix', (tester) async {
        await toCode(tester, size: size);
        await typeCode(tester, '1111');
        await golden(tester, 'm02_wrong_code_$suffix');
      });

      testWidgets('No access $suffix', (tester) async {
        await toCode(tester, g: noAccess(), size: size);
        await typeCode(tester, '4821');
        await golden(tester, 'm_no_access_$suffix');
      });

      testWidgets('Signed in $suffix', (tester) async {
        await startApp(tester, size: size, gateway: merchantGateway()..restored = fakeMe(firstName: 'João', roles: [Role.storeManager]));
        await golden(tester, 'm_home_$suffix');
      });
    }
  });
}
