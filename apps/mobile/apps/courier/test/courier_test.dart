import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rise_api/api.dart';
import 'package:rise_auth/rise_auth.dart';
import 'package:rise_auth/testing.dart';
import 'package:rise_design/rise_design.dart';

import 'support.dart';

void main() {
  Future<FakeAuthGateway> toCode(WidgetTester tester, [FakeAuthGateway? g]) async {
    final gateway = await startApp(tester, gateway: g);
    await typePhone(tester, '861234567');
    await tapText(tester, 'Receber código');
    return gateway;
  }

  group('behaviour', () {
    testWidgets('COU_2_couriers_sign_in_with_phone_and_code_only', (tester) async {
      await startApp(tester);
      expect(find.text('Entrar'), findsOneWidget);
      expect(find.text('Usar email'), findsNothing);
      expect(find.text('Email'), findsNothing);
    });

    testWidgets('K_01_main_action_is_large_enough_for_gloves', (tester) async {
      await startApp(tester);
      final size = tester.getSize(find.ancestor(of: find.text('Receber código'), matching: find.byType(Material)).first);
      expect(size.height, greaterThanOrEqualTo(RiseControl.courier));
    });

    testWidgets('K_02_code_signs_in_to_the_holding_screen', (tester) async {
      final g = await toCode(tester);
      expect(g.requests.single.$1, '+258861234567');
      await typeCode(tester, '4821');
      expect(find.text('O registo de estafeta abre na próxima versão'), findsOneWidget);
      await tapText(tester, 'Terminar sessão');
      expect(find.text('Entrar'), findsOneWidget);
    });

    testWidgets('K_02_locks_after_three_wrong_codes', (tester) async {
      await toCode(tester);
      for (final c in ['1111', '2222', '3333']) {
        await typeCode(tester, c);
      }
      expect(find.text('Demasiadas tentativas erradas. Pode tentar de novo em 5:00.'), findsOneWidget);
    });

    testWidgets('approved courier sees that deliveries come next', (tester) async {
      await startApp(tester, gateway: courierGateway()..restored = fakeMe(roles: [Role.courier]));
      expect(find.text('Está aprovado como estafeta'), findsOneWidget);
    });
  });

  group('goldens', () {
    testWidgets('K-01', (tester) async {
      await startApp(tester);
      await golden(tester, 'k01_phone_empty');
      await typePhone(tester, '861234567');
      await golden(tester, 'k01_phone_typed');
    });

    testWidgets('K-01 invalid number', (tester) async {
      final g = courierGateway()
        ..onRequest = (_, _) async => throw fakeProblem(
              ProblemCode.invalidPhone,
              detail: 'Este número não é válido. Use um celular de Moçambique: 9 dígitos a começar por 84, 85, 86 ou 87.',
            );
      await startApp(tester, gateway: g);
      await typePhone(tester, '821234567');
      await tapText(tester, 'Receber código');
      await golden(tester, 'k01_invalid_number');
    });

    testWidgets('K-01 offline', (tester) async {
      final g = courierGateway()..onRequest = (_, _) async => throw const RiseProblem.network();
      await startApp(tester, gateway: g);
      await typePhone(tester, '861234567');
      await tapText(tester, 'Receber código');
      await golden(tester, 'k01_offline');
    });

    testWidgets('K-02', (tester) async {
      await toCode(tester);
      await golden(tester, 'k02_code_sent');
      await tester.enterText(find.byKey(const ValueKey('rise-code-field')), '48');
      await settle(tester);
      await golden(tester, 'k02_typing');
    });

    testWidgets('K-02 wrong code', (tester) async {
      await toCode(tester);
      await typeCode(tester, '1111');
      await golden(tester, 'k02_wrong_code');
    });

    testWidgets('K-02 locked', (tester) async {
      await toCode(tester);
      for (final c in ['1111', '2222', '3333']) {
        await typeCode(tester, c);
      }
      await golden(tester, 'k02_locked');
    });

    testWidgets('Holding screen', (tester) async {
      await startApp(tester, gateway: courierGateway()..restored = fakeMe());
      await golden(tester, 'k_holding');
    });
  });
}
