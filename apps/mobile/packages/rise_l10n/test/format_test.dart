import 'package:flutter_test/flutter_test.dart';
import 'package:rise_l10n/rise_l10n.dart';

void main() {
  test('BR_1 phones show as +258 84 123 4567', () {
    expect(RiseFormat.phone('+258841234567'), '+258 84 123 4567');
    expect(RiseFormat.phone('841234567'), '+258 84 123 4567');
    expect(RiseFormat.phone('ana@rise.co.mz'), 'ana@rise.co.mz');
  });

  test('money is 1 250,00 MZN from centavos', () {
    expect(RiseFormat.money(125000), '1 250,00 MZN');
    expect(RiseFormat.money(5), '0,05 MZN');
    expect(RiseFormat.money(123456789), '1 234 567,89 MZN');
  });

  test('dates are shown in Maputo time', () {
    final utc = DateTime.utc(2026, 12, 1, 12, 5);
    expect(RiseFormat.dateTime(utc), '1 dez 2026, 14:05');
    expect(RiseFormat.date(DateTime.utc(2026, 12, 31, 23, 0), language: 'en'), '1 Jan 2027');
  });

  test('durations count down as m:ss', () {
    expect(RiseFormat.duration(299), '4:59');
    expect(RiseFormat.duration(7), '0:07');
  });
}
