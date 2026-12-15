import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/preferences_service.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/changelog_entry.dart';

class ChangelogReleaseCard extends ConsumerWidget {
  const ChangelogReleaseCard({super.key, required this.release});
  final ChangelogRelease release;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context);
    final settings = ref.watch(appSettingsProvider);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final versionLabel = PaniDateFormatters.maybeDevanagari(
      'v${release.version}',
      use: settings.useDevanagariDigits,
    );
    final dateLabel = PaniDateFormatters.paired(
      bsDate: release.bsDate,
      adDate: release.adDate,
      bsPrimary: settings.bsPrimary,
      devanagariDigits: settings.useDevanagariDigits,
    );

    ({IconData icon, String label, Color bg, Color fg}) styleFor(
      ChangelogCategory c,
    ) => switch (c) {
      ChangelogCategory.feature => (
        icon: Icons.auto_awesome_outlined,
        label: l.changelogCategoryFeature,
        bg: cs.primaryContainer,
        fg: cs.onPrimaryContainer,
      ),
      ChangelogCategory.improvement => (
        icon: Icons.trending_up_rounded,
        label: l.changelogCategoryImprovement,
        bg: cs.secondaryContainer,
        fg: cs.onSecondaryContainer,
      ),
      ChangelogCategory.fix => (
        icon: Icons.build_circle_outlined,
        label: l.changelogCategoryFix,
        bg: cs.tertiaryContainer,
        fg: cs.onTertiaryContainer,
      ),
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Chip(
                  label: Text(versionLabel),
                  visualDensity: VisualDensity.compact,
                ),
                Text(dateLabel, style: theme.textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 12),
            Text(release.summaryFor(locale), style: theme.textTheme.titleSmall),
            const SizedBox(height: 12),
            for (final item in release.items) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Builder(
                    builder: (context) {
                      final s = styleFor(item.category);
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: s.bg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(s.icon, size: 14, color: s.fg),
                            const SizedBox(width: 4),
                            Text(
                              s.label,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: s.fg,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.titleFor(locale),
                          style: theme.textTheme.titleSmall,
                        ),
                        if (item.descriptionFor(locale).isNotEmpty)
                          Text(
                            item.descriptionFor(locale),
                            style: theme.textTheme.bodyMedium,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}
