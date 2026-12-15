import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ne.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ne'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Pani Aayo!'**
  String get appTitle;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'My Water'**
  String get tabHome;

  /// No description provided for @tabExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get tabExplore;

  /// No description provided for @tabNotices.
  ///
  /// In en, this message translates to:
  /// **'Notices'**
  String get tabNotices;

  /// No description provided for @tabSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'My Water'**
  String get homeTitle;

  /// No description provided for @exploreTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get exploreTitle;

  /// No description provided for @noticesTitle.
  ///
  /// In en, this message translates to:
  /// **'Notices & Helplines'**
  String get noticesTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Alerts & Settings'**
  String get settingsTitle;

  /// No description provided for @citizenNotices.
  ///
  /// In en, this message translates to:
  /// **'Citizen Notices'**
  String get citizenNotices;

  /// No description provided for @helplinesAndTankers.
  ///
  /// In en, this message translates to:
  /// **'Helplines & Tankers'**
  String get helplinesAndTankers;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @offlineCached.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline — showing saved data.'**
  String get offlineCached;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get errorGeneric;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @noSavedAreas.
  ///
  /// In en, this message translates to:
  /// **'No saved areas yet.'**
  String get noSavedAreas;

  /// No description provided for @noSavedAreasHint.
  ///
  /// In en, this message translates to:
  /// **'Save an area in Explore to track its water times here.'**
  String get noSavedAreasHint;

  /// No description provided for @exploreCta.
  ///
  /// In en, this message translates to:
  /// **'Explore areas'**
  String get exploreCta;

  /// No description provided for @savedAreas.
  ///
  /// In en, this message translates to:
  /// **'Saved areas'**
  String get savedAreas;

  /// No description provided for @nextWater.
  ///
  /// In en, this message translates to:
  /// **'Next water'**
  String get nextWater;

  /// No description provided for @noUpcomingWindow.
  ///
  /// In en, this message translates to:
  /// **'No upcoming supply window found.'**
  String get noUpcomingWindow;

  /// No description provided for @reportWaterFlowing.
  ///
  /// In en, this message translates to:
  /// **'Water flowing'**
  String get reportWaterFlowing;

  /// No description provided for @reportDryTap.
  ///
  /// In en, this message translates to:
  /// **'Dry tap'**
  String get reportDryTap;

  /// No description provided for @reportSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Thanks! Your tap report was recorded.'**
  String get reportSubmitted;

  /// No description provided for @reportQueued.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline — report queued to sync.'**
  String get reportQueued;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search areas (English or नेपाली)…'**
  String get searchHint;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get useMyLocation;

  /// No description provided for @locationServicesDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location is turned off. Turn on device location and try again.'**
  String get locationServicesDisabled;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied.'**
  String get locationPermissionDenied;

  /// No description provided for @locationPermissionPermanentlyDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission is permanently denied. Enable it in Settings.'**
  String get locationPermissionPermanentlyDenied;

  /// No description provided for @locationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not get your location. Try again near a window or outdoors.'**
  String get locationUnavailable;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettings;

  /// No description provided for @nearbyResults.
  ///
  /// In en, this message translates to:
  /// **'Nearby'**
  String get nearbyResults;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results found.'**
  String get noResults;

  /// No description provided for @branches.
  ///
  /// In en, this message translates to:
  /// **'Branches'**
  String get branches;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @themeMode.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeMode;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @dynamicColor.
  ///
  /// In en, this message translates to:
  /// **'Material You dynamic color'**
  String get dynamicColor;

  /// No description provided for @calendarPrimary.
  ///
  /// In en, this message translates to:
  /// **'Primary calendar'**
  String get calendarPrimary;

  /// No description provided for @calendarsBs.
  ///
  /// In en, this message translates to:
  /// **'BS first (वि.सं.)'**
  String get calendarsBs;

  /// No description provided for @calendarsAd.
  ///
  /// In en, this message translates to:
  /// **'AD first (ई.सं.)'**
  String get calendarsAd;

  /// No description provided for @devanagariDigits.
  ///
  /// In en, this message translates to:
  /// **'Devanagari numerals (०-९)'**
  String get devanagariDigits;

  /// No description provided for @alertLeadTime.
  ///
  /// In en, this message translates to:
  /// **'Alert lead time'**
  String get alertLeadTime;

  /// No description provided for @leadMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes before'**
  String leadMinutes(int minutes);

  /// No description provided for @apiBaseUrl.
  ///
  /// In en, this message translates to:
  /// **'API base URL (debug)'**
  String get apiBaseUrl;

  /// No description provided for @apiBaseUrlHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty for default'**
  String get apiBaseUrlHint;

  /// No description provided for @developer.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get developer;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @waterFlowingNow.
  ///
  /// In en, this message translates to:
  /// **'Water flowing now'**
  String get waterFlowingNow;

  /// No description provided for @dryTapNow.
  ///
  /// In en, this message translates to:
  /// **'Dry tap reported'**
  String get dryTapNow;

  /// No description provided for @scheduleDetail.
  ///
  /// In en, this message translates to:
  /// **'Schedule detail'**
  String get scheduleDetail;

  /// No description provided for @areaDetail.
  ///
  /// In en, this message translates to:
  /// **'Area schedule'**
  String get areaDetail;

  /// No description provided for @noticeDetail.
  ///
  /// In en, this message translates to:
  /// **'Notice'**
  String get noticeDetail;

  /// No description provided for @noNotices.
  ///
  /// In en, this message translates to:
  /// **'No citizen notices yet.'**
  String get noNotices;

  /// No description provided for @noHelplines.
  ///
  /// In en, this message translates to:
  /// **'No helpline contacts found.'**
  String get noHelplines;

  /// No description provided for @tankerNotices.
  ///
  /// In en, this message translates to:
  /// **'Tanker services'**
  String get tankerNotices;

  /// No description provided for @disruptionNotices.
  ///
  /// In en, this message translates to:
  /// **'Supply disruptions'**
  String get disruptionNotices;

  /// No description provided for @crowdReports.
  ///
  /// In en, this message translates to:
  /// **'{flowing} flowing · {dry} dry (6h)'**
  String crowdReports(int flowing, int dry);

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @saveArea.
  ///
  /// In en, this message translates to:
  /// **'Save area'**
  String get saveArea;

  /// No description provided for @onboardingWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Pani Aayo!'**
  String get onboardingWelcome;

  /// No description provided for @onboardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Know when water reaches your tap in Kathmandu Valley.'**
  String get onboardingSubtitle;

  /// No description provided for @onboardingFeatureSchedules.
  ///
  /// In en, this message translates to:
  /// **'KUKL schedules with BS & AD dates'**
  String get onboardingFeatureSchedules;

  /// No description provided for @onboardingFeatureReports.
  ///
  /// In en, this message translates to:
  /// **'Live crowd tap reports from neighbours'**
  String get onboardingFeatureReports;

  /// No description provided for @onboardingFeatureNotices.
  ///
  /// In en, this message translates to:
  /// **'Disruption notices and helplines'**
  String get onboardingFeatureNotices;

  /// No description provided for @onboardingChooseArea.
  ///
  /// In en, this message translates to:
  /// **'Choose my area'**
  String get onboardingChooseArea;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get onboardingSkip;

  /// No description provided for @onboardingBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get onboardingBack;

  /// No description provided for @onboardingStepLocation.
  ///
  /// In en, this message translates to:
  /// **'Choose your area'**
  String get onboardingStepLocation;

  /// No description provided for @onboardingUseGps.
  ///
  /// In en, this message translates to:
  /// **'Use my GPS location'**
  String get onboardingUseGps;

  /// No description provided for @onboardingMapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere on the map to find nearby KUKL areas'**
  String get onboardingMapHint;

  /// No description provided for @onboardingSelectAreaHint.
  ///
  /// In en, this message translates to:
  /// **'Search, tap the map, or use GPS — then select at least one area.'**
  String get onboardingSelectAreaHint;

  /// No description provided for @onboardingSaveContinue.
  ///
  /// In en, this message translates to:
  /// **'Save & continue'**
  String get onboardingSaveContinue;

  /// No description provided for @onboardingSaveAreas.
  ///
  /// In en, this message translates to:
  /// **'Save {count} areas & continue'**
  String onboardingSaveAreas(int count);

  /// No description provided for @onboardingSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String onboardingSelectedCount(int count);

  /// No description provided for @onboardingNoNearby.
  ///
  /// In en, this message translates to:
  /// **'No nearby KUKL areas found. Try searching or tapping another spot.'**
  String get onboardingNoNearby;

  /// No description provided for @onboardingStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String onboardingStepOf(int current, int total);

  /// No description provided for @removeArea.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeArea;

  /// No description provided for @countdownUntilWater.
  ///
  /// In en, this message translates to:
  /// **'{duration} until water'**
  String countdownUntilWater(String duration);

  /// No description provided for @countdownFlowingUntil.
  ///
  /// In en, this message translates to:
  /// **'Flowing now · ends in {duration}'**
  String countdownFlowingUntil(String duration);

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @offlineLastSynced.
  ///
  /// In en, this message translates to:
  /// **'Offline — showing saved data from {time}'**
  String offlineLastSynced(String time);

  /// No description provided for @reportsQueuedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} report(s) queued to sync'**
  String reportsQueuedCount(int count);

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @manageSavedAreas.
  ///
  /// In en, this message translates to:
  /// **'Manage saved areas'**
  String get manageSavedAreas;

  /// No description provided for @areaRemoved.
  ///
  /// In en, this message translates to:
  /// **'Area removed.'**
  String get areaRemoved;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @allBranches.
  ///
  /// In en, this message translates to:
  /// **'All branches'**
  String get allBranches;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get allCategories;

  /// No description provided for @relevantOnly.
  ///
  /// In en, this message translates to:
  /// **'Relevant only'**
  String get relevantOnly;

  /// No description provided for @waterReminders.
  ///
  /// In en, this message translates to:
  /// **'Water reminders'**
  String get waterReminders;

  /// No description provided for @waterRemindersHint.
  ///
  /// In en, this message translates to:
  /// **'Get a nudge before water reaches your tap.'**
  String get waterRemindersHint;

  /// No description provided for @reminder15Min.
  ///
  /// In en, this message translates to:
  /// **'15 min before'**
  String get reminder15Min;

  /// No description provided for @reminder1Hour.
  ///
  /// In en, this message translates to:
  /// **'1 hour before'**
  String get reminder1Hour;

  /// No description provided for @reminderEveningBefore.
  ///
  /// In en, this message translates to:
  /// **'Evening before (8 PM)'**
  String get reminderEveningBefore;

  /// No description provided for @waterReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Water soon in {area}'**
  String waterReminderTitle(String area);

  /// No description provided for @waterReminderBody.
  ///
  /// In en, this message translates to:
  /// **'{date} · {time}'**
  String waterReminderBody(String date, String time);

  /// No description provided for @openOriginalNotice.
  ///
  /// In en, this message translates to:
  /// **'Open original notice'**
  String get openOriginalNotice;

  /// No description provided for @couldNotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Could not open that link.'**
  String get couldNotOpenLink;

  /// No description provided for @couldNotCall.
  ///
  /// In en, this message translates to:
  /// **'Could not start the call.'**
  String get couldNotCall;

  /// No description provided for @tapMapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the map to search that spot'**
  String get tapMapHint;

  /// No description provided for @viewSchedule.
  ///
  /// In en, this message translates to:
  /// **'View schedule'**
  String get viewSchedule;

  /// No description provided for @alreadySaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get alreadySaved;

  /// No description provided for @saveToMyWater.
  ///
  /// In en, this message translates to:
  /// **'Save to My Water'**
  String get saveToMyWater;

  /// No description provided for @verificationStatus.
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String verificationStatus(String status);

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact;

  /// No description provided for @noSavedAreasManageHint.
  ///
  /// In en, this message translates to:
  /// **'Tap Manage to remove saved areas.'**
  String get noSavedAreasManageHint;

  /// No description provided for @lastSynced.
  ///
  /// In en, this message translates to:
  /// **'Last synced {time}'**
  String lastSynced(String time);

  /// No description provided for @tabInsights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get tabInsights;

  /// No description provided for @insightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reliability Insights'**
  String get insightsTitle;

  /// No description provided for @insightsBranches.
  ///
  /// In en, this message translates to:
  /// **'Branches'**
  String get insightsBranches;

  /// No description provided for @insightsMyArea.
  ///
  /// In en, this message translates to:
  /// **'My Area'**
  String get insightsMyArea;

  /// No description provided for @insightsChanges.
  ///
  /// In en, this message translates to:
  /// **'Changes'**
  String get insightsChanges;

  /// No description provided for @avgSupplyDaysMonth.
  ///
  /// In en, this message translates to:
  /// **'{v} supply days/month'**
  String avgSupplyDaysMonth(String v);

  /// No description provided for @avgIntervalDays.
  ///
  /// In en, this message translates to:
  /// **'Avg interval: {v} days'**
  String avgIntervalDays(Object v);

  /// No description provided for @drySeason.
  ///
  /// In en, this message translates to:
  /// **'Dry season'**
  String get drySeason;

  /// No description provided for @monsoon.
  ///
  /// In en, this message translates to:
  /// **'Monsoon'**
  String get monsoon;

  /// No description provided for @schedulesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} schedules · {rows} rows'**
  String schedulesCount(int count, int rows);

  /// No description provided for @insightsAreaHistoryFor.
  ///
  /// In en, this message translates to:
  /// **'History for {area}'**
  String insightsAreaHistoryFor(String area);

  /// No description provided for @crowdRatioFlowing.
  ///
  /// In en, this message translates to:
  /// **'{pct}% of reports: water flowing'**
  String crowdRatioFlowing(String pct);

  /// No description provided for @noCrowdReports.
  ///
  /// In en, this message translates to:
  /// **'No crowd reports yet for this area.'**
  String get noCrowdReports;

  /// No description provided for @historyIntervalDays.
  ///
  /// In en, this message translates to:
  /// **'Interval: {v} days'**
  String historyIntervalDays(String v);

  /// No description provided for @rowsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} rows'**
  String rowsCount(int count);

  /// No description provided for @insightsNoHistory.
  ///
  /// In en, this message translates to:
  /// **'No monthly history found for this area.'**
  String get insightsNoHistory;

  /// No description provided for @scheduleDiffFor.
  ///
  /// In en, this message translates to:
  /// **'Changes in {branch}'**
  String scheduleDiffFor(String branch);

  /// No description provided for @latestSchedule.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get latestSchedule;

  /// No description provided for @previousSchedule.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previousSchedule;

  /// No description provided for @addedAreas.
  ///
  /// In en, this message translates to:
  /// **'Added areas'**
  String get addedAreas;

  /// No description provided for @removedAreas.
  ///
  /// In en, this message translates to:
  /// **'Removed areas'**
  String get removedAreas;

  /// No description provided for @changedRows.
  ///
  /// In en, this message translates to:
  /// **'Changed rows'**
  String get changedRows;

  /// No description provided for @noScheduleChanges.
  ///
  /// In en, this message translates to:
  /// **'No schedule changes detected.'**
  String get noScheduleChanges;

  /// No description provided for @beforeAfter.
  ///
  /// In en, this message translates to:
  /// **'{before} → {after}'**
  String beforeAfter(Object after, Object before);

  /// No description provided for @pushAlertsSaved.
  ///
  /// In en, this message translates to:
  /// **'Push alerts (saved locations)'**
  String get pushAlertsSaved;

  /// No description provided for @pushSubscribeFor.
  ///
  /// In en, this message translates to:
  /// **'Push alerts for {area}'**
  String pushSubscribeFor(String area);

  /// No description provided for @pushStubModeNotice.
  ///
  /// In en, this message translates to:
  /// **'Firebase is not configured yet (google-services.json / GoogleService-Info.plist missing), so push alerts run in local-only mode. Local reminders keep working offline.'**
  String get pushStubModeNotice;

  /// No description provided for @subscriptionSubscribed.
  ///
  /// In en, this message translates to:
  /// **'Push alerts on for {area}.'**
  String subscriptionSubscribed(Object area);

  /// No description provided for @subscriptionUnsubscribed.
  ///
  /// In en, this message translates to:
  /// **'Push alerts off.'**
  String get subscriptionUnsubscribed;

  /// No description provided for @subscriptionRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many requests — try again in a minute.'**
  String get subscriptionRateLimited;

  /// No description provided for @widgetNoSchedule.
  ///
  /// In en, this message translates to:
  /// **'No upcoming water window'**
  String get widgetNoSchedule;

  /// No description provided for @widgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Next water'**
  String get widgetTitle;

  /// No description provided for @checkingArea.
  ///
  /// In en, this message translates to:
  /// **'Checking area…'**
  String get checkingArea;

  /// No description provided for @whatsNewTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s New'**
  String get whatsNewTitle;

  /// No description provided for @whatsNewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'See what\'s changed in this update.'**
  String get whatsNewSubtitle;

  /// No description provided for @whatsNewGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get whatsNewGotIt;

  /// No description provided for @changelogTitle.
  ///
  /// In en, this message translates to:
  /// **'Changelog'**
  String get changelogTitle;

  /// No description provided for @changelogCategoryFeature.
  ///
  /// In en, this message translates to:
  /// **'New feature'**
  String get changelogCategoryFeature;

  /// No description provided for @changelogCategoryImprovement.
  ///
  /// In en, this message translates to:
  /// **'Improvement'**
  String get changelogCategoryImprovement;

  /// No description provided for @changelogCategoryFix.
  ///
  /// In en, this message translates to:
  /// **'Bug fix'**
  String get changelogCategoryFix;

  /// No description provided for @aboutSection.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutSection;

  /// No description provided for @appVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String appVersionLabel(String version);

  /// No description provided for @debugPreviewWhatsNew.
  ///
  /// In en, this message translates to:
  /// **'Preview What\'s New'**
  String get debugPreviewWhatsNew;

  /// No description provided for @changelogEmpty.
  ///
  /// In en, this message translates to:
  /// **'No release notes yet.'**
  String get changelogEmpty;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ne'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ne':
      return AppLocalizationsNe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
