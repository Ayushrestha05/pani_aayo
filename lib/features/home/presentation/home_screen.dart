import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_models.dart';
import '../../../core/storage/preferences_service.dart';
import '../../../core/theme/semantic_colors.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/home_repository.dart';

String _paired(AppSettings s, SupplyWindow w) => PaniDateFormatters.paired(
  bsDate: w.bsDate,
  adDate: w.adDate,
  bsPrimary: s.bsPrimary,
  devanagariDigits: s.useDevanagariDigits,
);

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _report(
    BuildContext context,
    WidgetRef ref,
    ScheduleRow row,
    TapStatus status,
  ) async {
    final l = AppLocalizations.of(context)!;
    final sent = await ref
        .read(homeRepositoryProvider)
        .reportTap(
          branch: row.branch,
          area: row.areas,
          zone: row.zone,
          status: status,
        );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(sent ? l.reportSubmitted : l.reportQueued)),
    );
    ref.invalidate(homeSchedulesProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final settings = ref.watch(appSettingsProvider);
    final schedules = ref.watch(homeSchedulesProvider);
    final saved = ref.watch(savedLocationsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.homeTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: l.retry,
            onPressed: () {
              ref.invalidate(savedLocationsProvider);
              ref.invalidate(homeSchedulesProvider);
            },
          ),
        ],
      ),
      body: schedules.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => _ErrorState(
          message: l.errorGeneric,
          onRetry: () => ref.invalidate(homeSchedulesProvider),
        ),
        data: (rows) {
          if (saved.value?.isEmpty ?? true) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.water_drop_outlined, size: 64),
                    const SizedBox(height: 16),
                    Text(
                      l.noSavedAreas,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(l.noSavedAreasHint, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => context.go('/explore'),
                      child: Text(l.exploreCta),
                    ),
                  ],
                ),
              ),
            );
          }
          final withWindow = rows.where((r) => r.nextWindow != null).toList()
            ..sort(
              (a, b) => a.nextWindow!.adDate.compareTo(b.nextWindow!.adDate),
            );
          final next = withWindow.isEmpty ? null : withWindow.first;
          final semantic = Theme.of(context).extension<PaniSemanticColors>();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (next != null) ...[
                Card(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.nextWater,
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          next.areas,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _paired(settings, next.nextWindow!),
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: semantic?.waterFlowing,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        if (next.timeRaw.isNotEmpty) Text(next.timeRaw),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Text(
                l.savedAreas,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              ...rows.map(
                (row) => Card(
                  child: ListTile(
                    title: Text(row.areas),
                    subtitle: Text(
                      [
                        if (row.nextWindow != null)
                          _paired(settings, row.nextWindow!),
                        if (row.timeRaw.isNotEmpty) row.timeRaw,
                        l.crowdReports(
                          row.crowdReports6h.waterFlowing,
                          row.crowdReports6h.dryTap,
                        ),
                      ].join('\n'),
                    ),
                    trailing: PopupMenuButton<TapStatus>(
                      icon: const Icon(Icons.more_vert),
                      onSelected: (s) => _report(context, ref, row, s),
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: TapStatus.waterFlowing,
                          child: Text(l.reportWaterFlowing),
                        ),
                        PopupMenuItem(
                          value: TapStatus.dryTap,
                          child: Text(l.reportDryTap),
                        ),
                      ],
                    ),
                    onTap: () => context.push('/home/schedule/${row.rowId}'),
                  ),
                ),
              ),
              if (rows.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: Text(l.noUpcomingWindow, textAlign: TextAlign.center),
                ),
            ],
          );
        },
      ),
    );
  }
}

class ScheduleDetailScreen extends ConsumerWidget {
  const ScheduleDetailScreen({super.key, required this.rowId});
  final String rowId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final settings = ref.watch(appSettingsProvider);
    final rows = ref.watch(homeSchedulesProvider).value ?? const [];
    ScheduleRow? row;
    for (final r in rows) {
      if ('${r.rowId}' == rowId) row = r;
    }
    return Scaffold(
      appBar: AppBar(title: Text(l.scheduleDetail)),
      body: row == null
          ? Center(child: Text(l.noUpcomingWindow))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(row.areas, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Text('${row.branch} · ${row.zone}'),
                const SizedBox(height: 8),
                if (row.timeRaw.isNotEmpty) Text(row.timeRaw),
                const SizedBox(height: 16),
                ...row.upcomingWindows.map(
                  (w) => ListTile(
                    leading: const Icon(Icons.water_drop_outlined),
                    title: Text(_paired(settings, w)),
                    subtitle: Text(
                      [
                        w.startAt,
                        w.endAt ?? '',
                      ].where((e) => e.isNotEmpty).join(' – '),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message),
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: Text(l.retry)),
        ],
      ),
    );
  }
}
