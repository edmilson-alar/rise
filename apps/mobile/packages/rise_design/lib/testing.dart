/// Helpers for widget and golden tests in the Rise apps and packages.
library;

import 'dart:convert';

import 'package:flutter/services.dart';

/// Loads every font in the test bundle's FontManifest (Selawik and Material icons), so
/// golden images show the real typeface instead of the test font.
Future<void> loadRiseFonts() async {
  final manifest = json.decode(await rootBundle.loadString('FontManifest.json')) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    final loader = FontLoader(family);
    for (final font in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
    // Material icons are registered as "MaterialIcons"; Selawik under its package prefix.
    if (family.startsWith('packages/')) {
      final plain = FontLoader(family.split('/').last);
      for (final font in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
        plain.addFont(rootBundle.load(font['asset'] as String));
      }
      await plain.load();
    }
  }
}
