import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_models.dart';
import '../../../core/theme/semantic_colors.dart';
import '../../../core/widgets/pani_brand_mark.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../explore/data/explore_repository.dart';
import '../../home/data/home_repository.dart' show savedLocationsProvider;
import '../../home/domain/saved_location.dart';
import '../data/insights_repository.dart';

String _fmtNum(double? v) => v == null ? '—' : v.toStringAsFixed(1);

class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});
  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  int _segment = 0;
  String? _areaOverride; // "branch|query" when user picked via search/dropdown
  String? _diffBranch;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.insightsTitle),
        actions: const [SettingsActionButton()],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SegmentedButton<int>(
              segments: [
                ButtonSegment(
                  value: 0,
                  icon: const Icon(Icons.bar_chart_outlined),
                  label: Text(l.insightsBranches),
                ),
                ButtonSegment(
                  value: 1,
                  icon: const Icon(Icons.place_outlined),
                  label: Text(l.insightsMyArea),
                ),
                ButtonSegment(
                  value: 2,
                  icon: const Icon(Icons.swap_horiz),
                  label: Text(l.insightsChanges),
                ),
              ],
              selected: {_segment},
              onSelectionChanged: (s) => setState(() => _segment = s.first),
            ),
          ),
          Expanded(
            child: switch (_segment) {
              0 => const _BranchesView(),
              1 => _MyAreaView(
                picked: _areaOverride,
                onPick: (v) => setState(() => _areaOverride = v),
              ),
              _ => _DiffView(
                branch: _diffBranch,
                onPick: (v) => setState(() => _diffBranch = v),
              ),
            },
          ),
        ],
      ),
    );
  }
}

class _OfflineNote extends StatelessWidget {
  const _OfflineNote();
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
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
            child: Text(
              l.offlineCached,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _BranchesView extends ConsumerWidget {
  const _BranchesView();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final async = ref.watch(branchReliabilityProvider);
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) =>
          _ErrorRetry(onRetry: () => ref.invalidate(branchReliabilityProvider)),
      data: (result) {
        final branches = [...result.items]
          ..sort(
            (a, b) => (b.avgSupplyDaysPerMonth ?? -1).compareTo(
              a.avgSupplyDaysPerMonth ?? -1,
            ),
          );
        final maxInterval = branches.fold<double>(
          1,
          (m, b) => [
            m,
            b.drySeasonAvgDays ?? 0,
            b.monsoonAvgDays ?? 0,
          ].reduce((a, c) => a > c ? a : c),
        );
        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(branchReliabilityProvider);
            try {
              await ref.read(branchReliabilityProvider.future);
            } catch (_) {}
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              if (result.isOffline) const _OfflineNote(),
              if (branches.isEmpty) Center(child: Text(l.noResults)),
              ...branches.map(
                (b) => Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          b.branch,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l.avgSupplyDaysMonth(
                            _fmtNum(b.avgSupplyDaysPerMonth),
                          ),
                        ),
                        Text(l.schedulesCount(b.schedulesCount, b.totalRows)),
                        if (b.avgIntervalDays != null)
                          Text(l.avgIntervalDays(_fmtNum(b.avgIntervalDays))),
                        const SizedBox(height: 8),
                        _CompareBar(
                          label: l.drySeason,
                          value: b.drySeasonAvgDays,
                          maxValue: maxInterval,
                        ),
                        const SizedBox(height: 4),
                        _CompareBar(
                          label: l.monsoon,
                          value: b.monsoonAvgDays,
                          maxValue: maxInterval,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CompareBar extends StatelessWidget {
  const _CompareBar({
    required this.label,
    required this.value,
    required this.maxValue,
  });
  final String label;
  final double? value;
  final double maxValue;
  @override
  Widget build(BuildContext context) {
    final semantic = Theme.of(context).pani;
    final scheme = Theme.of(context).colorScheme;
    final frac = value == null || maxValue <= 0
        ? 0.0
        : (value! / maxValue).clamp(0.0, 1.0);
    return Row(
      children: [
        SizedBox(
          width: 92,
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: frac,
              minHeight: 8,
              color: semantic.primaryLight,
              backgroundColor: scheme.surfaceContainerHigh,
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 34,
          child: Text(
            _fmtNum(value),
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

class _MyAreaView extends ConsumerWidget {
  const _MyAreaView({required this.picked, required this.onPick});
  final String? picked;
  final ValueChanged<String?> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final saved =
        ref.watch(savedLocationsProvider).value ?? const <SavedLocation>[];
    final semantic = Theme.of(context).pani;
    final selected = picked != null
        ? saved.where((s) => '${s.branch}|${s.query}' == picked).firstOrNull
        : (saved.isEmpty ? null : saved.first);
    if (saved.isEmpty && picked == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(l.noSavedAreasHint, textAlign: TextAlign.center),
        ),
      );
    }
    final key = selected == null
        ? null
        : AreaHistoryKey(selected.query, branch: selected.branch);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: DropdownButtonFormField<String>(
            initialValue: selected == null
                ? null
                : '${selected.branch}|${selected.query}',
            decoration: InputDecoration(
              labelText: l.insightsMyArea,
              border: const OutlineInputBorder(),
            ),
            items: saved
                .map(
                  (s) => DropdownMenuItem(
                    value: '${s.branch}|${s.query}',
                    child: Text(s.query),
                  ),
                )
                .toList(),
            onChanged: onPick,
          ),
        ),
        Expanded(
          child: key == null
              ? const SizedBox.shrink()
              : ref
                    .watch(areaHistoryProvider(key))
                    .when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (e, _) => _ErrorRetry(
                        onRetry: () => ref.invalidate(areaHistoryProvider(key)),
                      ),
                      data: (result) {
                        final hist = result.items;
                        final crowd = hist.crowd;
                        return RefreshIndicator(
                          onRefresh: () async {
                            ref.invalidate(areaHistoryProvider(key));
                            try {
                              await ref.read(areaHistoryProvider(key).future);
                            } catch (_) {}
                          },
                          child: ListView(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            children: [
                              if (result.isOffline) const _OfflineNote(),
                              Text(
                                l.insightsAreaHistoryFor(hist.query),
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 12),
                              Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l.crowdRatioFlowing(
                                          crowd.waterFlowingRatio == null
                                              ? '—'
                                              : '${(crowd.waterFlowingRatio! * 100).round()}',
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(6),
                                        child: LinearProgressIndicator(
                                          value: crowd.waterFlowingRatio ?? 0,
                                          minHeight: 14,
                                          color: semantic.waterFlowing,
                                          backgroundColor: semantic.dryTap
                                              .withValues(alpha: 0.25),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        l.crowdReports(
                                          crowd.waterFlowing,
                                          crowd.dryTap,
                                        ),
                                      ),
                                      if (crowd.total == 0)
                                        Text(l.noCrowdReports),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              if (hist.history.isEmpty)
                                Text(l.insightsNoHistory),
                              ...hist.history.map(
                                (h) => ListTile(
                                  leading: const Icon(
                                    Icons.calendar_month_outlined,
                                  ),
                                  title: Text(
                                    '${h.bsMonth} ${h.bsYear ?? ''}'.trim(),
                                  ),
                                  subtitle: Text(
                                    [
                                      l.rowsCount(h.rowsCount),
                                      l.historyIntervalDays(
                                        _fmtNum(h.avgIntervalDays),
                                      ),
                                    ].join(' · '),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}

class _DiffView extends ConsumerWidget {
  const _DiffView({required this.branch, required this.onPick});
  final String? branch;
  final ValueChanged<String?> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final branches = ref.watch(branchesProvider).value ?? const <BranchInfo>[];
    final selected =
        branch ?? (branches.isEmpty ? null : branches.first.branch);
    final semantic = Theme.of(context).pani;
    if (branches.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: DropdownButtonFormField<String>(
            initialValue: selected,
            decoration: InputDecoration(
              labelText: l.branches,
              border: const OutlineInputBorder(),
            ),
            items: branches
                .map(
                  (b) =>
                      DropdownMenuItem(value: b.branch, child: Text(b.branch)),
                )
                .toList(),
            onChanged: onPick,
          ),
        ),
        Expanded(
          child: selected == null
              ? const SizedBox.shrink()
              : ref
                    .watch(scheduleDiffProvider(selected))
                    .when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (e, _) => _ErrorRetry(
                        onRetry: () =>
                            ref.invalidate(scheduleDiffProvider(selected)),
                      ),
                      data: (result) {
                        final diff = result.items;
                        final hasChanges =
                            diff.addedAreas.isNotEmpty ||
                            diff.removedAreas.isNotEmpty ||
                            diff.changedRows.isNotEmpty;
                        return RefreshIndicator(
                          onRefresh: () async {
                            ref.invalidate(scheduleDiffProvider(selected));
                            try {
                              await ref.read(
                                scheduleDiffProvider(selected).future,
                              );
                            } catch (_) {}
                          },
                          child: ListView(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            children: [
                              if (result.isOffline) const _OfflineNote(),
                              Text(
                                l.scheduleDiffFor(selected),
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              if (diff.latest != null)
                                Text(
                                  '${l.latestSchedule}: ${diff.latest!.title} (${diff.latest!.bsMonth} ${diff.latest!.bsYear ?? ''})',
                                ),
                              if (diff.previous != null)
                                Text(
                                  '${l.previousSchedule}: ${diff.previous!.title} (${diff.previous!.bsMonth} ${diff.previous!.bsYear ?? ''})',
                                ),
                              const SizedBox(height: 12),
                              if (!hasChanges) Text(l.noScheduleChanges),
                              if (diff.addedAreas.isNotEmpty) ...[
                                Text(
                                  l.addedAreas,
                                  style: Theme.of(context).textTheme.titleSmall
                                      ?.copyWith(color: semantic.verifiedBadge),
                                ),
                                const SizedBox(height: 4),
                                Wrap(
                                  spacing: 8,
                                  children: [
                                    for (final a in diff.addedAreas)
                                      Chip(label: Text(a)),
                                  ],
                                ),
                                const SizedBox(height: 12),
                              ],
                              if (diff.removedAreas.isNotEmpty) ...[
                                Text(
                                  l.removedAreas,
                                  style: Theme.of(context).textTheme.titleSmall
                                      ?.copyWith(color: semantic.dryTap),
                                ),
                                const SizedBox(height: 4),
                                Wrap(
                                  spacing: 8,
                                  children: [
                                    for (final a in diff.removedAreas)
                                      Chip(label: Text(a)),
                                  ],
                                ),
                                const SizedBox(height: 12),
                              ],
                              if (diff.changedRows.isNotEmpty) ...[
                                Text(
                                  l.changedRows,
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                const SizedBox(height: 4),
                                ...diff.changedRows.map(
                                  (c) => Card(
                                    child: ListTile(
                                      title: Text(
                                        [c.zone, c.areas]
                                            .where((e) => e.isNotEmpty)
                                            .join(' · '),
                                      ),
                                      subtitle: Text(
                                        l.beforeAfter(
                                          c.before.describe(),
                                          c.after.describe(),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}

class _ErrorRetry extends StatelessWidget {
  const _ErrorRetry({required this.onRetry});
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l.errorGeneric),
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: Text(l.retry)),
        ],
      ),
    );
  }
}
