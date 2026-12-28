import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/pani_brand_mark.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/changelog_data.dart';
import 'widgets/changelog_release_card.dart';

class ChangelogScreen extends ConsumerWidget {
  const ChangelogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final releases = ref.watch(changelogReleasesProvider);
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const PaniBrandMark(size: 28, borderRadius: 7),
            const SizedBox(width: 10),
            Text(l.changelogTitle),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: releases.isEmpty
              ? Center(child: Text(l.changelogEmpty))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    for (final r in releases) ChangelogReleaseCard(release: r),
                  ],
                ),
        ),
      ),
    );
  }
}
