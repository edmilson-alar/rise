/// Formats shared by every Rise app (visual-language §7). Pure functions, no context.
abstract final class RiseFormat {
  static const String _nbsp = ' ';

  /// `+258841234567` or `841234567` → `+258 84 123 4567` with non-breaking spaces, so a
  /// number never wraps across lines. Anything else is returned as is.
  static String phone(String value) {
    var digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 12 && digits.startsWith('258')) digits = digits.substring(3);
    if (digits.length != 9) return value;
    return ['+258', digits.substring(0, 2), digits.substring(2, 5), digits.substring(5)].join(_nbsp);
  }

  /// Money in centavos → `1 250,00 MZN` (non-breaking spaces, so it never wraps).
  static String money(int cents) {
    final negative = cents < 0;
    final abs = cents.abs();
    final whole = (abs ~/ 100).toString();
    final fraction = (abs % 100).toString().padLeft(2, '0');
    final grouped = StringBuffer();
    for (var i = 0; i < whole.length; i++) {
      if (i > 0 && (whole.length - i) % 3 == 0) grouped.write(_nbsp);
      grouped.write(whole[i]);
    }
    return '${negative ? '-' : ''}$grouped,$fraction${_nbsp}MZN';
  }

  /// Africa/Maputo is UTC+2 all year (no daylight saving).
  static DateTime toMaputo(DateTime instant) => instant.toUtc().add(const Duration(hours: 2));

  static const _monthsPt = ['jan', 'fev', 'mar', 'abr', 'mai', 'jun', 'jul', 'ago', 'set', 'out', 'nov', 'dez'];
  static const _monthsEn = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  /// `1 dez 2026` (pt) or `1 Dec 2026` (en), in Maputo time.
  static String date(DateTime instant, {String language = 'pt'}) {
    final t = toMaputo(instant);
    final months = language == 'en' ? _monthsEn : _monthsPt;
    return '${t.day} ${months[t.month - 1]} ${t.year}';
  }

  /// `1 dez 2026, 14:05` in Maputo time.
  static String dateTime(DateTime instant, {String language = 'pt'}) {
    final t = toMaputo(instant);
    final hh = t.hour.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');
    return '${date(instant, language: language)}, $hh:$mm';
  }

  /// `4:59`.
  static String duration(int seconds) {
    final s = seconds < 0 ? 0 : seconds;
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }
}
