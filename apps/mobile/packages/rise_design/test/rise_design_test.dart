import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rise_design/rise_design.dart';

void main() {
  test('brand colours match contracts/tokens/brand.json', () {
    expect(RiseColors.brandPrimary, const Color(0xFFEFAC1D));
    expect(RiseColors.brandInk, const Color(0xFF212121));
  });

  test('theme uses the brand colour and Selawik', () {
    final theme = RiseTheme.light();
    expect(theme.colorScheme.primary, RiseColors.brandPrimary);
    expect(theme.textTheme.bodyLarge?.fontFamily, contains('Selawik'));
  });

  testWidgets('RiseMark renders its label', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Center(child: RiseMark())));
    expect(find.text('Rise'), findsOneWidget);
  });
}
