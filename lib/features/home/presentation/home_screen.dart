import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/network/api_models.dart';
import '../../../core/notifications/push_notification_service.dart';
import '../../../core/storage/preferences_service.dart';
import '../../../core/sync/sync_service.dart';
import '../../../core/theme/semantic_colors.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/widgets/pani_brand_mark.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/home_repository.dart';
import '../domain/saved_location.dart';

String _paired(AppSettings s, SupplyWindow w) => PaniDateFormatters.paired(
  bsDate: w.bsDate,
  adDate: w.adDate,
  bsPrimary: s.bsPrimary,
  devanagariDigits: s.useDevanagariDigits,
);

String _windowTime(SupplyWindow w) =>
    [w.startAt, w.endAt ?? ''].where((e) => e.isNotEmpty).join(' – ');

Future<void> reportTap(
  BuildContext context,
  WidgetRef ref,
  ScheduleRow row,
  TapStatus status,
) async {
  final l = AppLocalizations.of(context)!;
  try {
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
  } catch (_) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l.errorGeneric)));
    return;
  }
  ref.invalidate(pendingReportsCountProvider);
  ref.invalidate(homeSchedulesProvider);
}

class TapReportButtons extends ConsumerWidget {
  const TapReportButtons({super.key, required this.row, this.compact = false});
  final ScheduleRow row;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final semantic = Theme.of(context).pani;
    final flowing = FilledButton.icon(
      onPressed: () => reportTap(context, ref, row, TapStatus.waterFlowing),
      icon: const Icon(Icons.water_drop, size: 18),
      label: Text(
        l.reportWaterFlowing,
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
      ),
      style: FilledButton.styleFrom(
        backgroundColor: semantic.waterFlowing,
        foregroundColor: semantic.onWaterFlowing,
        minimumSize: const Size(0, 48),
        padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
    final dry = OutlinedButton.icon(
      onPressed: () => reportTap(context, ref, row, TapStatus.dryTap),
      icon: const Icon(Icons.water_drop_outlined, size: 18),
      label: Text(
        l.reportDryTap,
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
      ),
      style: OutlinedButton.styleFrom(
        backgroundColor: semantic.dryTap,
        foregroundColor: semantic.onDryTap,
        side: BorderSide(color: semantic.dryTapBorder, width: 1),
        minimumSize: const Size(0, 48),
        padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
    return Row(
      children: [
        Expanded(child: flowing),
        const SizedBox(width: 8),
        Expanded(child: dry),
      ],
    );
  }
}

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  Timer? _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 60), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    ref.invalidate(savedLocationsProvider);
    ref.invalidate(homeSchedulesProvider);
    ref.invalidate(pendingReportsCountProvider);
    try {
      await ref.read(homeSchedulesProvider.future);
    } catch (_) {}
  }

  Future<void> _removeSaved(BuildContext context, SavedLocation loc) async {
    final l = AppLocalizations.of(context)!;
    await ref.read(homeRepositoryProvider).removeLocation(loc.id!);
    ref.invalidate(savedLocationsProvider);
    ref.invalidate(homeSchedulesProvider);
    ref.invalidate(pendingReportsCountProvider);
    unawaited(ref.read(reminderCoordinatorProvider).reschedule());
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${loc.query} — ${l.areaRemoved}'),
        action: SnackBarAction(
          label: l.undo,
          onPressed: () async {
            await ref.read(homeRepositoryProvider).saveLocation(loc);
            ref.invalidate(savedLocationsProvider);
            ref.invalidate(homeSchedulesProvider);
          },
        ),
      ),
    );
  }

  void _showManageSheet(BuildContext context, List<SavedLocation> saved) {
    final l = AppLocalizations.of(context)!;
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            l.manageSavedAreas,
            style: Theme.of(sheetContext).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          ...saved.map(
            (loc) => ListTile(
              leading: const Icon(Icons.place_outlined),
              title: Text(loc.query),
              subtitle: Text(loc.branch),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: l.removeArea,
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  _removeSaved(context, loc);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final settings = ref.watch(appSettingsProvider);
    final schedules = ref.watch(homeSchedulesProvider);
    final saved =
        ref.watch(savedLocationsProvider).value ?? const <SavedLocation>[];
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const PaniBrandMark(size: 30, borderRadius: 8),
            const SizedBox(width: 10),
            Text(l.appTitle),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: l.retry,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            onPressed: _refresh,
          ),
          const SettingsActionButton(),
        ],
      ),
      body: schedules.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            _ErrorState(message: l.errorGeneric, onRetry: _refresh),
        data: (result) {
          final rows = result.rows;
          if (saved.isEmpty) {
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
          final soonest = PaniDateFormatters.soonestWindow(rows, now: _now);
          final semantic = Theme.of(context).pani;
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (result.isOffline)
                  _StatusBanner(
                    icon: Icons.cloud_off_outlined,
                    color: semantic.disruptionWarning,
                    text: result.lastSyncedAt == null
                        ? l.offlineCached
                        : l.offlineLastSynced(
                            PaniDateFormatters.maybeDevanagari(
                              _formatTime(result.lastSyncedAt!),
                              use: settings.useDevanagariDigits,
                            ),
                          ),
                  ),
                if (result.pendingReportsCount > 0) ...[
                  if (result.isOffline) const SizedBox(height: 8),
                  _StatusBanner(
                    icon: Icons.sync_problem_outlined,
                    color: Theme.of(context).colorScheme.primary,
                    text: l.reportsQueuedCount(result.pendingReportsCount),
                    action: TextButton(
                      onPressed: () async {
                        await ref
                            .read(homeRepositoryProvider)
                            .syncPendingReports();
                        ref.invalidate(pendingReportsCountProvider);
                        ref.invalidate(homeSchedulesProvider);
                      },
                      child: Text(l.syncNow),
                    ),
                  ),
                ],
                if (soonest != null) ...[
                  const SizedBox(height: 12),
                  _CountdownHero(
                    row: soonest.row,
                    window: soonest.window,
                    now: _now,
                    settings: settings,
                  ),
                  const SizedBox(height: 16),
                ],
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l.savedAreas,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _showManageSheet(context, saved),
                      icon: const Icon(Icons.tune),
                      label: Text(l.manageSavedAreas),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: saved.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final loc = saved[i];
                      return Chip(
                        label: Text(loc.query),
                        deleteIcon: const Icon(Icons.close, size: 16),
                        onDeleted: loc.id == null
                            ? null
                            : () => _removeSaved(context, loc),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                ...rows.map(
                  (row) => Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(4, 8, 4, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ListTile(
                            title: Text(row.areas),
                            subtitle: Text(
                              [
                                '${row.branch}${row.zone.isEmpty ? '' : ' · ${row.zone}'}',
                                if (row.nextWindow != null)
                                  _paired(settings, row.nextWindow!),
                                if (row.timeRaw.isNotEmpty) row.timeRaw,
                                l.crowdReports(
                                  row.crowdReports6h.waterFlowing,
                                  row.crowdReports6h.dryTap,
                                ),
                              ].join('\n'),
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () =>
                                context.push('/home/schedule/${row.rowId}'),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: TapReportButtons(row: row, compact: true),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (rows.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: Text(
                      l.noUpcomingWindow,
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

String _formatTime(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({
    required this.icon,
    required this.color,
    required this.text,
    this.action,
  });
  final IconData icon;
  final Color color;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 8),
            Expanded(
              child: Text(text, style: Theme.of(context).textTheme.bodySmall),
            ),
            ?action,
          ],
        ),
      ),
    );
  }
}

class _CountdownHero extends StatelessWidget {
  const _CountdownHero({
    required this.row,
    required this.window,
    required this.now,
    required this.settings,
  });
  final ScheduleRow row;
  final SupplyWindow window;
  final DateTime now;
  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final semantic = Theme.of(context).pani;
    final status = PaniDateFormatters.formatCountdown(now, window);
    final dev = settings.useDevanagariDigits;
    final String statusText;
    final bool flowing = status.kind == CountdownKind.flowingNow;
    statusText = switch (status.kind) {
      CountdownKind.flowingNow =>
        status.untilEnd == null
            ? l.waterFlowingNow
            : l.countdownFlowingUntil(
                PaniDateFormatters.formatDuration(
                  status.untilEnd!,
                  devanagariDigits: dev,
                ),
              ),
      CountdownKind.upcoming => l.countdownUntilWater(
        PaniDateFormatters.formatDuration(
          status.untilStart!,
          devanagariDigits: dev,
        ),
      ),
      CountdownKind.passed => l.noUpcomingWindow,
      CountdownKind.unknown => l.nextWater,
    };
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  flowing ? Icons.water_drop : Icons.schedule,
                  size: 16,
                  color: semantic.primaryLight,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    flowing ? l.waterFlowingNow : l.nextWater,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Text(
                  _paired(settings, window),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              statusText,
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: flowing ? 0.65 : 0.25,
                minHeight: 6,
                backgroundColor: scheme.surfaceContainerHigh,
                valueColor: AlwaysStoppedAnimation<Color>(scheme.primary),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              row.areas,
              style: Theme.of(context).textTheme.titleMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              '${row.branch}${row.zone.isEmpty ? '' : ' · ${row.zone}'}',
              style: Theme.of(context).textTheme.labelSmall,
            ),
            const SizedBox(height: 2),
            Text(
              _paired(settings, window),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (_windowTime(window).isNotEmpty || row.timeRaw.isNotEmpty)
              Text(
                _windowTime(window).isEmpty ? row.timeRaw : _windowTime(window),
              ),
            const SizedBox(height: 4),
            Text(
              l.crowdReports(
                row.crowdReports6h.waterFlowing,
                row.crowdReports6h.dryTap,
              ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TapReportButtons(row: row),
          ],
        ),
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
    final rows =
        ref.watch(homeSchedulesProvider).value?.rows ?? const <ScheduleRow>[];
    ScheduleRow? row;
    for (final r in rows) {
      if ('${r.rowId}' == rowId) row = r;
    }
    final semantic = Theme.of(context).pani;
    final detail = row;
    return Scaffold(
      appBar: AppBar(title: Text(l.scheduleDetail)),
      body: detail == null
          ? Center(child: Text(l.noUpcomingWindow))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  detail.areas,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  '${detail.branch}${detail.zone.isEmpty ? '' : ' · ${detail.zone}'}',
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    Chip(
                      backgroundColor: semantic.verifiedBadge,
                      side: BorderSide.none,
                      avatar: Icon(
                        Icons.verified_outlined,
                        size: 16,
                        color: semantic.onVerifiedBadge,
                      ),
                      label: Text(
                        l.verificationStatus(detail.verificationStatus),
                        style: TextStyle(color: semantic.onVerifiedBadge),
                      ),
                    ),
                    Chip(
                      label: Text(
                        l.crowdReports(
                          detail.crowdReports6h.waterFlowing,
                          detail.crowdReports6h.dryTap,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TapReportButtons(row: detail),
                if (detail.contactPhone.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  ListTile(
                    leading: const Icon(Icons.call_outlined),
                    title: Text(l.contact),
                    subtitle: Text(
                      [
                        if (detail.contactName.isNotEmpty) detail.contactName,
                        detail.contactPhone,
                      ].join(' · '),
                    ),
                    onTap: () async {
                      final ok = await launchUrl(
                        Uri.parse('tel:${detail.contactPhone}'),
                      );
                      if (!ok && context.mounted) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text(l.couldNotCall)));
                      }
                    },
                  ),
                ],
                if (detail.remarks.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(detail.remarks),
                ],
                const SizedBox(height: 16),
                ...detail.upcomingWindows.map(
                  (w) => ListTile(
                    leading: const Icon(Icons.water_drop_outlined),
                    title: Text(_paired(settings, w)),
                    subtitle: Text(
                      _windowTime(w).isEmpty ? detail.timeRaw : _windowTime(w),
                    ),
                    trailing: Text(w.weekday),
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
