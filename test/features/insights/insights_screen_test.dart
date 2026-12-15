import 'package:flutter_localizations/flutter_localizations.dart' as fl;
import 'package:cupertino_ui/cupertino_ui.dart' as cui;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pani_aayo/core/network/api_models.dart';
import 'package:pani_aayo/features/explore/data/explore_repository.dart'
    show branchesProvider;
import 'package:pani_aayo/features/home/data/home_repository.dart'
    show savedLocationsProvider;
import 'package:pani_aayo/features/home/domain/saved_location.dart';
import 'package:pani_aayo/features/insights/data/insights_repository.dart';
import 'package:pani_aayo/features/insights/presentation/insights_screen.dart';
import 'package:pani_aayo/features/notices/data/notices_repository.dart'
    show CachedResult;
import 'package:pani_aayo/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('shows Branches, My Area and Changes segments', (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    tester.view.physicalSize = const Size(400, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    const branch = BranchReliability(
      branch: 'Thimi',
      schedulesCount: 12,
      totalRows: 340,
      avgSupplyDaysPerMonth: 8.5,
      avgIntervalDays: 3.5,
      drySeasonAvgDays: 4.0,
      monsoonAvgDays: 3.0,
    );
    const history = AreaHistory(
      branch: 'Thimi',
      query: 'Bode',
      history: [
        HistoryPoint(
          bsYear: 2082,
          bsMonth: 'Poush',
          rowsCount: 3,
          avgIntervalDays: 3.0,
        ),
      ],
      crowd: CrowdRatio(
        waterFlowing: 8,
        dryTap: 2,
        total: 10,
        waterFlowingRatio: 0.8,
      ),
    );
    const diff = ScheduleDiff(
      branch: 'Thimi',
      latest: ScheduleSummary(
        scheduleId: 9,
        title: 'Poush schedule',
        bsYear: 2082,
        bsMonth: 'Poush',
      ),
      previous: ScheduleSummary(
        scheduleId: 8,
        title: 'Mangsir schedule',
        bsYear: 2082,
        bsMonth: 'Mangsir',
      ),
      addedAreas: ['New Area'],
      removedAreas: ['Old Area'],
      changedRows: [
        ChangedRow(
          zone: 'Z1',
          areas: 'Bode',
          before: RowChange(days: [1], timeRaw: '5-8 AM'),
          after: RowChange(days: [5], timeRaw: '6-9 AM'),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          branchReliabilityProvider.overrideWith(
            (ref) async => const CachedResult(items: [branch]),
          ),
          areaHistoryProvider.overrideWith(
            (ref, key) async => const CachedResult(items: history),
          ),
          scheduleDiffProvider.overrideWith(
            (ref, branch) async => const CachedResult(items: diff),
          ),
          savedLocationsProvider.overrideWith(
            (ref) async => const [
              SavedLocation(id: 1, branch: 'Thimi', areaName: 'Bode'),
            ],
          ),
          branchesProvider.overrideWith(
            (ref) async => const [BranchInfo(branch: 'Thimi', rowCount: 10)],
          ),
        ],
        child: MaterialApp(
          home: const InsightsScreen(),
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

    expect(find.text('Thimi'), findsWidgets);
    expect(find.textContaining('supply days/month'), findsOneWidget);
    expect(find.text('Dry season'), findsOneWidget);
    expect(find.text('Monsoon'), findsOneWidget);

    await tester.tap(find.text('My Area'));
    await tester.pumpAndSettle();
    expect(find.textContaining('80% of reports'), findsOneWidget);
    expect(find.text('Poush 2082'), findsOneWidget);

    await tester.tap(find.text('Changes'));
    await tester.pumpAndSettle();
    expect(find.text('New Area'), findsOneWidget);
    expect(find.text('Old Area'), findsOneWidget);
    expect(find.textContaining('5-8 AM'), findsOneWidget);
  });

  testWidgets('branches empty state renders', (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          branchReliabilityProvider.overrideWith(
            (ref) async =>
                const CachedResult<List<BranchReliability>>(items: []),
          ),
          savedLocationsProvider.overrideWith(
            (ref) async => const <SavedLocation>[],
          ),
          branchesProvider.overrideWith((ref) async => const <BranchInfo>[]),
        ],
        child: MaterialApp(
          home: const InsightsScreen(),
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
    expect(find.text('No results found.'), findsOneWidget);
  });
}
