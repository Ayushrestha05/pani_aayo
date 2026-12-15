import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pani_aayo/app.dart';
import 'package:pani_aayo/core/location/location_service.dart';
import 'package:pani_aayo/core/network/api_models.dart';
import 'package:pani_aayo/core/storage/preferences_service.dart';
import 'package:pani_aayo/features/explore/data/explore_repository.dart';
import 'package:pani_aayo/features/home/data/home_repository.dart';
import 'package:pani_aayo/features/home/domain/saved_location.dart';
import 'package:pani_aayo/features/settings/data/subscriptions_repository.dart'
    show alertSubscriptionsProvider;
import 'package:pani_aayo/features/insights/data/insights_repository.dart'
    show branchReliabilityProvider;
import 'package:pani_aayo/features/notices/data/notices_repository.dart'
    show CachedResult, helplinesProvider, noticesProvider;
import 'package:shared_preferences/shared_preferences.dart';

const _baneshworArea = MatchedArea(
  id: 1,
  branch: 'Baneshwor',
  nameEn: 'Baneshwor',
  nameNe: 'बानेश्वर',
  lat: 27.6915,
  lng: 85.3370,
);

class _FakeLocationService extends LocationService {
  _FakeLocationService(this.position, {this.failure});
  final Position? position;
  final LocationFailure? failure;
  @override
  Future<Position> getCurrentPosition() async {
    if (failure != null) throw failure!;
    return position!;
  }

  @override
  Future<bool> openLocationSettings() async => true;
  @override
  Future<bool> openAppSettings() async => true;
}

class _FakeExplore implements ExploreRepository {
  String? lastQuery;
  double? lastRadiusKm;
  int? lastLimit;
  @override
  Future<List<AreaInfo>> searchAreas(String q, {String branch = ''}) async {
    lastQuery = q;
    return const [
      AreaInfo(
        id: 1,
        branch: 'Baneshwor',
        nameEn: 'Baneshwor',
        nameNe: 'बानेश्वर',
        lat: 27.6915,
        lng: 85.3370,
      ),
    ];
  }

  @override
  Future<List<NearbyZone>> nearby(
    double lat,
    double lng, {
    double radiusKm = 2.0,
    int limit = 5,
  }) async {
    lastRadiusKm = radiusKm;
    lastLimit = limit;
    return const [
      NearbyZone(
        branch: 'Baneshwor',
        distanceM: 420,
        matchedArea: _baneshworArea,
      ),
    ];
  }

  @override
  Future<List<BranchInfo>> branches() async => const [];
  @override
  Future<List<ScheduleRow>> schedulesForArea(
    String areaQuery, {
    String branch = '',
  }) async => const [];
}

class _FakeHome implements HomeRepository {
  final saved = <SavedLocation>[];
  @override
  Future<List<SavedLocation>> savedLocations() async => saved;
  @override
  Future<void> saveLocation(SavedLocation loc) async => saved.add(loc);
  @override
  Future<void> removeLocation(int id) async {}
  @override
  Future<List<ScheduleRow>> schedulesForArea(String areaQuery) async => [];
  @override
  Future<bool> reportTap({
    required String branch,
    required String area,
    String zone = '',
    required TapStatus status,
    String note = '',
  }) async => true;
  @override
  Future<int> syncPendingReports() async => 0;
  @override
  Future<int> pendingReportsCount() async => 0;
  @override
  Future<HomeSchedulesResult> schedulesForSavedLocations(
    List<SavedLocation> saved,
  ) async => const HomeSchedulesResult(rows: []);
}

Position _kathmanduPosition() => Position(
  longitude: 85.3240,
  latitude: 27.7172,
  timestamp: DateTime.now(),
  accuracy: 5,
  altitude: 0,
  altitudeAccuracy: 0,
  heading: 0,
  headingAccuracy: 0,
  speed: 0,
  speedAccuracy: 0,
);

Future<_FakeHome> _pump(
  WidgetTester tester, {
  LocationService? location,
  _FakeExplore? explore,
}) async {
  GoogleFonts.config.allowRuntimeFetching = false;
  tester.view.physicalSize = const Size(400, 2600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final home = _FakeHome();
  final exploreRepo = explore ?? _FakeExplore();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        locationServiceProvider.overrideWithValue(
          location ?? _FakeLocationService(_kathmanduPosition()),
        ),
        exploreRepositoryProvider.overrideWithValue(exploreRepo),
        homeRepositoryProvider.overrideWithValue(home),
        savedLocationsProvider.overrideWith((ref) async => home.saved),
        homeSchedulesProvider.overrideWith(
          (ref) async => const HomeSchedulesResult(rows: []),
        ),
        noticesProvider.overrideWith(
          (ref) async => const CachedResult<List<KuklNotice>>(items: []),
        ),
        helplinesProvider.overrideWith(
          (ref, branch) async =>
              const CachedResult<HelplineDirectory>(items: HelplineDirectory()),
        ),
        branchesProvider.overrideWith((ref) async => <BranchInfo>[]),
        branchReliabilityProvider.overrideWith(
          (ref) async => const CachedResult<List<BranchReliability>>(items: []),
        ),
        alertSubscriptionsProvider.overrideWith(
          (ref) async => <AlertSubscription>[],
        ),
      ],
      child: const PaniAayoApp(),
    ),
  );
  await tester.pumpAndSettle();
  return home;
}

Future<void> _toStep2(WidgetTester tester) async {
  await tester.tap(find.text('Choose my area'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('first launch redirects to onboarding without bottom nav', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('Welcome to Pani Aayo!'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('language toggle updates copy live', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('ने'));
    await tester.pumpAndSettle();
    expect(find.text('पानी आयोमा स्वागत छ!'), findsOneWidget);
    expect(find.text('Choose my area'), findsNothing);
  });

  testWidgets('GPS flow selects, saves and lands on My Water', (tester) async {
    final explore = _FakeExplore();
    final home = await _pump(tester, explore: explore);
    await _toStep2(tester);
    await tester.tap(find.text('Use my GPS location'));
    await tester.pumpAndSettle();
    expect(explore.lastRadiusKm, 3.0);
    expect(explore.lastLimit, 8);
    expect(find.text('Baneshwor'), findsWidgets);
    await tester.tap(find.byType(CheckboxListTile).first);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Save 1 areas'));
    await tester.pumpAndSettle();
    expect(home.saved, hasLength(1));
    expect(home.saved.single.areaName, 'Baneshwor');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('onboarding_completed'), isTrue);
    expect(find.text('My Water'), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('GPS failure shows error and text search still works', (
    tester,
  ) async {
    final explore = _FakeExplore();
    await _pump(
      tester,
      location: _FakeLocationService(
        null,
        failure: const LocationFailure(LocationFailureReason.permissionDenied),
      ),
      explore: explore,
    );
    await _toStep2(tester);
    await tester.tap(find.text('Use my GPS location'));
    await tester.pumpAndSettle();
    expect(find.text('Location permission denied.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Baneshwor');
    await tester.pump();
    await tester.tap(find.widgetWithIcon(IconButton, Icons.search).last);
    await tester.pumpAndSettle();
    expect(explore.lastQuery, 'Baneshwor');
    expect(find.text('Baneshwor'), findsWidgets);
  });

  testWidgets('text search flow saves and completes onboarding', (
    tester,
  ) async {
    final explore = _FakeExplore();
    final home = await _pump(tester, explore: explore);
    await _toStep2(tester);
    await tester.enterText(find.byType(TextField), 'Baneshwor');
    await tester.pump();
    await tester.tap(find.widgetWithIcon(IconButton, Icons.search).last);
    await tester.pumpAndSettle();
    expect(explore.lastQuery, 'Baneshwor');
    await tester.tap(find.byType(CheckboxListTile).first);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Save 1 areas'));
    await tester.pumpAndSettle();
    expect(home.saved, hasLength(1));
    expect(find.text('My Water'), findsWidgets);
  });

  testWidgets('skip marks onboarding completed and lands on My Water', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.text('Skip for now').first);
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('onboarding_completed'), isTrue);
    expect(prefs.getString('last_seen_changelog_version'), '1.0.0');
    expect(find.text('My Water'), findsWidgets);
  });
}
