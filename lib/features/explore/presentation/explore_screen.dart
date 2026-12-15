import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/network/api_models.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/explore_repository.dart';
import '../../home/data/home_repository.dart';
import '../../home/domain/saved_location.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});
  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final _controller = TextEditingController();
  List<AreaInfo> _areas = const [];
  List<NearbyZone> _nearby = const [];
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final q = _controller.text.trim();
    if (q.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final results = await ref.read(exploreRepositoryProvider).searchAreas(q);
      if (!mounted) return;
      setState(() {
        _areas = results;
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
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw _LocationFailure(l.locationServicesDisabled, openLocationSettings: true);
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        throw _LocationFailure(l.locationPermissionPermanentlyDenied, openAppSettings: true);
      }
      if (permission == LocationPermission.denied) {
        throw _LocationFailure(l.locationPermissionDenied);
      }
      Position pos;
      try {
        pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 20),
          ),
        );
      } on TimeoutException {
        final lastKnown = await Geolocator.getLastKnownPosition();
        if (lastKnown == null) {
          throw _LocationFailure(l.locationUnavailable);
        }
        pos = lastKnown;
      }
      final results = await ref
          .read(exploreRepositoryProvider)
          .nearby(pos.latitude, pos.longitude);
      if (!mounted) return;
      setState(() {
        _nearby = results;
        _busy = false;
      });
    } on _LocationFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = failure.message;
      });
      if (failure.openAppSettings || failure.openLocationSettings) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(failure.message),
            action: SnackBarAction(
              label: l.openSettings,
              onPressed: () {
                if (failure.openLocationSettings) {
                  Geolocator.openLocationSettings();
                } else {
                  Geolocator.openAppSettings();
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

  Future<void> _save(AreaInfo a) async {
    await ref
        .read(homeRepositoryProvider)
        .saveLocation(
          SavedLocation(
            branch: a.branch,
            areaName: a.nameEn.isNotEmpty ? a.nameEn : a.nameNe,
            nameNe: a.nameNe,
            lat: a.lat,
            lng: a.lng,
          ),
        );
    ref.invalidate(savedLocationsProvider);
    ref.invalidate(homeSchedulesProvider);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.saved)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final markers = <Marker>[
      for (final a in _areas)
        if (a.lat != null && a.lng != null)
          Marker(
            point: LatLng(a.lat!, a.lng!),
            width: 36,
            height: 36,
            child: const Icon(Icons.location_pin, color: Colors.red),
          ),
      for (final z in _nearby)
        if (z.matchedArea.lat != null && z.matchedArea.lng != null)
          Marker(
            point: LatLng(z.matchedArea.lat!, z.matchedArea.lng!),
            width: 36,
            height: 36,
            child: const Icon(Icons.my_location, color: Colors.blue),
          ),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l.exploreTitle)),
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
                options: MapOptions(
                  initialCenter: const LatLng(27.7172, 85.3240),
                  initialZoom: 12,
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
          if (_nearby.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              l.nearbyResults,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            ..._nearby.map(
              (z) => ListTile(
                title: Text(
                  z.matchedArea.nameEn.isNotEmpty
                      ? z.matchedArea.nameEn
                      : z.matchedArea.nameNe,
                ),
                subtitle: Text(
                  '${z.branch} · ${z.distanceM.toStringAsFixed(0)} m',
                ),
              ),
            ),
          ],
          if (_areas.isNotEmpty) ...[
            const SizedBox(height: 16),
            ..._areas.map(
              (a) => ListTile(
                title: Text(a.nameEn.isNotEmpty ? a.nameEn : a.nameNe),
                subtitle: Text('${a.branch} · ${a.nameNe}'),
                trailing: IconButton(
                  icon: const Icon(Icons.bookmark_add_outlined),
                  tooltip: l.saveArea,
                  onPressed: () => _save(a),
                ),
              ),
            ),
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

class _LocationFailure implements Exception {
  const _LocationFailure(
    this.message, {
    this.openAppSettings = false,
    this.openLocationSettings = false,
  });

  final String message;
  final bool openAppSettings;
  final bool openLocationSettings;
}

/// Detail sheet route target: schedules for a queried area.
class ExploreAreaScreen extends ConsumerWidget {
  const ExploreAreaScreen({super.key, required this.query});
  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l.areaDetail)),
      body: FutureBuilder(
        future: ref.read(exploreRepositoryProvider).searchAreas(query),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final areas = snapshot.data ?? const <AreaInfo>[];
          if (areas.isEmpty) {
            return Center(child: Text(l.noResults));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: areas
                .map(
                  (a) => ListTile(
                    title: Text(a.nameEn.isNotEmpty ? a.nameEn : a.nameNe),
                    subtitle: Text(a.branch),
                  ),
                )
                .toList(),
          );
        },
      ),
    );
  }
}
