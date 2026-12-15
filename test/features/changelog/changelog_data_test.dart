import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pani_aayo/features/changelog/data/changelog_data.dart';

ChangelogRelease _release(String v) => ChangelogRelease(
  version: v,
  adDate: '2026-01-01',
  bsDate: '2082-09-17',
  summaryEn: 's $v',
  summaryNe: 's $v',
  items: const [],
);

void main() {
  group('compareSemVer', () {
    test('orders numeric segments', () {
      expect(compareSemVer('1.0.0', '1.0.1'), lessThan(0));
      expect(compareSemVer('1.0.1', '1.0.0'), greaterThan(0));
      expect(compareSemVer('1.2.0', '1.10.0'), lessThan(0));
      expect(compareSemVer('2.0.0', '1.9.9'), greaterThan(0));
    });

    test('ignores build suffix and treats missing segments as 0', () {
      expect(compareSemVer('1.0.0+2', '1.0.0'), 0);
      expect(compareSemVer('1.0.0+2', '1.0.0+99'), 0);
      expect(compareSemVer('1.0', '1.0.0'), 0);
      expect(compareSemVer('1.0.0', '1.0.0'), 0);
      expect(compareSemVer('', '1.0.0'), lessThan(0));
      expect(compareSemVer('invalid', '0.0.0'), 0);
    });
  });

  group('unseenReleases', () {
    final source = [_release('1.2.0'), _release('1.1.0'), _release('1.0.0')];

    test('empty when lastSeen is null (upgrade-only policy)', () {
      expect(
        ChangelogCatalog.unseenReleases(
          lastSeenVersion: null,
          currentVersion: '1.2.0',
          source: source,
        ),
        isEmpty,
      );
    });

    test('empty when equal or newer', () {
      expect(
        ChangelogCatalog.unseenReleases(
          lastSeenVersion: '1.2.0',
          currentVersion: '1.2.0',
          source: source,
        ),
        isEmpty,
      );
      expect(
        ChangelogCatalog.unseenReleases(
          lastSeenVersion: '1.3.0',
          currentVersion: '1.2.0',
          source: source,
        ),
        isEmpty,
      );
    });

    test('single release on minor update', () {
      final r = ChangelogCatalog.unseenReleases(
        lastSeenVersion: '1.1.0',
        currentVersion: '1.2.0',
        source: source,
      );
      expect(r.map((e) => e.version), ['1.2.0']);
    });

    test('multiple releases newest-first when skipping versions', () {
      final r = ChangelogCatalog.unseenReleases(
        lastSeenVersion: '1.0.0',
        currentVersion: '1.2.0',
        source: source,
      );
      expect(r.map((e) => e.version), ['1.2.0', '1.1.0']);
    });

    test('real catalog: 0.9.0 -> 1.0.0 shows the initial release', () {
      final r = ChangelogCatalog.unseenReleases(
        lastSeenVersion: '0.9.0',
        currentVersion: ChangelogCatalog.latestVersion,
      );
      expect(r.map((e) => e.version), ['1.0.0']);
    });
  });

  test('drift guard: catalog latest matches pubspec version', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final m = RegExp(
      r'^version:\s*([0-9]+\.[0-9]+\.[0-9]+)',
      multiLine: true,
    ).firstMatch(pubspec);
    expect(m, isNotNull);
    expect(ChangelogCatalog.latestVersion, m!.group(1));
  });
}
