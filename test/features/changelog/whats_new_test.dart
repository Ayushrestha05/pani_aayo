import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart' as fl;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pani_aayo/app.dart';
import 'package:pani_aayo/core/network/api_models.dart';
import 'package:pani_aayo/core/storage/preferences_service.dart';
import 'package:pani_aayo/features/changelog/data/changelog_data.dart';
import 'package:pani_aayo/features/changelog/presentation/changelog_screen.dart';
import 'package:pani_aayo/features/changelog/presentation/whats_new_modal.dart';
import 'package:pani_aayo/features/explore/data/explore_repository.dart'
    show branchesProvider;
import 'package:pani_aayo/features/home/data/home_repository.dart'
    show HomeSchedulesResult, homeSchedulesProvider, savedLocationsProvider;
import 'package:pani_aayo/features/home/domain/saved_location.dart';
import 'package:pani_aayo/features/insights/data/insights_repository.dart'
    show branchReliabilityProvider;
import 'package:pani_aayo/features/notices/data/notices_repository.dart'
    show CachedResult, helplinesProvider, noticesProvider;
import 'package:pani_aayo/features/settings/data/subscriptions_repository.dart'
    show alertSubscriptionsProvider;
import 'package:pani_aayo/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> _pumpApp(
  WidgetTester tester, {
  required Map<String, Object> prefsValues,
  Size size = const Size(400, 800),
  String? currentVersionOverride,
}) async {
  GoogleFonts.config.allowRuntimeFetching = false;
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  SharedPreferences.setMockInitialValues(prefsValues);
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        if (currentVersionOverride != null)
          currentAppVersionProvider.overrideWith(
            (ref) => currentVersionOverride,
          ),
        savedLocationsProvider.overrideWith((ref) async => <SavedLocation>[]),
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
  return prefs;
}

void main() {
  testWidgets('fresh/unseeded: no modal, last_seen silently seeded', (
    tester,
  ) async {
    final prefs = await _pumpApp(
      tester,
      prefsValues: {'onboarding_completed': true},
    );
    expect(find.text('Got it'), findsNothing);
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byType(Dialog), findsNothing);
    expect(prefs.getString('last_seen_changelog_version'), '1.0.0');
  });

  testWidgets(
    'upgrade: modal opens as bottom sheet on mobile, Got it persists current version',
    (tester) async {
      final prefs = await _pumpApp(
        tester,
        prefsValues: {
          'onboarding_completed': true,
          'last_seen_changelog_version': '0.9.0',
        },
        currentVersionOverride: '1.0.0',
      );
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.text('Got it'), findsOneWidget);
      expect(find.textContaining('Pani Aayo! is here'), findsOneWidget);
      expect(find.text('KUKL schedules with BS & AD dates'), findsOneWidget);
      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();
      expect(find.text('Got it'), findsNothing);
      expect(prefs.getString('last_seen_changelog_version'), '1.0.0');
    },
  );

  testWidgets('wide viewport: dialog instead of bottom sheet', (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    tester.view.physicalSize = const Size(1024, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({'onboarding_completed': true});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            fl.GlobalWidgetsLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: FilledButton(
                  onPressed: () => showWhatsNewModal(
                    context,
                    releases: [ChangelogCatalog.releases.first],
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('Got it'), findsOneWidget);
  });

  testWidgets('settings About -> What\'s New opens full changelog screen', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      prefsValues: {
        'onboarding_completed': true,
        'last_seen_changelog_version': '1.0.0',
      },
      size: const Size(400, 2600),
    );
    await tester.tap(find.byIcon(Icons.settings_outlined).first);
    await tester.pumpAndSettle();
    expect(find.text('About'), findsOneWidget);
    expect(find.text('Version 1.0.0'), findsOneWidget);
    await tester.ensureVisible(find.text("What's New"));
    await tester.pumpAndSettle();
    await tester.tap(find.text("What's New"));
    await tester.pumpAndSettle();
    expect(find.byType(ChangelogScreen), findsOneWidget);
    expect(find.text('Changelog'), findsOneWidget);
    expect(find.text('v1.0.0'), findsOneWidget);
  });
}
