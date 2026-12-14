import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/network/api_models.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/notices_repository.dart';

class NoticesScreen extends ConsumerStatefulWidget {
  const NoticesScreen({super.key});
  @override
  ConsumerState<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends ConsumerState<NoticesScreen> {
  int _segment = 0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l.noticesTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SegmentedButton<int>(
              segments: [
                ButtonSegment(value: 0, label: Text(l.citizenNotices)),
                ButtonSegment(value: 1, label: Text(l.helplinesAndTankers)),
              ],
              selected: {_segment},
              onSelectionChanged: (s) => setState(() => _segment = s.first),
            ),
          ),
          Expanded(
            child: _segment == 0
                ? const _NoticesList()
                : const _HelplinesList(),
          ),
        ],
      ),
    );
  }
}

class _NoticesList extends ConsumerWidget {
  const _NoticesList();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final async = ref.watch(noticesProvider);
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.errorGeneric),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => ref.invalidate(noticesProvider),
              child: Text(l.retry),
            ),
          ],
        ),
      ),
      data: (notices) => notices.isEmpty
          ? Center(child: Text(l.noNotices))
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: notices.length,
              itemBuilder: (_, i) {
                final n = notices[i];
                final isNe =
                    Localizations.localeOf(context).languageCode == 'ne';
                return Card(
                  child: ListTile(
                    title: Text(n.title),
                    subtitle: Text(
                      [
                        if (n.dateBs.isNotEmpty) n.dateBs,
                        if ((isNe ? n.summaryNe : n.summaryEn) != null)
                          (isNe ? n.summaryNe : n.summaryEn)!,
                      ].join('\n'),
                    ),
                    onTap: () => context.push('/notices/${n.id}'),
                  ),
                );
              },
            ),
    );
  }
}

class _HelplinesList extends ConsumerWidget {
  const _HelplinesList();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final async = ref.watch(helplinesProvider);
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(l.errorGeneric)),
      data: (dir) => ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          if (dir.contacts.isEmpty) Text(l.noHelplines),
          ...dir.contacts.map(
            (c) => Card(
              child: ListTile(
                title: Text(
                  c.contactName.isNotEmpty ? c.contactName : c.contactPhone,
                ),
                subtitle: Text(
                  [
                    c.branch,
                    c.contactPhone,
                  ].where((e) => e.isNotEmpty).join(' · '),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.call),
                  tooltip: l.call,
                  onPressed: () =>
                      launchUrl(Uri.parse('tel:${c.contactPhone}')),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(l.tankerNotices, style: Theme.of(context).textTheme.titleMedium),
          ...dir.tankerNotices.map(
            (n) => ListTile(title: Text(n.title), subtitle: Text(n.dateBs)),
          ),
          const SizedBox(height: 16),
          Text(
            l.disruptionNotices,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          ...dir.supplyDisruptionNotices.map(
            (n) => ListTile(title: Text(n.title), subtitle: Text(n.dateBs)),
          ),
        ],
      ),
    );
  }
}

class NoticeDetailScreen extends ConsumerWidget {
  const NoticeDetailScreen({super.key, required this.notice});
  final KuklNotice notice;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final isNe = Localizations.localeOf(context).languageCode == 'ne';
    final summary = isNe ? notice.summaryNe : notice.summaryEn;
    return Scaffold(
      appBar: AppBar(title: Text(l.noticeDetail)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(notice.title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (notice.dateBs.isNotEmpty) Text(notice.dateBs),
          if (notice.affectedBranches.isNotEmpty)
            Text(notice.affectedBranches.join(', ')),
          const SizedBox(height: 16),
          if (summary != null) Text(summary),
        ],
      ),
    );
  }
}
