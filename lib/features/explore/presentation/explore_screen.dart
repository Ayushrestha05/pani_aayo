import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/location/location_service.dart';
import '../../../core/network/api_models.dart';
import '../../../core/storage/preferences_service.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/widgets/pani_brand_mark.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/explore_repository.dart';
import '../../home/data/home_repository.dart';
import '../../home/domain/saved_location.dart';
import '../../home/presentation/home_screen.dart' show TapReportButtons;

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});
  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final _controller = TextEditingController();
  final _mapController = MapController();
  List<AreaInfo> _areas = const [];
  List<NearbyZone> _nearby = const [];
  bool _busy = false;
  String? _error;
  String _branch = '';

  @override
  void dispose() {
    _controller.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _centerOn(double? lat, double? lng) {
    if (lat == null || lng == null) return;
    _mapController.move(LatLng(lat, lng), 14);
  }

  Future<void> _search() async {
    final q = _controller.text.trim();
    if (q.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final results = await ref
          .read(exploreRepositoryProvider)
          .searchAreas(q, branch: _branch);
      if (!mounted) return;
      setState(() {
        _areas = results;
        _busy = false;
      });
      final first = results
          .where((a) => a.lat != null && a.lng != null)
          .firstOrNull;
      if (first != null) _centerOn(first.lat, first.lng);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = AppLocalizations.of(context)!.errorGeneric;
      });
    }
  }

  Future<void> _fetchNearby(double lat, double lng) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final results = await ref
          .read(exploreRepositoryProvider)
          .nearby(lat, lng);
      if (!mounted) return;
      setState(() {
        _nearby = results;
        _busy = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = AppLocalizations.of(context)!.errorGeneric;
      });
    }
  }

  Future<void> _nearbyMe() async {
    final l = AppLocalizations.of(context)!;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final pos = await ref.read(locationServiceProvider).getCurrentPosition();
      _centerOn(pos.latitude, pos.longitude);
      final results = await ref
          .read(exploreRepositoryProvider)
          .nearby(pos.latitude, pos.longitude);
      if (!mounted) return;
      setState(() {
        _nearby = results;
        _busy = false;
      });
    } on LocationFailure catch (failure) {
      if (!mounted) return;
      final (message, openSettings) = switch (failure.reason) {
        LocationFailureReason.servicesDisabled => (
          l.locationServicesDisabled,
          true,
        ),
        LocationFailureReason.permissionDeniedForever => (
          l.locationPermissionPermanentlyDenied,
          true,
        ),
        LocationFailureReason.permissionDenied => (
          l.locationPermissionDenied,
          false,
        ),
        LocationFailureReason.unavailable => (l.locationUnavailable, false),
      };
      setState(() {
        _busy = false;
        _error = message;
      });
      if (openSettings) {
        final service = ref.read(locationServiceProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            action: SnackBarAction(
              label: l.openSettings,
              onPressed: () {
                if (failure.reason == LocationFailureReason.servicesDisabled) {
                  service.openLocationSettings();
                } else {
                  service.openAppSettings();
                }
              },
            ),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = AppLocalizations.of(context)!.errorGeneric;
      });
    }
  }

  bool _isSaved(String branch, String query) {
    final saved =
        ref.read(savedLocationsProvider).value ?? const <SavedLocation>[];
    return saved.any((s) => s.branch == branch && s.query == query);
  }

  Future<void> _saveLocation(SavedLocation loc) async {
    await ref.read(homeRepositoryProvider).saveLocation(loc);
    ref.invalidate(savedLocationsProvider);
    ref.invalidate(homeSchedulesProvider);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.saved)),
    );
  }

  Future<void> _save(AreaInfo a) => _saveLocation(
    SavedLocation(
      branch: a.branch,
      areaName: a.nameEn.isNotEmpty ? a.nameEn : a.nameNe,
      nameNe: a.nameNe,
      lat: a.lat,
      lng: a.lng,
    ),
  );

  void _showAreaSheet({
    required String nameEn,
    required String nameNe,
    required String branch,
    ScheduleRow? scheduleRow,
    double? lat,
    double? lng,
  }) {
    final l = AppLocalizations.of(context)!;
    final settings = ref.read(appSettingsProvider);
    final query = nameEn.isNotEmpty ? nameEn : nameNe;
    final saved = _isSaved(branch, query);
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(query, style: Theme.of(sheetContext).textTheme.titleLarge),
            if (nameNe.isNotEmpty && nameNe != query) Text(nameNe),
            const SizedBox(height: 4),
            Text(branch),
            if (scheduleRow?.nextWindow != null) ...[
              const SizedBox(height: 8),
              Text(
                '${l.nextWater}: ${PaniDateFormatters.paired(bsDate: scheduleRow!.nextWindow!.bsDate, adDate: scheduleRow.nextWindow!.adDate, bsPrimary: settings.bsPrimary, devanagariDigits: settings.useDevanagariDigits)}'
                '${scheduleRow.timeRaw.isEmpty ? '' : ' · ${scheduleRow.timeRaw}'}',
              ),
            ],
            if (scheduleRow != null) ...[
              const SizedBox(height: 8),
              Text(
                l.crowdReports(
                  scheduleRow.crowdReports6h.waterFlowing,
                  scheduleRow.crowdReports6h.dryTap,
                ),
              ),
              const SizedBox(height: 8),
              TapReportButtons(row: scheduleRow, compact: true),
            ],
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: saved
                      ? null
                      : () {
                          Navigator.of(sheetContext).pop();
                          _saveLocation(
                            SavedLocation(
                              branch: branch,
                              areaName: query,
                              nameNe: nameNe,
                              lat: lat,
                              lng: lng,
                            ),
                          );
                        },
                  icon: Icon(saved ? Icons.check : Icons.bookmark_add_outlined),
                  label: Text(saved ? l.alreadySaved : l.saveToMyWater),
                ),
                OutlinedButton(
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    context.push(
                      '/explore/area?q=${Uri.encodeQueryComponent(query)}&branch=${Uri.encodeQueryComponent(branch)}',
                    );
                  },
                  child: Text(l.viewSchedule),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final settings = ref.watch(appSettingsProvider);
    final branches = ref.watch(branchesProvider).value ?? const <BranchInfo>[];
    final savedNow =
        ref.watch(savedLocationsProvider).value ?? const <SavedLocation>[];
    bool isSavedSaved(String branch, String query) =>
        savedNow.any((s) => s.branch == branch && s.query == query);
    final markers = <Marker>[
      for (final a in _areas)
        if (a.lat != null && a.lng != null)
          Marker(
            point: LatLng(a.lat!, a.lng!),
            width: 40,
            height: 40,
            child: GestureDetector(
              onTap: () => _showAreaSheet(
                nameEn: a.nameEn,
                nameNe: a.nameNe,
                branch: a.branch,
                lat: a.lat,
                lng: a.lng,
              ),
              child: const Icon(Icons.location_pin, color: Colors.red),
            ),
          ),
      for (final z in _nearby)
        if (z.matchedArea.lat != null && z.matchedArea.lng != null)
          Marker(
            point: LatLng(z.matchedArea.lat!, z.matchedArea.lng!),
            width: 40,
            height: 40,
            child: GestureDetector(
              onTap: () => _showAreaSheet(
                nameEn: z.matchedArea.nameEn,
                nameNe: z.matchedArea.nameNe,
                branch: z.branch,
                scheduleRow: z.scheduleRow,
                lat: z.matchedArea.lat,
                lng: z.matchedArea.lng,
              ),
              child: const Icon(Icons.my_location, color: Colors.blue),
            ),
          ),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(l.exploreTitle),
        actions: const [SettingsActionButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: InputDecoration(
                    labelText: l.searchHint,
                    border: const OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _search(),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _busy ? null : _search,
                child: Text(l.search),
              ),
            ],
          ),
          const SizedBox(height: 8),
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
                    onSelected: (_) => setState(() => _branch = b.branch),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _busy ? null : _nearbyMe,
            icon: const Icon(Icons.my_location),
            label: Text(l.useMyLocation),
          ),
          if (_busy)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          const SizedBox(height: 16),
          SizedBox(
            height: 280,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: const LatLng(27.7172, 85.3240),
                  initialZoom: 12,
                  onTap: (_, point) =>
                      _fetchNearby(point.latitude, point.longitude),
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'org.brainoutofbounds.pani_aayo',
                  ),
                  if (markers.isNotEmpty) MarkerLayer(markers: markers),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l.tapMapHint,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          if (_nearby.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              l.nearbyResults,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            ..._nearby.map((z) {
              final query = z.matchedArea.nameEn.isNotEmpty
                  ? z.matchedArea.nameEn
                  : z.matchedArea.nameNe;
              final next = z.scheduleRow?.nextWindow;
              return ListTile(
                title: Text(query),
                subtitle: Text(
                  [
                    '${z.branch} · ${z.distanceM.toStringAsFixed(0)} m',
                    if (next != null)
                      '${l.nextWater}: ${PaniDateFormatters.paired(bsDate: next.bsDate, adDate: next.adDate, bsPrimary: settings.bsPrimary, devanagariDigits: settings.useDevanagariDigits)}${z.scheduleRow!.timeRaw.isEmpty ? '' : ' · ${z.scheduleRow!.timeRaw}'}',
                  ].join('\n'),
                ),
                trailing: IconButton(
                  icon: Icon(
                    isSavedSaved(z.branch, query)
                        ? Icons.bookmark
                        : Icons.bookmark_add_outlined,
                  ),
                  tooltip: isSavedSaved(z.branch, query)
                      ? l.alreadySaved
                      : l.saveArea,
                  onPressed: isSavedSaved(z.branch, query)
                      ? null
                      : () => _saveLocation(
                          SavedLocation(
                            branch: z.branch,
                            areaName: query,
                            nameNe: z.matchedArea.nameNe,
                            lat: z.matchedArea.lat,
                            lng: z.matchedArea.lng,
                          ),
                        ),
                ),
                onTap: () => _showAreaSheet(
                  nameEn: z.matchedArea.nameEn,
                  nameNe: z.matchedArea.nameNe,
                  branch: z.branch,
                  scheduleRow: z.scheduleRow,
                  lat: z.matchedArea.lat,
                  lng: z.matchedArea.lng,
                ),
              );
            }),
          ],
          if (_areas.isNotEmpty) ...[
            const SizedBox(height: 16),
            ..._areas.map((a) {
              final query = a.nameEn.isNotEmpty ? a.nameEn : a.nameNe;
              final saved = isSavedSaved(a.branch, query);
              return ListTile(
                title: Text(query),
                subtitle: Text('${a.branch} · ${a.nameNe}'),
                trailing: IconButton(
                  icon: Icon(
                    saved ? Icons.bookmark : Icons.bookmark_add_outlined,
                  ),
                  tooltip: saved ? l.alreadySaved : l.saveArea,
                  onPressed: saved ? null : () => _save(a),
                ),
                onTap: () => _showAreaSheet(
                  nameEn: a.nameEn,
                  nameNe: a.nameNe,
                  branch: a.branch,
                  lat: a.lat,
                  lng: a.lng,
                ),
              );
            }),
          ],
          if (!_busy && _areas.isEmpty && _nearby.isEmpty && _error == null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(l.noResults, textAlign: TextAlign.center),
            ),
        ],
      ),
    );
  }
}

/// Detail route target: schedules for a queried area.
class ExploreAreaScreen extends ConsumerWidget {
  const ExploreAreaScreen({super.key, required this.query, this.branch = ''});
  final String query;
  final String branch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final settings = ref.watch(appSettingsProvider);
    final repo = ref.read(exploreRepositoryProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.areaDetail)),
      body: FutureBuilder<List<ScheduleRow>>(
        future: repo.schedulesForArea(query, branch: branch),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text(l.errorGeneric));
          }
          final rows = snapshot.data ?? const <ScheduleRow>[];
          if (rows.isEmpty) {
            return Center(child: Text(l.noResults));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(query, style: Theme.of(context).textTheme.titleLarge),
              if (branch.isNotEmpty) Text(branch),
              const SizedBox(height: 12),
              ...rows.map(
                (row) => Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          row.areas,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          '${row.branch}${row.zone.isEmpty ? '' : ' · ${row.zone}'}',
                        ),
                        if (row.timeRaw.isNotEmpty) Text(row.timeRaw),
                        const SizedBox(height: 8),
                        ...row.upcomingWindows.map(
                          (w) => ListTile(
                            dense: true,
                            leading: const Icon(Icons.water_drop_outlined),
                            title: Text(
                              PaniDateFormatters.paired(
                                bsDate: w.bsDate,
                                adDate: w.adDate,
                                bsPrimary: settings.bsPrimary,
                                devanagariDigits: settings.useDevanagariDigits,
                              ),
                            ),
                            subtitle: Text(
                              [
                                w.startAt,
                                w.endAt ?? '',
                              ].where((e) => e.isNotEmpty).join(' – '),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l.crowdReports(
                            row.crowdReports6h.waterFlowing,
                            row.crowdReports6h.dryTap,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            TapReportButtons(row: row, compact: true),
                            OutlinedButton.icon(
                              onPressed: () async {
                                await ref
                                    .read(homeRepositoryProvider)
                                    .saveLocation(
                                      SavedLocation(
                                        branch: row.branch,
                                        areaName: query,
                                        nameNe: '',
                                        lat: null,
                                        lng: null,
                                      ),
                                    );
                                ref.invalidate(savedLocationsProvider);
                                ref.invalidate(homeSchedulesProvider);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(l.saved)),
                                  );
                                }
                              },
                              icon: const Icon(Icons.bookmark_add_outlined),
                              label: Text(l.saveToMyWater),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
