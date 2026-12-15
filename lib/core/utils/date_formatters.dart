import 'package:intl/intl.dart';

import '../network/api_models.dart';

enum CountdownKind { flowingNow, upcoming, passed, unknown }

/// Structured countdown state for a [SupplyWindow] relative to `now`.
class CountdownStatus {
  const CountdownStatus(this.kind, {this.untilStart, this.untilEnd});
  final CountdownKind kind;

  /// Time until the window starts (upcoming only).
  final Duration? untilStart;

  /// Time until the window ends (flowingNow only).
  final Duration? untilEnd;
}

/// BS+AD paired date formatting and optional Devanagari numeral conversion.
abstract final class PaniDateFormatters {
  static const _devanagari = ['०', '१', '२', '३', '४', '५', '६', '७', '८', '९'];

  static String toDevanagariDigits(String input) {
    return input.replaceAllMapped(
      RegExp(r'[0-9]'),
      (m) => _devanagari[int.parse(m.group(0)!)],
    );
  }

  static String maybeDevanagari(String input, {required bool use}) =>
      use ? toDevanagariDigits(input) : input;

  /// Formats an AD ISO date (yyyy-MM-dd) as "9 Dec 2025"; returns raw on failure.
  static String formatAd(String adDate, {bool devanagariDigits = false}) {
    final parsed = DateTime.tryParse(adDate);
    if (parsed == null) return maybeDevanagari(adDate, use: devanagariDigits);
    final formatted = DateFormat('d MMM yyyy').format(parsed);
    return maybeDevanagari(formatted, use: devanagariDigits);
  }

  /// Paired display, primary calendar first. E.g. bsPrimary:
  /// "24 Mangsir 2082 · 9 Dec 2025".
  /// Backend bs_date is ISO (`2082-09-24`); it is shown as-is (digits
  /// optionally converted) to stay faithful to the wire contract.
  static String paired({
    required String bsDate,
    required String adDate,
    bool bsPrimary = true,
    bool devanagariDigits = false,
  }) {
    final bs = maybeDevanagari(bsDate.trim(), use: devanagariDigits);
    final ad = formatAd(adDate.trim(), devanagariDigits: devanagariDigits);
    if (bs.isEmpty) return ad;
    if (ad.isEmpty || ad == adDate.trim() && bsDate.trim().isEmpty) return bs;
    return bsPrimary ? '$bs · $ad' : '$ad · $bs';
  }

  /// Parses a supply window start. Backend `start_at` is a full ISO
  /// timestamp (`2025-12-09T05:00:00+05:45`); plain `HH:mm` / `h:mm AM`
  /// values are combined with [adDate] (yyyy-MM-dd).
  static DateTime? parseWindowDateTime(String adDate, String timeStr) {
    final time = timeStr.trim();
    if (time.isEmpty) return null;
    final direct = DateTime.tryParse(time);
    if (direct != null && (time.contains('T') || time.contains(' '))) {
      return direct.toLocal();
    }
    final m = RegExp(r'^(\d{1,2}):(\d{2})(?::(\d{2}))?\s*([AaPp][Mm])?$')
        .firstMatch(time);
    if (m == null) {
      final d = DateTime.tryParse(adDate);
      return d == null ? null : DateTime(d.year, d.month, d.day);
    }
    var hour = int.parse(m.group(1)!);
    final minute = int.parse(m.group(2)!);
    final second = int.tryParse(m.group(3) ?? '') ?? 0;
    final meridiem = m.group(4)?.toUpperCase();
    if (meridiem == 'PM' && hour < 12) hour += 12;
    if (meridiem == 'AM' && hour == 12) hour = 0;
    final d = DateTime.tryParse(adDate);
    if (d == null) return null;
    return DateTime(d.year, d.month, d.day, hour, minute, second);
  }

  static DateTime? windowStart(SupplyWindow w) =>
      parseWindowDateTime(w.adDate, w.startAt);

  static DateTime? windowEnd(SupplyWindow w) {
    if (w.endAt == null || w.endAt!.trim().isEmpty) return null;
    return parseWindowDateTime(w.adDate, w.endAt!);
  }

  static CountdownStatus formatCountdown(DateTime now, SupplyWindow window) {
    final start = windowStart(window);
    if (start == null) return const CountdownStatus(CountdownKind.unknown);
    final end = windowEnd(window);
    if (now.isBefore(start)) {
      return CountdownStatus(
        CountdownKind.upcoming,
        untilStart: start.difference(now),
      );
    }
    if (end != null && now.isAfter(end)) {
      return const CountdownStatus(CountdownKind.passed);
    }
    if (end != null) {
      return CountdownStatus(
        CountdownKind.flowingNow,
        untilEnd: end.difference(now),
      );
    }
    return const CountdownStatus(CountdownKind.flowingNow);
  }

  /// Compact language-neutral duration: `45m`, `2h 15m`, `3d 2h`.
  /// Days are shown when >= 48h so "Tomorrow"-style labels stay short in UI.
  static String formatDuration(Duration d, {bool devanagariDigits = false}) {
    final totalMinutes = d.inMinutes;
    String s;
    if (totalMinutes < 60) {
      s = '${totalMinutes}m';
    } else if (totalMinutes < 48 * 60) {
      s = '${d.inHours}h ${totalMinutes % 60}m';
    } else {
      s = '${d.inDays}d ${d.inHours % 24}h';
    }
    return maybeDevanagari(s, use: devanagariDigits);
  }

  /// Earliest window (current or future) across [rows]; used by Home hero
  /// and the home-screen widget so both agree.
  static ({ScheduleRow row, SupplyWindow window})? soonestWindow(
    List<ScheduleRow> rows, {
    DateTime? now,
  }) {
    final at = now ?? DateTime.now();
    ({ScheduleRow row, SupplyWindow window})? best;
    DateTime? bestStart;
    for (final row in rows) {
      for (final w in row.upcomingWindows) {
        final start = windowStart(w);
        if (start == null) continue;
        final end = windowEnd(w);
        if (end != null && end.isBefore(at)) continue;
        if (best == null || start.isBefore(bestStart!)) {
          best = (row: row, window: w);
          bestStart = start;
        }
      }
    }
    return best;
  }
}
