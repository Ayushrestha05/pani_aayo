import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/network/api_models.dart';
import '../../../core/storage/preferences_service.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/widgets/pani_brand_mark.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../explore/data/explore_repository.dart';
import '../data/notices_repository.dart';

class NoticesScreen extends ConsumerStatefulWidget {
  const NoticesScreen({super.key});
  @override
  ConsumerState<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends ConsumerState<NoticesScreen> {
  int _segment = 0;
  String _branch = '';
  String _helplineBranch = '';
  String _category = '';
  bool _relevantOnly = true;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final branches = ref.watch(branchesProvider).value ?? const <BranchInfo>[];
    // Categories are derived from the currently loaded (unfiltered-category)
    // notices so chips always match server category values.
    final loaded = ref
        .watch(
          filteredNoticesProvider(
            NoticesFilter(relevantOnly: _relevantOnly, branch: _branch),
          ),
        )
        .value;
    final categories = <String>{
      if (_category.isNotEmpty) _category,
      for (final n in loaded?.items ?? const <KuklNotice>[])
        if (n.category != null && n.category!.isNotEmpty) n.category!,
    }.toList()..sort();
    return Scaffold(
      appBar: AppBar(
        title: Text(l.noticesTitle),
        actions: const [SettingsActionButton()],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: SegmentedButton<int>(
              segments: [
                ButtonSegment(value: 0, label: Text(l.citizenNotices)),
                ButtonSegment(value: 1, label: Text(l.helplinesAndTankers)),
              ],
              selected: {_segment},
              onSelectionChanged: (s) => setState(() => _segment = s.first),
            ),
          ),
          if (_segment == 0) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 36,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        ChoiceChip(
                          label: Text(l.allBranches),
                          selected: _branch.isEmpty,
                          onSelected: (_) => setState(() => _branch = ''),
                        ),
                        for (final b in branches) ...[
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: Text(b.branch),
                            selected: _branch == b.branch,
                            onSelected: (_) =>
                                setState(() => _branch = b.branch),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 36,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        ChoiceChip(
                          label: Text(l.allCategories),
                          selected: _category.isEmpty,
                          onSelected: (_) => setState(() => _category = ''),
                        ),
                        for (final c in categories) ...[
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: Text(c),
                            selected: _category == c,
                            onSelected: (_) => setState(() => _category = c),
                          ),
                        ],
                      ],
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.relevantOnly),
                    value: _relevantOnly,
                    onChanged: (v) => setState(() => _relevantOnly = v),
                  ),
                ],
              ),
            ),
          ] else ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    ChoiceChip(
                      label: Text(l.allBranches),
                      selected: _helplineBranch.isEmpty,
                      onSelected: (_) => setState(() => _helplineBranch = ''),
                    ),
                    for (final b in branches) ...[
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: Text(b.branch),
                        selected: _helplineBranch == b.branch,
                        onSelected: (_) =>
                            setState(() => _helplineBranch = b.branch),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 8),
          Expanded(
            child: _segment == 0
                ? _NoticesList(
                    filter: NoticesFilter(
                      relevantOnly: _relevantOnly,
                      branch: _branch,
                      category: _category,
                    ),
                  )
                : _HelplinesList(branch: _helplineBranch),
          ),
        ],
      ),
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner({required this.lastSyncedAt});
  final DateTime? lastSyncedAt;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = lastSyncedAt == null
        ? l.offlineCached
        : '${l.offlineCached} ${l.lastSynced(_formatStamp(lastSyncedAt!))}';
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_off_outlined, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}

String _formatStamp(DateTime t) =>
    '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')} ${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

class _NoticesList extends ConsumerWidget {
  const _NoticesList({required this.filter});
  final NoticesFilter filter;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final settings = ref.watch(appSettingsProvider);
    final async = ref.watch(filteredNoticesProvider(filter));
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.errorGeneric),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => ref.invalidate(filteredNoticesProvider(filter)),
              child: Text(l.retry),
            ),
          ],
        ),
      ),
      data: (result) {
        final notices = result.items;
        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(filteredNoticesProvider(filter));
            try {
              await ref.read(filteredNoticesProvider(filter).future);
            } catch (_) {}
          },
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              if (result.isOffline)
                _OfflineBanner(lastSyncedAt: result.lastSyncedAt),
              if (notices.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 32),
                  child: Center(child: Text(l.noNotices)),
                ),
              ...notices.map((n) {
                final isNe =
                    Localizations.localeOf(context).languageCode == 'ne';
                final summary = isNe ? n.summaryNe : n.summaryEn;
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(n.title),
                    subtitle: Text(
                      [
                        if (n.dateBs.isNotEmpty)
                          PaniDateFormatters.maybeDevanagari(
                            n.dateBs,
                            use: settings.useDevanagariDigits,
                          ),
                        if (summary != null && summary.isNotEmpty) summary,
                      ].join('\n'),
                    ),
                    trailing: n.category == null || n.category!.isEmpty
                        ? null
                        : Chip(
                            label: Text(n.category!),
                            visualDensity: VisualDensity.compact,
                          ),
                    onTap: () => context.push('/notices/${n.id}'),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

class _HelplinesList extends ConsumerWidget {
  const _HelplinesList({required this.branch});
  final String branch;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final async = ref.watch(helplinesProvider(branch));
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.errorGeneric),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => ref.invalidate(helplinesProvider(branch)),
              child: Text(l.retry),
            ),
          ],
        ),
      ),
      data: (result) {
        final dir = result.items;
        Future<void> call(String phone) async {
          final ok = await launchUrl(Uri.parse('tel:$phone'));
          if (!ok && context.mounted) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(l.couldNotCall)));
          }
        }

        Future<void> openNotice(HelplineNotice n) async {
          final isNe = Localizations.localeOf(context).languageCode == 'ne';
          final summary = isNe ? n.summaryNe : n.summaryEn;
          if (n.url.isNotEmpty) {
            final ok = await launchUrl(
              Uri.parse(n.url),
              mode: LaunchMode.externalApplication,
            );
            if (!ok && context.mounted) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(l.couldNotOpenLink)));
            }
            return;
          }
          if (!context.mounted) return;
          showDialog<void>(
            context: context,
            builder: (dctx) => AlertDialog(
              title: Text(n.title),
              content: Text(summary ?? n.dateBs),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dctx).pop(),
                  child: Text(l.retry),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(helplinesProvider(branch));
            try {
              await ref.read(helplinesProvider(branch).future);
            } catch (_) {}
          },
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              if (result.isOffline)
                _OfflineBanner(lastSyncedAt: result.lastSyncedAt),
              if (dir.contacts.isEmpty) Text(l.noHelplines),
              ...dir.contacts.map(
                (c) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(
                      c.contactName.isNotEmpty ? c.contactName : c.contactPhone,
                    ),
                    subtitle: Text(
                      [
                        c.branch,
                        if (c.zones.isNotEmpty) c.zones.join(', '),
                        if (c.sampleAreas.isNotEmpty) c.sampleAreas.join(', '),
                        c.contactPhone,
                      ].where((e) => e.isNotEmpty).join(' · '),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.call),
                      tooltip: l.call,
                      onPressed: () => call(c.contactPhone),
                    ),
                    onTap: () => call(c.contactPhone),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l.tankerNotices,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              ...dir.tankerNotices.map(
                (n) => ListTile(
                  title: Text(n.title),
                  subtitle: Text(n.dateBs),
                  trailing: const Icon(Icons.open_in_new, size: 18),
                  onTap: () => openNotice(n),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l.disruptionNotices,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              ...dir.supplyDisruptionNotices.map(
                (n) => ListTile(
                  title: Text(n.title),
                  subtitle: Text(n.dateBs),
                  trailing: const Icon(Icons.open_in_new, size: 18),
                  onTap: () => openNotice(n),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class NoticeDetailScreen extends ConsumerWidget {
  const NoticeDetailScreen({super.key, required this.notice});
  final KuklNotice notice;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final settings = ref.watch(appSettingsProvider);
    final isNe = Localizations.localeOf(context).languageCode == 'ne';
    final summary = isNe ? notice.summaryNe : notice.summaryEn;
    return Scaffold(
      appBar: AppBar(title: Text(l.noticeDetail)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(notice.title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (notice.dateBs.isNotEmpty)
            Text(
              PaniDateFormatters.maybeDevanagari(
                notice.dateBs,
                use: settings.useDevanagariDigits,
              ),
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              if (notice.category != null && notice.category!.isNotEmpty)
                Chip(label: Text(notice.category!)),
              for (final b in notice.affectedBranches) Chip(label: Text(b)),
            ],
          ),
          if (notice.affectedAreas.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final a in notice.affectedAreas)
                  Chip(label: Text(a), visualDensity: VisualDensity.compact),
              ],
            ),
          ],
          const SizedBox(height: 16),
          if (summary != null && summary.isNotEmpty) Text(summary),
          if (notice.url.isNotEmpty) ...[
            const SizedBox(height: 24),
            FilledButton.tonalIcon(
              onPressed: () async {
                final ok = await launchUrl(
                  Uri.parse(notice.url),
                  mode: LaunchMode.externalApplication,
                );
                if (!ok && context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(l.couldNotOpenLink)));
                }
              },
              icon: const Icon(Icons.open_in_new),
              label: Text(l.openOriginalNotice),
            ),
          ],
        ],
      ),
    );
  }
}
