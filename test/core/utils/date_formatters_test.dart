import 'package:flutter_test/flutter_test.dart';
import 'package:pani_aayo/core/utils/date_formatters.dart';

void main() {
  test('Devanagari numeral conversion', () {
    expect(PaniDateFormatters.toDevanagariDigits('2082-12-09'), '२०८२-१२-०९');
    expect(PaniDateFormatters.maybeDevanagari('abc', use: false), 'abc');
  });

  test('BS primary pairing', () {
    final s = PaniDateFormatters.paired(
      bsDate: '24 Mangsir 2082',
      adDate: '2025-12-09',
    );
    expect(s, startsWith('24 Mangsir 2082'));
    expect(s, contains('9 Dec 2025'));
  });

  test('AD primary pairing + Devanagari digits', () {
    final s = PaniDateFormatters.paired(
      bsDate: '24 Mangsir 2082',
      adDate: '2025-12-09',
      bsPrimary: false,
      devanagariDigits: true,
    );
    expect(s, startsWith('९ Dec २०२५'));
    expect(s, contains('२४ Mangsir २०८२'));
  });

  test('unparseable AD returns raw', () {
    expect(PaniDateFormatters.formatAd('not-a-date'), 'not-a-date');
  });
}
