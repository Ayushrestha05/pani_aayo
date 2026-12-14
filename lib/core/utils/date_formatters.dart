import 'package:intl/intl.dart';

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
}
