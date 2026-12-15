import 'package:flutter_test/flutter_test.dart';
import 'package:pani_aayo/core/network/api_models.dart';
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

  group('parseWindowDateTime', () {
    test('parses full ISO start_at from backend', () {
      final parsed = PaniDateFormatters.parseWindowDateTime(
        '2025-12-09',
        '2025-12-09T05:00:00+05:45',
      );
      expect(parsed, isNotNull);
      expect(
        parsed!.toUtc(),
        DateTime.utc(2025, 12, 8, 23, 15),
      ); // 05:00 +05:45
    });

    test('combines adDate with HH:mm and h:mm AM/PM', () {
      expect(
        PaniDateFormatters.parseWindowDateTime('2025-12-09', '05:00'),
        DateTime(2025, 12, 9, 5),
      );
      expect(
        PaniDateFormatters.parseWindowDateTime('2025-12-09', '5:00 PM'),
        DateTime(2025, 12, 9, 17),
      );
      expect(
        PaniDateFormatters.parseWindowDateTime('2025-12-09', '12:00 AM'),
        DateTime(2025, 12, 9, 0),
      );
    });

    test('returns null for empty time', () {
      expect(PaniDateFormatters.parseWindowDateTime('2025-12-09', ''), isNull);
    });
  });

  group('formatCountdown', () {
    SupplyWindow window(String start, String end) => SupplyWindow(
      bsDate: '2082-09-24',
      adDate: '2025-12-09',
      weekday: 'Tuesday',
      startAt: start,
      endAt: end,
    );

    test('upcoming before start', () {
      final s = PaniDateFormatters.formatCountdown(
        DateTime(2025, 12, 9, 3, 45),
        window('05:00', '08:00'),
      );
      expect(s.kind, CountdownKind.upcoming);
      expect(s.untilStart, const Duration(hours: 1, minutes: 15));
      expect(PaniDateFormatters.formatDuration(s.untilStart!), '1h 15m');
    });

    test('flowingNow inside window', () {
      final s = PaniDateFormatters.formatCountdown(
        DateTime(2025, 12, 9, 6),
        window('05:00', '08:00'),
      );
      expect(s.kind, CountdownKind.flowingNow);
      expect(s.untilEnd, const Duration(hours: 2));
    });

    test('passed after end', () {
      final s = PaniDateFormatters.formatCountdown(
        DateTime(2025, 12, 9, 9),
        window('05:00', '08:00'),
      );
      expect(s.kind, CountdownKind.passed);
    });

    test('formatDuration buckets + Devanagari', () {
      expect(
        PaniDateFormatters.formatDuration(const Duration(minutes: 45)),
        '45m',
      );
      expect(
        PaniDateFormatters.formatDuration(const Duration(days: 3, hours: 2)),
        '3d 2h',
      );
      expect(
        PaniDateFormatters.formatDuration(
          const Duration(minutes: 45),
          devanagariDigits: true,
        ),
        '४५m',
      );
    });
  });
}
