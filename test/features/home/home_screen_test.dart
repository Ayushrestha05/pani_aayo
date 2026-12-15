import 'package:flutter_localizations/flutter_localizations.dart' as fl;
import 'package:cupertino_ui/cupertino_ui.dart' as cui;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pani_aayo/core/network/api_models.dart';
import 'package:pani_aayo/core/storage/preferences_service.dart';
import 'package:pani_aayo/features/home/data/home_repository.dart';
import 'package:pani_aayo/features/home/domain/saved_location.dart';
import 'package:pani_aayo/features/home/presentation/home_screen.dart';
import 'package:pani_aayo/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeHome implements HomeRepository {
  final saved = <SavedLocation>[
    const SavedLocation(id: 1, branch: 'Thimi', areaName: 'Bode'),
  ];
  final removed = <int>[];

  @override
  Future<List<SavedLocation>> savedLocations() async => saved;
  @override
  Future<void> saveLocation(SavedLocation loc) async => saved.add(loc);
  @override
  Future<void> removeLocation(int id) async {
    removed.add(id);
    saved.removeWhere((s) => s.id == id);
  }

  @override
  Future<List<ScheduleRow>> schedulesForArea(String areaQuery) async => [];
  @override
  Future<HomeSchedulesResult> schedulesForSavedLocations(
    List<SavedLocation> s,
  ) async => const HomeSchedulesResult(rows: []);
  @override
  Future<int> pendingReportsCount() async => 0;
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
}

void main() {
  testWidgets('countdown hero, 1-tap buttons, banners, saved removal', (
    tester,
  ) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    tester.view.physicalSize = const Size(400, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues({'onboarding_completed': true});
    final prefs = await SharedPreferences.getInstance();

    final now = DateTime.now();
    final start = now.add(const Duration(hours: 2));
    String two(int v) => v.toString().padLeft(2, '0');
    final adDate = '${start.year}-${two(start.month)}-${two(start.day)}';
    final row = ScheduleRow(
      rowId: 42,
      scheduleId: 7,
      branch: 'Thimi',
      bsMonth: 'Poush',
      zone: 'Z1',
      areas: 'Bode',
      timeRaw: '5-8 AM',
      upcomingWindows: [
        SupplyWindow(
          bsDate: '2082-09-24',
          adDate: adDate,
          weekday: 'Tuesday',
          startAt: '${two(start.hour)}:${two(start.minute)}',
          endAt: '${two(start.hour + 3 > 23 ? 23 : start.hour + 3)}:00',
        ),
      ],
      crowdReports6h: const CrowdSummary(waterFlowing: 3, dryTap: 1),
    );
    final repo = _FakeHome();
    final result = HomeSchedulesResult(
      rows: [row],
      isOffline: true,
      lastSyncedAt: DateTime(2025, 12, 9, 6, 30),
      pendingReportsCount: 2,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          homeRepositoryProvider.overrideWithValue(repo),
          savedLocationsProvider.overrideWith((ref) async => repo.saved),
          homeSchedulesProvider.overrideWith((ref) async => result),
        ],
        child: MaterialApp(
          home: const HomeScreen(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            fl.GlobalWidgetsLocalizations.delegate,
            cui.GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Hero countdown + inline 1-tap reports (hero + saved card).
    expect(find.textContaining('until water'), findsOneWidget);
    expect(find.text('Water flowing'), findsWidgets);
    expect(find.text('Dry tap'), findsWidgets);
    // Offline + queued banners.
    expect(
      find.textContaining('Offline — showing saved data from'),
      findsOneWidget,
    );
    expect(find.textContaining('2 report(s) queued'), findsOneWidget);
    expect(find.text('Sync now'), findsOneWidget);

    // Manage sheet -> remove saved area.
    await tester.tap(find.text('Manage saved areas'));
    await tester.pumpAndSettle();
    expect(find.text('Bode'), findsWidgets);
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(repo.removed, [1]);
    expect(find.textContaining('Area removed.'), findsOneWidget);
  });
}
