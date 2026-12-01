import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rise_design/rise_design.dart';

Widget frame(Widget child, [RiseAudience audience = RiseAudience.customer]) =>
    MaterialApp(theme: RiseTheme.light(audience), home: Scaffold(body: Padding(padding: const EdgeInsets.all(24), child: child)));

void main() {
  test('brand colours match contracts/tokens/brand.json', () {
    expect(RiseColors.brandPrimary, const Color(0xFFEFAC1D));
    expect(RiseColors.brandInk, const Color(0xFF212121));
  });

  test('theme uses the brand colour, Selawik and the audience sizes', () {
    final theme = RiseTheme.light(RiseAudience.courier);
    expect(theme.colorScheme.primary, RiseColors.brandPrimary);
    expect(theme.textTheme.bodyLarge?.fontFamily, contains('Selawik'));
    expect(theme.extension<RiseMetrics>()?.controlHeight, RiseControl.courier);
  });

  test('BR_1 phone field groups digits as 84 123 4567 and drops a pasted +258', () {
    const f = MozPhoneFormatter();
    TextEditingValue type(String t) => f.formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: t));
    expect(type('841234567').text, '84 123 4567');
    expect(type('+258 84 123 45 67').text, '84 123 4567');
    expect(type('8412').text, '84 12');
    expect(type('8412345678999').text, '84 123 4567');
  });

  testWidgets('code boxes fill from a pasted message and report completion', (tester) async {
    final controller = TextEditingController();
    String? done;
    await tester.pumpWidget(frame(RiseCodeInput(
      length: 4,
      controller: controller,
      semanticLabel: 'Código',
      onCompleted: (v) => done = v,
    )));
    await tester.enterText(find.byType(EditableText), 'O seu código Rise é 4821');
    await tester.pump();
    expect(controller.text, '4821');
    expect(find.text('4'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(done, '4821');
  });

  testWidgets('primary button shows progress and ignores taps while loading', (tester) async {
    var taps = 0;
    await tester.pumpWidget(frame(RiseButton(label: 'Receber código', loadingLabel: 'A enviar…', loading: true, onPressed: () => taps++)));
    expect(find.text('A enviar…'), findsOneWidget);
    await tester.tap(find.text('A enviar…'));
    expect(taps, 0);
  });

  testWidgets('courier buttons are at least 72 dp high', (tester) async {
    await tester.pumpWidget(frame(RiseButton(label: 'Receber código', onPressed: () {}), RiseAudience.courier));
    expect(tester.getSize(find.byType(RiseButton)).height, greaterThanOrEqualTo(72));
  });

  testWidgets('countdown counts whole seconds and calls back at zero', (tester) async {
    var finished = false;
    await tester.pumpWidget(frame(RiseCountdown(
      seconds: 3,
      onDone: () => finished = true,
      builder: (_, left) => Text(RiseCountdown.format(left)),
    )));
    expect(find.text('0:03'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('0:02'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(finished, isTrue);
  });

  testWidgets('RiseMark is labelled for screen readers', (tester) async {
    await tester.pumpWidget(frame(const RiseMark()));
    expect(find.bySemanticsLabel('Rise'), findsOneWidget);
  });
}
