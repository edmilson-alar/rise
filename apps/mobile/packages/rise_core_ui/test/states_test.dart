import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rise_core_ui/rise_core_ui.dart';
import 'package:rise_design/rise_design.dart';
import 'package:rise_l10n/rise_l10n.dart';

Widget app(Widget child) => MaterialApp(
      theme: RiseTheme.light(),
      locale: RiseL10n.defaultLocale,
      supportedLocales: RiseL10n.supportedLocales,
      localizationsDelegates: RiseL10n.delegates,
      home: child,
    );

void main() {
  testWidgets('error state says what went wrong and offers Tentar de novo', (tester) async {
    var retried = 0;
    await tester.pumpWidget(app(RiseErrorState(onRetry: () => retried++)));
    expect(find.text('Não foi possível carregar'), findsOneWidget);
    await tester.tap(find.text('Tentar de novo'));
    expect(retried, 1);
  });

  testWidgets('empty state explains and offers the next action', (tester) async {
    await tester.pumpWidget(
      app(const RiseEmptyState(title: 'Ainda não há pedidos', message: 'Os pedidos aparecem aqui.', actionLabel: 'Ver lojas')),
    );
    expect(find.text('Ver lojas'), findsOneWidget);
  });

  testWidgets('offline banner and no permission use plain Portuguese', (tester) async {
    await tester.pumpWidget(app(const Scaffold(body: RiseOfflineBanner())));
    expect(find.text('Sem internet. Mostramos os últimos dados guardados.'), findsOneWidget);
    await tester.pumpWidget(app(const RiseNoPermission()));
    expect(find.text('Sem acesso a este ecrã'), findsOneWidget);
  });

  testWidgets('forced update names the minimum version', (tester) async {
    var updates = 0;
    await tester.pumpWidget(app(RiseForcedUpdate(minimumVersion: '0.3.0', onUpdate: () => updates++)));
    expect(find.textContaining('0.3.0'), findsOneWidget);
    await tester.tap(find.text('Atualizar a app'));
    expect(updates, 1);
  });

  testWidgets('skeleton list is announced as loading', (tester) async {
    await tester.pumpWidget(app(const Scaffold(body: RiseSkeletonList(rows: 2))));
    expect(find.bySemanticsLabel('A carregar…'), findsOneWidget);
  });
}
