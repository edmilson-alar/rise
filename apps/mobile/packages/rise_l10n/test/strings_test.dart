import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rise_l10n/rise_l10n.dart';

void main() {
  testWidgets('Portuguese is the default and English is available', (tester) async {
    late RiseStrings pt;
    await tester.pumpWidget(MaterialApp(
      locale: RiseL10n.defaultLocale,
      supportedLocales: RiseL10n.supportedLocales,
      localizationsDelegates: RiseL10n.delegates,
      home: Builder(builder: (context) {
        pt = context.strings;
        return const SizedBox();
      }),
    ));
    expect(pt.requestCode, 'Receber código');
    expect(pt.codeWrong(2), 'Código errado. Tem mais 2 tentativas.');
    expect(pt.codeWrong(1), 'Código errado. Tem mais 1 tentativa.');
    final en = lookupRiseStrings(const Locale('en'));
    expect(en.requestCode, 'Get code');
  });
}
