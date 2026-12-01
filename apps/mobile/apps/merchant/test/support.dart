import 'dart:io';
import 'package:merchant/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rise_api/api.dart';
import 'package:rise_auth/rise_auth.dart';
import 'package:rise_auth/testing.dart';

const phone = Size(390, 844);
const screenKey = ValueKey('screen');

const tablet = Size(1280, 800);

FakeAuthGateway merchantGateway() => FakeAuthGateway(
  app: merchantApp,
  signsInAs: fakeMe(firstName: 'João', roles: [Role.storeManager]),
);

/// Starts Rise against a fake core, at phone size, and lets it settle on its first screen.
Future<FakeAuthGateway> startApp(
  WidgetTester tester, {
  FakeAuthGateway? gateway,
  Size size = phone,
}) async {
  // Phones at 2x for crisp review images; the 1280×800 tablet at 1x.
  final ratio = size.width > 1000 ? 1.0 : 2.0;
  tester.view.physicalSize = size * ratio;
  tester.view.devicePixelRatio = ratio;
  addTearDown(tester.view.reset);
  final g = gateway ?? merchantGateway();
  await tester.pumpWidget(
    RepaintBoundary(
      key: screenKey,
      child: ProviderScope(
        overrides: [
          authGatewayProvider.overrideWithValue(g),
          authPolicyProvider.overrideWithValue(AuthPolicy.merchant),
        ],
        child: const MerchantApp(),
      ),
    ),
  );
  await settle(tester);
  return g;
}

/// Pumps frames for a short while without waiting for countdowns to finish.
Future<void> settle(
  WidgetTester tester, [
  Duration total = const Duration(milliseconds: 600),
]) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(total ~/ 6);
  }
}

Future<void> typePhone(WidgetTester tester, String digits) async {
  final field = find.descendant(
    of: find.byKey(const ValueKey('phone-field')),
    matching: find.byType(EditableText),
  );
  await tester.enterText(field, digits);
  await tester.pump();
}

Future<void> typeEmail(WidgetTester tester, String email) async {
  final field = find.descendant(
    of: find.byKey(const ValueKey('email-field')),
    matching: find.byType(EditableText),
  );
  await tester.enterText(field, email);
  await tester.pump();
}

Future<void> typeCode(WidgetTester tester, String code) async {
  await tester.enterText(find.byKey(const ValueKey('rise-code-field')), code);
  await settle(tester);
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await settle(tester);
}

/// Compares the screen with its golden image. Goldens are drawn on Windows, where they are
/// reviewed; Linux CI renders text slightly differently, so there the comparison only runs
/// when RISE_GOLDENS=1. The rest of each test (behaviour and states) always runs.
Future<void> golden(WidgetTester tester, String name) async {
  if (!Platform.isWindows && Platform.environment['RISE_GOLDENS'] != '1') {
    return;
  }
  await expectLater(
    find.byKey(screenKey),
    matchesGoldenFile('goldens/$name.png'),
  );
}
