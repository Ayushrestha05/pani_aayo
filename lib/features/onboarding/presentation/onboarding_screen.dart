import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/location/location_service.dart';
import '../../../core/storage/preferences_service.dart';
import '../../../core/widgets/pani_brand_mark.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../explore/data/explore_repository.dart';
import '../../home/data/home_repository.dart';
import '../../home/domain/saved_location.dart';
import '../../changelog/data/changelog_data.dart';

class _Option {
  const _Option({
    required this.branch,
    required this.nameEn,
    required this.nameNe,
    this.lat,
    this.lng,
    this.distanceM,
  });
  final String branch;
  final String nameEn;
  final String nameNe;
  final double? lat;
  final double? lng;
  final double? distanceM;
  String get key => '$branch|$nameEn|$nameNe';
  String get displayName => nameEn.isNotEmpty ? nameEn : nameNe;
}

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  final _searchController = TextEditingController();
  final _mapController = MapController();
  int _step = 0;
  bool _busy = false;
  String? _error;
  LatLng? _pin;
  List<_Option> _results = const [];
  final Map<String, _Option> _selected = {};

  @override
  void dispose() {
    _pageController.dispose();
    _searchController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _complete() async {
    final controller = ref.read(appSettingsProvider.notifier);
    if (ref.read(appSettingsProvider).lastSeenChangelogVersion == null) {
      await controller.setLastSeenChangelogVersion(
        ref.read(currentAppVersionProvider),
      );
    }
    await controller.setOnboardingCompleted(true);
  }

  void _next() {
    _pageController.animateToPage(
      1,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _back() {
    _pageController.animateToPage(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  String _locationMessage(AppLocalizations l, LocationFailureReason reason) =>
      switch (reason) {
        LocationFailureReason.servicesDisabled => l.locationServicesDisabled,
        LocationFailureReason.permissionDeniedForever =>
          l.locationPermissionPermanentlyDenied,
        LocationFailureReason.permissionDenied => l.locationPermissionDenied,
        LocationFailureReason.unavailable => l.locationUnavailable,
      };

  Future<void> _nearbyAt(double lat, double lng) async {
    final l = AppLocalizations.of(context)!;
    setState(() {
      _busy = true;
      _error = null;
      _pin = LatLng(lat, lng);
    });
    try {
      final zones = await ref
          .read(exploreRepositoryProvider)
          .nearby(lat, lng, radiusKm: 3.0, limit: 8);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _results = [
          for (final z in zones)
            _Option(
              branch: z.branch,
              nameEn: z.matchedArea.nameEn,
              nameNe: z.matchedArea.nameNe,
              lat: z.matchedArea.lat,
              lng: z.matchedArea.lng,
              distanceM: z.distanceM,
            ),
        ];
        if (_results.isEmpty) _error = l.onboardingNoNearby;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l.errorGeneric;
      });
    }
  }

  Future<void> _useGps() async {
    final l = AppLocalizations.of(context)!;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final pos = await ref.read(locationServiceProvider).getCurrentPosition();
      if (!mounted) return;
      _mapController.move(LatLng(pos.latitude, pos.longitude), 14);
      await _nearbyAt(pos.latitude, pos.longitude);
    } on LocationFailure catch (failure) {
      if (!mounted) return;
      final message = _locationMessage(l, failure.reason);
      setState(() {
        _busy = false;
        _error = message;
      });
      if (failure.reason == LocationFailureReason.servicesDisabled ||
          failure.reason == LocationFailureReason.permissionDeniedForever) {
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
        _error = l.errorGeneric;
      });
    }
  }

  Future<void> _search() async {
    final q = _searchController.text.trim();
    if (q.isEmpty) return;
    final l = AppLocalizations.of(context)!;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final areas = await ref.read(exploreRepositoryProvider).searchAreas(q);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _results = [
          for (final a in areas)
            _Option(
              branch: a.branch,
              nameEn: a.nameEn,
              nameNe: a.nameNe,
              lat: a.lat,
              lng: a.lng,
            ),
        ];
        if (_results.isEmpty) _error = l.noResults;
        final first = _results.where((o) => o.lat != null).firstOrNull;
        if (first != null) {
          _pin = LatLng(first.lat!, first.lng!);
          _mapController.move(_pin!, 13);
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l.errorGeneric;
      });
    }
  }

  void _toggle(_Option o) {
    setState(() {
      if (_selected.containsKey(o.key)) {
        _selected.remove(o.key);
      } else {
        _selected[o.key] = o;
      }
    });
  }

  Future<void> _save() async {
    if (_selected.isEmpty) return;
    setState(() => _busy = true);
    try {
      final repo = ref.read(homeRepositoryProvider);
      for (final o in _selected.values) {
        await repo.saveLocation(
          SavedLocation(
            branch: o.branch,
            areaName: o.displayName,
            nameNe: o.nameNe,
            lat: o.lat,
            lng: o.lng,
          ),
        );
      }
      ref.invalidate(savedLocationsProvider);
      ref.invalidate(homeSchedulesProvider);
      if (!mounted) return;
      await _complete();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = AppLocalizations.of(context)!.errorGeneric;
      });
    }
  }

  String _distance(double d) => d < 1000
      ? '${d.toStringAsFixed(0)} m'
      : '${(d / 1000).toStringAsFixed(1)} km';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final settings = ref.watch(appSettingsProvider);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l.onboardingStepOf(_step + 1, 2),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ChoiceChip(
                    label: const Text('EN'),
                    visualDensity: VisualDensity.compact,
                    selected: settings.locale.languageCode == 'en',
                    onSelected: (_) => ref
                        .read(appSettingsProvider.notifier)
                        .setLocale(const Locale('en')),
                  ),
                  const SizedBox(width: 4),
                  ChoiceChip(
                    label: const Text('ने'),
                    visualDensity: VisualDensity.compact,
                    selected: settings.locale.languageCode == 'ne',
                    onSelected: (_) => ref
                        .read(appSettingsProvider.notifier)
                        .setLocale(const Locale('ne')),
                  ),
                  TextButton(
                    onPressed: _busy ? null : _complete,
                    child: Text(l.onboardingSkip),
                  ),
                ],
              ),
            ),
            ExcludeSemantics(
              child: LinearProgressIndicator(
                value: (_step + 1) / 2,
                minHeight: 4,
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => _step = i),
                children: [_welcome(l), _locationStep(l)],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _welcome(AppLocalizations l) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    Widget bullet(IconData icon, String text) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20, color: scheme.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
            child: Column(
              children: [
                const PaniBrandMark(size: 72, borderRadius: 16),
                const SizedBox(height: 16),
                Text(
                  l.appTitle,
                  style: theme.textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  l.onboardingSubtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(l.onboardingWelcome, style: theme.textTheme.titleMedium),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              bullet(Icons.schedule, l.onboardingFeatureSchedules),
              const Divider(indent: 66),
              bullet(Icons.groups_outlined, l.onboardingFeatureReports),
              const Divider(indent: 66),
              bullet(
                Icons.notification_important_outlined,
                l.onboardingFeatureNotices,
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        FilledButton.icon(
          onPressed: _next,
          icon: const Icon(Icons.location_on_outlined),
          label: Text(l.onboardingChooseArea),
        ),
      ],
    );
  }

  Widget _locationStep(AppLocalizations l) {
    final theme = Theme.of(context);
    final markers = <Marker>[
      if (_pin != null)
        Marker(
          point: _pin!,
          width: 40,
          height: 40,
          child: Icon(
            Icons.location_pin,
            color: theme.colorScheme.primary,
            size: 40,
          ),
        ),
      for (final o in _results)
        if (o.lat != null && o.lng != null)
          Marker(
            point: LatLng(o.lat!, o.lng!),
            width: 32,
            height: 32,
            child: GestureDetector(
              onTap: () => _toggle(o),
              child: Semantics(
                button: true,
                label: o.displayName,
                child: Icon(
                  _selected.containsKey(o.key)
                      ? Icons.location_on
                      : Icons.circle_outlined,
                  color: _selected.containsKey(o.key)
                      ? theme.colorScheme.tertiary
                      : theme.colorScheme.secondary,
                  size: 32,
                ),
              ),
            ),
          ),
    ];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Row(
            children: [
              IconButton(
                onPressed: _back,
                tooltip: l.onboardingBack,
                icon: const Icon(Icons.arrow_back),
              ),
              Expanded(
                child: Text(
                  l.onboardingStepLocation,
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton.tonalIcon(
                onPressed: _busy ? null : _useGps,
                icon: const Icon(Icons.my_location),
                label: Text(l.onboardingUseGps),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  labelText: l.searchHint,
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_searchController.text.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () => setState(_searchController.clear),
                        ),
                      IconButton(
                        icon: const Icon(Icons.search),
                        onPressed: _busy ? null : _search,
                        tooltip: l.search,
                      ),
                    ],
                  ),
                  border: const OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _search(),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: (MediaQuery.of(context).size.height * 0.26).clamp(
                  150.0,
                  240.0,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: const LatLng(27.7172, 85.3240),
                      initialZoom: 12.5,
                      onTap: (_, point) =>
                          _nearbyAt(point.latitude, point.longitude),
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
              const SizedBox(height: 4),
              Text(
                l.onboardingMapHint,
                style: theme.textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              if (_busy)
                const Padding(
                  padding: EdgeInsets.all(8),
                  child: Center(child: CircularProgressIndicator()),
                ),
              if (_error != null)
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: theme.colorScheme.onErrorContainer,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _error!,
                          style: TextStyle(
                            color: theme.colorScheme.onErrorContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (_selected.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  l.onboardingSelectedCount(_selected.length),
                  style: theme.textTheme.labelLarge,
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final o in _selected.values)
                      InputChip(
                        label: Text(o.displayName),
                        onDeleted: () => _toggle(o),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: _results.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      l.onboardingSelectAreaHint,
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView(
                  children: [
                    for (final o in _results)
                      CheckboxListTile(
                        value: _selected.containsKey(o.key),
                        onChanged: (_) => _toggle(o),
                        title: Text(o.displayName),
                        subtitle: Text(
                          [
                            o.branch,
                            if (o.nameNe.isNotEmpty &&
                                o.nameNe != o.displayName)
                              o.nameNe,
                            if (o.distanceM != null) _distance(o.distanceM!),
                          ].join(' · '),
                        ),
                      ),
                  ],
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_results.isNotEmpty && _selected.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    l.onboardingSelectAreaHint,
                    style: theme.textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: (_busy || _selected.isEmpty) ? null : _save,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    _selected.isEmpty
                        ? l.onboardingSaveContinue
                        : l.onboardingSaveAreas(_selected.length),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
