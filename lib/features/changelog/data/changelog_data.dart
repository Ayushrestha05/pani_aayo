import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/changelog_entry.dart';

export '../domain/changelog_entry.dart';

/// Hand-written release catalog (newest first). Keep the first release
/// version in sync with the version in pubspec.yaml (guarded by a unit test).
abstract final class ChangelogCatalog {
  static const List<ChangelogRelease> releases = [
    ChangelogRelease(
      version: '1.0.0',
      adDate: '2026-12-15',
      bsDate: '2083-09-30',
      summaryEn: 'Pani Aayo! is here - know when water reaches your tap in Kathmandu Valley.',
      summaryNe: 'पानी आयो! यहाँ छ — काठमाडौं उपत्यकामा पानी कहिले तपाईँको धारामा आउँछ थाहा पाउनुहोस्।',
      items: [
        ChangelogItem(
          category: ChangelogCategory.feature,
          titleEn: 'KUKL schedules with BS & AD dates',
          titleNe: 'वि.सं. र ई.सं. मितिसहित KUKL तालिकाहरू',
          descriptionEn: 'See your area supply windows in both Bikram Sambat and Gregorian dates.',
          descriptionNe: 'तपाईँको क्षेत्रको पानी समय विक्रम संवत् र ईस्वी दुवै मितिमा हेर्नुहोस्।',
        ),
        ChangelogItem(
          category: ChangelogCategory.feature,
          titleEn: 'Interactive map & search',
          titleNe: 'अन्तरक्रियात्मक नक्सा र खोज',
          descriptionEn:
              'Find KUKL areas by name in English or नेपाली, or tap the map.',
          descriptionNe: 'अङ्ग्रेजी वा नेपालीमा खोज्नुहोस्, वा नक्सामा ट्याप गरेर आफ्नो क्षेत्र भेट्नुहोस्।',
        ),
        ChangelogItem(
          category: ChangelogCategory.feature,
          titleEn: 'Live crowd tap reports',
          titleNe: 'लाइभ क्राउड धारा रिपोर्टहरू',
          descriptionEn: 'Neighbours report whether water is flowing or their tap is dry, right now.',
          descriptionNe: 'छिमेकीहरूले अहिले पानी आएको छ कि धारा सुख्खा छ भनेर रिपोर्ट गर्छन्।',
        ),
        ChangelogItem(
          category: ChangelogCategory.feature,
          titleEn: 'Reliability insights',
          titleNe: 'विश्वसनीयता अन्तर्दृष्टि',
          descriptionEn: 'Branch reliability, supply history, and schedule changes at a glance.',
          descriptionNe: 'शाखा विश्वसनीयता, आपूर्ति इतिहास र तालिका परिवर्तनहरू एकै नजरमा।',
        ),
        ChangelogItem(
          category: ChangelogCategory.feature,
          titleEn: 'Citizen notices & helplines',
          titleNe: 'नागरिक सूचनाहरू र हेल्पलाइनहरू',
          descriptionEn: 'Disruption notices, tanker services, and KUKL contacts in one place.',
          descriptionNe:
              'अवरोध सूचनाहरू, ट्यांकर सेवा र KUKL सम्पर्कहरू एउटै ठाउँमा।',
        ),
        ChangelogItem(
          category: ChangelogCategory.feature,
          titleEn: 'Local & push reminders',
          titleNe: 'स्थानीय र पुश रिमाइन्डरहरू',
          descriptionEn:
              'Get a nudge before water reaches your tap, even offline.',
          descriptionNe:
              'पानी तपाईँको धारामा आउनुअघि अफलाइनमा पनि सम्झाइदिन्छ।',
        ),
      ],
    ),
  ];

  static String get latestVersion => releases.first.version;

  /// Releases since lastSeenVersion up to currentVersion, newest first.
  /// Empty when lastSeenVersion is null (upgrade-only policy) or not older.
  static List<ChangelogRelease> unseenReleases({
    required String? lastSeenVersion,
    required String currentVersion,
    List<ChangelogRelease> source = releases,
  }) {
    if (lastSeenVersion == null) return const [];
    if (compareSemVer(currentVersion, lastSeenVersion) <= 0) return const [];
    return source
        .where(
          (r) =>
              compareSemVer(r.version, lastSeenVersion) > 0 &&
              compareSemVer(r.version, currentVersion) <= 0,
        )
        .toList();
  }
}

final currentAppVersionProvider = Provider<String>(
  (ref) => ChangelogCatalog.latestVersion,
);

final changelogReleasesProvider = Provider<List<ChangelogRelease>>(
  (ref) => ChangelogCatalog.releases,
);
