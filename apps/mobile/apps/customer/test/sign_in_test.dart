import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rise_api/api.dart';
import 'package:rise_auth/rise_auth.dart';
import 'package:rise_auth/testing.dart';

import 'support.dart';

void main() {
  testWidgets('C_02_sends_code_by_whatsapp_and_opens_code_screen', (tester) async {
    final g = await startApp(tester);
    expect(find.text('Entrar ou criar conta'), findsOneWidget);
    expect(find.text('Vamos enviar um código por WhatsApp. Se não chegar, enviamos por SMS.'), findsOneWidget);

    await typePhone(tester, '841234567');
    expect(find.text('84 123 4567'), findsOneWidget);
    await tapText(tester, 'Receber código');

    expect(g.requests.single, ('+258841234567', null));
    expect(find.text('Introduza o código'), findsOneWidget);
    expect(find.text('Enviámos um código de 4 dígitos por WhatsApp para +258 84 123 4567.'), findsOneWidget);
  });

  testWidgets('BR_1_invalid_number_shows_the_core_message', (tester) async {
    final g = customerGateway()
      ..onRequest = (_, _) async => throw fakeProblem(ProblemCode.invalidPhone, detail: 'Número inválido.');
    await startApp(tester, gateway: g);
    await typePhone(tester, '821234567');
    await tapText(tester, 'Receber código');
    expect(find.text('Número inválido.'), findsOneWidget);
    expect(find.text('Introduza o código'), findsNothing);
  });

  testWidgets('C_02_switches_to_email', (tester) async {
    final g = await startApp(tester);
    await tapText(tester, 'Usar email');
    expect(find.text('Vamos enviar um código para este email.'), findsOneWidget);
    await typeEmail(tester, 'Ana@Exemplo.co.mz');
    await tapText(tester, 'Receber código');
    expect(g.requests.single.$1, 'Ana@Exemplo.co.mz');
    expect(find.text('Enviámos um código de 4 dígitos para ana@exemplo.co.mz.'), findsOneWidget);
  });

  testWidgets('C_02_keeps_the_number_after_a_network_failure', (tester) async {
    var fail = true;
    final g = customerGateway();
    g.onRequest = (target, channel) async {
      if (fail) throw const RiseProblem.network();
      return CodeSent(target: target, channel: CodeChannel.whatsapp, codeLength: 4, expiresInSeconds: 300, resendAfterSeconds: 30);
    };
    await startApp(tester, gateway: g);
    await typePhone(tester, '841234567');
    await tapText(tester, 'Receber código');
    expect(find.textContaining('Sem ligação ao servidor'), findsOneWidget);
    expect(find.text('84 123 4567'), findsOneWidget);
    fail = false;
    await tapText(tester, 'Receber código');
    expect(find.text('Introduza o código'), findsOneWidget);
  });

  testWidgets('CUS_1_fourth_request_is_refused_with_the_waiting_time', (tester) async {
    final g = customerGateway()
      ..onRequest = (_, _) async =>
          throw fakeProblem(ProblemCode.tooManyRequests, status: 429, retryAfterSeconds: 600);
    await startApp(tester, gateway: g);
    await typePhone(tester, '841234567');
    await tapText(tester, 'Receber código');
    expect(find.text('Já pediu vários códigos. Pode pedir outro em 10:00.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Já pediu vários códigos. Pode pedir outro em 9:58.'), findsOneWidget);
  });

  testWidgets('C_02_a_locked_number_shows_the_lock_countdown', (tester) async {
    final g = customerGateway()
      ..onRequest = (_, _) async => throw fakeProblem(ProblemCode.codeLocked, status: 429, retryAfterSeconds: 240);
    await startApp(tester, gateway: g);
    await typePhone(tester, '841234567');
    await tapText(tester, 'Receber código');
    expect(find.text('Demasiadas tentativas erradas. Pode tentar de novo em 4:00.'), findsOneWidget);
  });

  group('C-03', () {
    Future<FakeAuthGateway> toCode(WidgetTester tester, [FakeAuthGateway? gateway]) async {
      final g = await startApp(tester, gateway: gateway);
      await typePhone(tester, '841234567');
      await tapText(tester, 'Receber código');
      return g;
    }

    testWidgets('C_03_wrong_code_shows_attempts_left_and_clears_the_boxes', (tester) async {
      final g = await toCode(tester);
      await typeCode(tester, '1111');
      expect(g.attempts, ['1111']);
      expect(find.text('Código errado. Tem mais 2 tentativas.'), findsOneWidget);
      expect(find.text('1'), findsNothing);
    });

    testWidgets('C_03_locks_after_three_wrong_codes', (tester) async {
      await toCode(tester);
      for (final code in ['1111', '2222', '3333']) {
        await typeCode(tester, code);
      }
      expect(find.text('Demasiadas tentativas erradas. Pode tentar de novo em 5:00.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Demasiadas tentativas erradas. Pode tentar de novo em 4:59.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 300));
      await settle(tester);
      expect(find.text('Já pode tentar de novo. Peça um código novo.'), findsOneWidget);
      expect(find.text('Reenviar código'), findsOneWidget);
    });

    testWidgets('C_03_resend_after_30_seconds_and_use_sms_instead', (tester) async {
      final g = await toCode(tester);
      expect(find.text('Pode pedir outro código em 0:30'), findsOneWidget);
      expect(find.text('Reenviar código'), findsNothing);
      await tester.pump(const Duration(seconds: 30));
      await settle(tester);
      await tapText(tester, 'Receber por SMS');
      expect(g.requests.last, ('+258841234567', CodeChannel.sms));
      expect(find.text('Enviámos um código de 4 dígitos por SMS para +258 84 123 4567.'), findsOneWidget);
    });

    testWidgets('C_03_expired_code_offers_a_new_code', (tester) async {
      final g = customerGateway()
        ..onVerify = (_, _) async => throw fakeProblem(ProblemCode.codeExpired);
      await toCode(tester, g);
      await typeCode(tester, '4821');
      expect(find.text('O código expirou. Peça um código novo.'), findsOneWidget);
      expect(find.text('Reenviar código'), findsOneWidget);
    });

    testWidgets('BR_4_blocked_user_is_told_why', (tester) async {
      final g = customerGateway()
        ..onVerify = (_, _) async => throw fakeProblem(ProblemCode.userBlocked, status: 403);
      await toCode(tester, g);
      await typeCode(tester, '4821');
      expect(find.text('Esta conta está bloqueada. Contacte o apoio da Rise para saber porquê.'), findsOneWidget);
    });

    testWidgets('C_03_keeps_the_code_after_a_network_failure', (tester) async {
      final g = customerGateway()..onVerify = (_, _) async => throw const RiseProblem.network();
      await toCode(tester, g);
      await typeCode(tester, '4821');
      expect(find.text('4'), findsOneWidget);
      expect(find.textContaining('Sem ligação ao servidor'), findsOneWidget);
    });
  });

  testWidgets('CUS_1_new_account_asks_only_the_first_name', (tester) async {
    final g = FakeAuthGateway(signsInAs: fakeMe(profileComplete: false), isNewUser: true);
    String? saved;
    g.onUpdateName = (name) async {
      saved = name;
      return fakeMe(firstName: name);
    };
    await startApp(tester, gateway: g);
    await typePhone(tester, '841234567');
    await tapText(tester, 'Receber código');
    await typeCode(tester, '4821');
    expect(find.text('Como se chama?'), findsOneWidget);
    await tapText(tester, 'Continuar');
    expect(find.text('Escreva o seu primeiro nome.'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'Tânia');
    await tapText(tester, 'Continuar');
    expect(saved, 'Tânia');
    expect(find.text('Olá, Tânia'), findsOneWidget);
  });

  testWidgets('signed-in placeholder greets by first name and signs out', (tester) async {
    final g = customerGateway()..restored = fakeMe(firstName: 'Ana');
    await startApp(tester, gateway: g);
    expect(find.text('Olá, Ana'), findsOneWidget);
    expect(find.text('Sessão iniciada com +258 84 123 4567.'), findsOneWidget);
    await tapText(tester, 'Terminar sessão');
    expect(g.signOuts, 1);
    expect(find.text('Entrar ou criar conta'), findsOneWidget);
  });

  testWidgets('APP_UPDATE_REQUIRED shows the forced update screen', (tester) async {
    final g = customerGateway()..minimumVersion = '9.0.0';
    await startApp(tester, gateway: g);
    expect(find.text('Esta versão da app já não funciona'), findsOneWidget);
    expect(find.text('Atualizar a app'), findsOneWidget);
  });

  testWidgets('a session ended elsewhere returns to sign-in with the reason', (tester) async {
    final g = customerGateway()..restored = fakeMe();
    await startApp(tester, gateway: g);
    g.eventsController.add(SessionEnded(fakeProblem(ProblemCode.refreshReused, status: 401)));
    await settle(tester);
    expect(find.text('A sessão terminou. Entre de novo para continuar.'), findsOneWidget);
  });
}
