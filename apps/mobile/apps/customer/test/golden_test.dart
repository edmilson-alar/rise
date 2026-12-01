import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rise_auth/rise_auth.dart';
import 'package:rise_auth/testing.dart';

import 'support.dart';

/// Phone 390×844 images of every C-02/C-03 state, for design review (test/goldens).
void main() {
  Future<void> toCode(WidgetTester tester, [FakeAuthGateway? g]) async {
    await startApp(tester, gateway: g);
    await typePhone(tester, '841234567');
    await tapText(tester, 'Receber código');
  }

  testWidgets('C-02 phone, empty', (tester) async {
    await startApp(tester);
    await golden(tester, 'c02_phone_empty');
  });

  testWidgets('C-02 phone, typed', (tester) async {
    await startApp(tester);
    await typePhone(tester, '841234567');
    await golden(tester, 'c02_phone_typed');
  });

  testWidgets('C-02 invalid number', (tester) async {
    final g = customerGateway()
      ..onRequest = (_, _) async => throw fakeProblem(
            ProblemCode.invalidPhone,
            detail: 'Este número não é válido. Use um celular de Moçambique: 9 dígitos a começar por 84, 85, 86 ou 87.',
          );
    await startApp(tester, gateway: g);
    await typePhone(tester, '821234567');
    await tapText(tester, 'Receber código');
    await golden(tester, 'c02_invalid_number');
  });

  testWidgets('C-02 email', (tester) async {
    await startApp(tester);
    await tapText(tester, 'Usar email');
    await typeEmail(tester, 'tania.cossa@gmail.com');
    await golden(tester, 'c02_email');
  });

  testWidgets('C-02 offline', (tester) async {
    final g = customerGateway()..onRequest = (_, _) async => throw const RiseProblem.network();
    await startApp(tester, gateway: g);
    await typePhone(tester, '841234567');
    await tapText(tester, 'Receber código');
    await golden(tester, 'c02_offline');
  });

  testWidgets('C-02 too many requests', (tester) async {
    final g = customerGateway()
      ..onRequest = (_, _) async => throw fakeProblem(ProblemCode.tooManyRequests, status: 429, retryAfterSeconds: 540);
    await startApp(tester, gateway: g);
    await typePhone(tester, '841234567');
    await tapText(tester, 'Receber código');
    await golden(tester, 'c02_too_many_requests');
  });

  testWidgets('C-03 code sent', (tester) async {
    await toCode(tester);
    await golden(tester, 'c03_code_sent');
  });

  testWidgets('C-03 typing', (tester) async {
    await toCode(tester);
    await tester.enterText(find.byKey(const ValueKey('rise-code-field')), '48');
    await settle(tester);
    await golden(tester, 'c03_typing');
  });

  testWidgets('C-03 wrong code', (tester) async {
    await toCode(tester);
    await typeCode(tester, '1111');
    await golden(tester, 'c03_wrong_code');
  });

  testWidgets('C-03 locked', (tester) async {
    await toCode(tester);
    for (final c in ['1111', '2222', '3333']) {
      await typeCode(tester, c);
    }
    await golden(tester, 'c03_locked');
  });

  testWidgets('C-03 expired', (tester) async {
    final g = customerGateway()..onVerify = (_, _) async => throw fakeProblem(ProblemCode.codeExpired);
    await toCode(tester, g);
    await typeCode(tester, '4821');
    await golden(tester, 'c03_expired');
  });

  testWidgets('C-03 resend available', (tester) async {
    await toCode(tester);
    await tester.pump(const Duration(seconds: 30));
    await settle(tester);
    await golden(tester, 'c03_resend_ready');
  });

  testWidgets('C-03 confirming', (tester) async {
    final g = customerGateway()..onVerify = (_, _) => Future.delayed(const Duration(hours: 1), () => throw const RiseProblem.network());
    await toCode(tester, g);
    await typeCode(tester, '4821');
    await golden(tester, 'c03_confirming');
    await tester.pump(const Duration(hours: 1));
  });

  testWidgets('New account: first name', (tester) async {
    final g = FakeAuthGateway(signsInAs: fakeMe(profileComplete: false), isNewUser: true);
    await toCode(tester, g);
    await typeCode(tester, '4821');
    await golden(tester, 'c_first_name');
  });

  testWidgets('Signed in placeholder', (tester) async {
    await startApp(tester, gateway: customerGateway()..restored = fakeMe(firstName: 'Tânia'));
    await golden(tester, 'c_home_signed_in');
  });

  testWidgets('Forced update', (tester) async {
    await startApp(tester, gateway: customerGateway()..minimumVersion = '0.3.0');
    await golden(tester, 'c_forced_update');
  });

  testWidgets('Session ended banner', (tester) async {
    final g = customerGateway()..restored = fakeMe();
    await startApp(tester, gateway: g);
    g.eventsController.add(SessionEnded(fakeProblem(ProblemCode.refreshReused, status: 401)));
    await settle(tester);
    await golden(tester, 'c02_session_ended');
  });
}
