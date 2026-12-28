import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pani_aayo/app.dart';
import 'package:pani_aayo/core/network/api_models.dart';
import 'package:pani_aayo/core/storage/preferences_service.dart';
import 'package:pani_aayo/features/home/data/home_repository.dart'
    show HomeSchedulesResult, homeSchedulesProvider, savedLocationsProvider;
import 'package:pani_aayo/features/home/domain/saved_location.dart';
import 'package:pani_aayo/features/notices/data/notices_repository.dart'
    show CachedResult, helplinesProvider, noticesProvider;
import 'package:pani_aayo/features/explore/data/explore_repository.dart'
    show branchesProvider;
import 'package:pani_aayo/features/insights/data/insights_repository.dart'
    show branchReliabilityProvider;
import 'package:pani_aayo/features/settings/data/subscriptions_repository.dart'
    show alertSubscriptionsProvider;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('5 tabs render, switch, and settings toggles apply live', (
    tester,
  ) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    tester.view.physicalSize = const Size(400, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues({'onboarding_completed': true});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          savedLocationsProvider.overrideWith((ref) async => <SavedLocation>[]),
          homeSchedulesProvider.overrideWith(
            (ref) async => const HomeSchedulesResult(rows: []),
          ),
          noticesProvider.overrideWith(
            (ref) async => const CachedResult<List<KuklNotice>>(items: []),
          ),
          helplinesProvider.overrideWith(
            (ref, branch) async => const CachedResult<HelplineDirectory>(
              items: HelplineDirectory(),
            ),
          ),
          branchesProvider.overrideWith((ref) async => <BranchInfo>[]),
          branchReliabilityProvider.overrideWith(
            (ref) async =>
                const CachedResult<List<BranchReliability>>(items: []),
          ),
          alertSubscriptionsProvider.overrideWith(
            (ref) async => <AlertSubscription>[],
          ),
        ],
        child: const PaniAayoApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Tab 0: Today, empty state CTA visible.
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('No saved areas yet.'), findsOneWidget);
    expect(find.text('Explore areas'), findsOneWidget);

    // Tab 1: Map.
    await tester.tap(find.text('Map').last);
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsWidgets);

    // Tab 2: Notices.
    await tester.tap(find.text('Notices').last);
    await tester.pumpAndSettle();
    expect(find.text('Helplines'), findsOneWidget);

    // Tab 3: Stats.
    await tester.tap(find.text('Stats').last);
    await tester.pumpAndSettle();
    expect(find.text('Reliability Insights'), findsOneWidget);

    // Settings pushed from top App Bar gear icon.
    await tester.tap(find.byIcon(Icons.settings_outlined).first);
    await tester.pumpAndSettle();
    expect(find.text('Alerts & Settings'), findsOneWidget);

    // Language EN -> NE applies live.
    await tester.tap(find.text('नेपाली'));
    await tester.pumpAndSettle();
    expect(find.text('अलर्ट र सेटिङहरू'), findsOneWidget);
    expect(find.text('थिम'), findsOneWidget);

    // Dynamic color toggle and back to English.
    final tile = find.byType(SwitchListTile).first;
    await tester.tap(tile);
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Alerts & Settings'), findsOneWidget);
  });
}
