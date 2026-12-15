// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Pani Aayo!';

  @override
  String get tabHome => 'My Water';

  @override
  String get tabExplore => 'Explore';

  @override
  String get tabNotices => 'Notices';

  @override
  String get tabSettings => 'Settings';

  @override
  String get homeTitle => 'My Water';

  @override
  String get exploreTitle => 'Explore';

  @override
  String get noticesTitle => 'Notices & Helplines';

  @override
  String get settingsTitle => 'Alerts & Settings';

  @override
  String get citizenNotices => 'Citizen Notices';

  @override
  String get helplinesAndTankers => 'Helplines & Tankers';

  @override
  String get loading => 'Loading…';

  @override
  String get offlineCached => 'You\'re offline — showing saved data.';

  @override
  String get errorGeneric => 'Something went wrong.';

  @override
  String get retry => 'Retry';

  @override
  String get noSavedAreas => 'No saved areas yet.';

  @override
  String get noSavedAreasHint =>
      'Save an area in Explore to track its water times here.';

  @override
  String get exploreCta => 'Explore areas';

  @override
  String get savedAreas => 'Saved areas';

  @override
  String get nextWater => 'Next water';

  @override
  String get noUpcomingWindow => 'No upcoming supply window found.';

  @override
  String get reportWaterFlowing => 'Water flowing';

  @override
  String get reportDryTap => 'Dry tap';

  @override
  String get reportSubmitted => 'Thanks! Your tap report was recorded.';

  @override
  String get reportQueued => 'You\'re offline — report queued to sync.';

  @override
  String get searchHint => 'Search areas (English or नेपाली)…';

  @override
  String get search => 'Search';

  @override
  String get useMyLocation => 'Use my location';

  @override
  String get locationServicesDisabled =>
      'Location is turned off. Turn on device location and try again.';

  @override
  String get locationPermissionDenied => 'Location permission denied.';

  @override
  String get locationPermissionPermanentlyDenied =>
      'Location permission is permanently denied. Enable it in Settings.';

  @override
  String get locationUnavailable =>
      'Could not get your location. Try again near a window or outdoors.';

  @override
  String get openSettings => 'Open Settings';

  @override
  String get nearbyResults => 'Nearby';

  @override
  String get noResults => 'No results found.';

  @override
  String get branches => 'Branches';

  @override
  String get language => 'Language';

  @override
  String get themeMode => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get dynamicColor => 'Material You dynamic color';

  @override
  String get calendarPrimary => 'Primary calendar';

  @override
  String get calendarsBs => 'BS first (वि.सं.)';

  @override
  String get calendarsAd => 'AD first (ई.सं.)';

  @override
  String get devanagariDigits => 'Devanagari numerals (०-९)';

  @override
  String get alertLeadTime => 'Alert lead time';

  @override
  String leadMinutes(int minutes) {
    return '$minutes minutes before';
  }

  @override
  String get apiBaseUrl => 'API base URL (debug)';

  @override
  String get apiBaseUrlHint => 'Leave empty for default';

  @override
  String get developer => 'Developer';

  @override
  String get call => 'Call';

  @override
  String get waterFlowingNow => 'Water flowing now';

  @override
  String get dryTapNow => 'Dry tap reported';

  @override
  String get scheduleDetail => 'Schedule detail';

  @override
  String get areaDetail => 'Area schedule';

  @override
  String get noticeDetail => 'Notice';

  @override
  String get noNotices => 'No citizen notices yet.';

  @override
  String get noHelplines => 'No helpline contacts found.';

  @override
  String get tankerNotices => 'Tanker services';

  @override
  String get disruptionNotices => 'Supply disruptions';

  @override
  String crowdReports(int flowing, int dry) {
    return '$flowing flowing · $dry dry (6h)';
  }

  @override
  String get saved => 'Saved';

  @override
  String get saveArea => 'Save area';

  @override
  String get onboardingWelcome => 'Welcome to Pani Aayo!';

  @override
  String get onboardingSubtitle =>
      'Know when water reaches your tap in Kathmandu Valley.';

  @override
  String get onboardingFeatureSchedules => 'KUKL schedules with BS & AD dates';

  @override
  String get onboardingFeatureReports =>
      'Live crowd tap reports from neighbours';

  @override
  String get onboardingFeatureNotices => 'Disruption notices and helplines';

  @override
  String get onboardingChooseArea => 'Choose my area';

  @override
  String get onboardingSkip => 'Skip for now';

  @override
  String get onboardingBack => 'Back';

  @override
  String get onboardingStepLocation => 'Choose your area';

  @override
  String get onboardingUseGps => 'Use my GPS location';

  @override
  String get onboardingMapHint =>
      'Tap anywhere on the map to find nearby KUKL areas';

  @override
  String get onboardingSelectAreaHint =>
      'Search, tap the map, or use GPS — then select at least one area.';

  @override
  String get onboardingSaveContinue => 'Save & continue';

  @override
  String onboardingSaveAreas(int count) {
    return 'Save $count areas & continue';
  }

  @override
  String onboardingSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get onboardingNoNearby =>
      'No nearby KUKL areas found. Try searching or tapping another spot.';

  @override
  String onboardingStepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get removeArea => 'Remove';

  @override
  String countdownUntilWater(String duration) {
    return '$duration until water';
  }

  @override
  String countdownFlowingUntil(String duration) {
    return 'Flowing now · ends in $duration';
  }

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String offlineLastSynced(String time) {
    return 'Offline — showing saved data from $time';
  }

  @override
  String reportsQueuedCount(int count) {
    return '$count report(s) queued to sync';
  }

  @override
  String get syncNow => 'Sync now';

  @override
  String get manageSavedAreas => 'Manage saved areas';

  @override
  String get areaRemoved => 'Area removed.';

  @override
  String get undo => 'Undo';

  @override
  String get allBranches => 'All branches';

  @override
  String get allCategories => 'All categories';

  @override
  String get relevantOnly => 'Relevant only';

  @override
  String get waterReminders => 'Water reminders';

  @override
  String get waterRemindersHint => 'Get a nudge before water reaches your tap.';

  @override
  String get reminder15Min => '15 min before';

  @override
  String get reminder1Hour => '1 hour before';

  @override
  String get reminderEveningBefore => 'Evening before (8 PM)';

  @override
  String waterReminderTitle(String area) {
    return 'Water soon in $area';
  }

  @override
  String waterReminderBody(String date, String time) {
    return '$date · $time';
  }

  @override
  String get openOriginalNotice => 'Open original notice';

  @override
  String get couldNotOpenLink => 'Could not open that link.';

  @override
  String get couldNotCall => 'Could not start the call.';

  @override
  String get tapMapHint => 'Tap the map to search that spot';

  @override
  String get viewSchedule => 'View schedule';

  @override
  String get alreadySaved => 'Saved';

  @override
  String get saveToMyWater => 'Save to My Water';

  @override
  String verificationStatus(String status) {
    return 'Status: $status';
  }

  @override
  String get contact => 'Contact';

  @override
  String get noSavedAreasManageHint => 'Tap Manage to remove saved areas.';

  @override
  String lastSynced(String time) {
    return 'Last synced $time';
  }

  @override
  String get tabInsights => 'Insights';

  @override
  String get insightsTitle => 'Reliability Insights';

  @override
  String get insightsBranches => 'Branches';

  @override
  String get insightsMyArea => 'My Area';

  @override
  String get insightsChanges => 'Changes';

  @override
  String avgSupplyDaysMonth(String v) {
    return '$v supply days/month';
  }

  @override
  String avgIntervalDays(Object v) {
    return 'Avg interval: $v days';
  }

  @override
  String get drySeason => 'Dry season';

  @override
  String get monsoon => 'Monsoon';

  @override
  String schedulesCount(int count, int rows) {
    return '$count schedules · $rows rows';
  }

  @override
  String insightsAreaHistoryFor(String area) {
    return 'History for $area';
  }

  @override
  String crowdRatioFlowing(String pct) {
    return '$pct% of reports: water flowing';
  }

  @override
  String get noCrowdReports => 'No crowd reports yet for this area.';

  @override
  String historyIntervalDays(String v) {
    return 'Interval: $v days';
  }

  @override
  String rowsCount(int count) {
    return '$count rows';
  }

  @override
  String get insightsNoHistory => 'No monthly history found for this area.';

  @override
  String scheduleDiffFor(String branch) {
    return 'Changes in $branch';
  }

  @override
  String get latestSchedule => 'Latest';

  @override
  String get previousSchedule => 'Previous';

  @override
  String get addedAreas => 'Added areas';

  @override
  String get removedAreas => 'Removed areas';

  @override
  String get changedRows => 'Changed rows';

  @override
  String get noScheduleChanges => 'No schedule changes detected.';

  @override
  String beforeAfter(Object after, Object before) {
    return '$before → $after';
  }

  @override
  String get pushAlertsSaved => 'Push alerts (saved locations)';

  @override
  String pushSubscribeFor(String area) {
    return 'Push alerts for $area';
  }

  @override
  String get pushStubModeNotice =>
      'Firebase is not configured yet (google-services.json / GoogleService-Info.plist missing), so push alerts run in local-only mode. Local reminders keep working offline.';

  @override
  String subscriptionSubscribed(Object area) {
    return 'Push alerts on for $area.';
  }

  @override
  String get subscriptionUnsubscribed => 'Push alerts off.';

  @override
  String get subscriptionRateLimited =>
      'Too many requests — try again in a minute.';

  @override
  String get widgetNoSchedule => 'No upcoming water window';

  @override
  String get widgetTitle => 'Next water';

  @override
  String get checkingArea => 'Checking area…';

  @override
  String get whatsNewTitle => 'What\'s New';

  @override
  String get whatsNewSubtitle => 'See what\'s changed in this update.';

  @override
  String get whatsNewGotIt => 'Got it';

  @override
  String get changelogTitle => 'Changelog';

  @override
  String get changelogCategoryFeature => 'New feature';

  @override
  String get changelogCategoryImprovement => 'Improvement';

  @override
  String get changelogCategoryFix => 'Bug fix';

  @override
  String get aboutSection => 'About';

  @override
  String appVersionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get debugPreviewWhatsNew => 'Preview What\'s New';

  @override
  String get changelogEmpty => 'No release notes yet.';
}
