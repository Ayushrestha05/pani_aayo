import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../domain/changelog_entry.dart';
import 'widgets/changelog_release_card.dart';

Future<void> showWhatsNewModal(
  BuildContext context, {
  required List<ChangelogRelease> releases,
}) async {
  if (releases.isEmpty) return;
  final width = MediaQuery.sizeOf(context).width;
  if (width >= 600) {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 560,
            maxHeight: MediaQuery.sizeOf(dialogContext).height * 0.8,
          ),
          child: _WhatsNewContent(releases: releases),
        ),
      ),
    );
  } else {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.85,
        ),
        child: _WhatsNewContent(releases: releases),
      ),
    );
  }
}

class _WhatsNewContent extends StatelessWidget {
  const _WhatsNewContent({required this.releases});
  final List<ChangelogRelease> releases;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.new_releases_outlined,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(l.whatsNewTitle, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(l.whatsNewSubtitle, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final r in releases) ChangelogReleaseCard(release: r),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l.whatsNewGotIt),
            ),
          ),
        ],
      ),
    );
  }
}
