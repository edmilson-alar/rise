/// Rise strings (pt default, en) and formatting.
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'src/generated/rise_strings.dart';

export 'src/format.dart';
export 'src/generated/rise_strings.dart';

/// What every Rise MaterialApp passes: Portuguese first, English second.
abstract final class RiseL10n {
  static const Locale defaultLocale = Locale('pt');
  static const List<Locale> supportedLocales = RiseStrings.supportedLocales;
  static const List<LocalizationsDelegate<dynamic>> delegates = [
    RiseStrings.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];
}

extension RiseStringsContext on BuildContext {
  RiseStrings get strings => RiseStrings.of(this);
}
