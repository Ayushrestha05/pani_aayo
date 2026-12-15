import 'package:flutter/widgets.dart';

enum ChangelogCategory { feature, improvement, fix }

class ChangelogItem {
  const ChangelogItem({
    required this.category,
    required this.titleEn,
    required this.titleNe,
    required this.descriptionEn,
    required this.descriptionNe,
  });
  final ChangelogCategory category;
  final String titleEn;
  final String titleNe;
  final String descriptionEn;
  final String descriptionNe;

  String titleFor(Locale locale) =>
      locale.languageCode == 'ne' ? titleNe : titleEn;
  String descriptionFor(Locale locale) =>
      locale.languageCode == 'ne' ? descriptionNe : descriptionEn;
}

class ChangelogRelease {
  const ChangelogRelease({
    required this.version,
    required this.adDate,
    required this.bsDate,
    required this.summaryEn,
    required this.summaryNe,
    required this.items,
  });
  final String version;
  final String adDate;
  final String bsDate;
  final String summaryEn;
  final String summaryNe;
  final List<ChangelogItem> items;

  String summaryFor(Locale locale) =>
      locale.languageCode == 'ne' ? summaryNe : summaryEn;
}

/// Compares dotted numeric versions (major.minor.patch). Any build suffix
/// is ignored; missing/invalid segments count as 0.
int compareSemVer(String a, String b) {
  List<int> parse(String v) {
    final base = v.trim().split('+').first.split('-').first;
    final parts = base.split('.').map((s) {
      final m = RegExp(r'^\d+').firstMatch(s.trim());
      return m == null ? 0 : int.parse(m.group(0)!);
    }).toList();
    while (parts.length < 3) {
      parts.add(0);
    }
    return parts.take(3).toList();
  }

  final pa = parse(a);
  final pb = parse(b);
  for (var i = 0; i < 3; i++) {
    if (pa[i] != pb[i]) return pa[i] < pb[i] ? -1 : 1;
  }
  return 0;
}
