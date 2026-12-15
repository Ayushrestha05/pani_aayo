// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Nepali (`ne`).
class AppLocalizationsNe extends AppLocalizations {
  AppLocalizationsNe([String locale = 'ne']) : super(locale);

  @override
  String get appTitle => 'पानी आयो!';

  @override
  String get tabHome => 'मेरो पानी';

  @override
  String get tabExplore => 'खोज्नुहोस्';

  @override
  String get tabNotices => 'सूचनाहरू';

  @override
  String get tabSettings => 'सेटिङहरू';

  @override
  String get homeTitle => 'मेरो पानी';

  @override
  String get exploreTitle => 'खोज्नुहोस्';

  @override
  String get noticesTitle => 'सूचना र हेल्पलाइन';

  @override
  String get settingsTitle => 'अलर्ट र सेटिङहरू';

  @override
  String get citizenNotices => 'नागरिक सूचनाहरू';

  @override
  String get helplinesAndTankers => 'हेल्पलाइन र ट्यांकर';

  @override
  String get loading => 'लोड हुँदैछ…';

  @override
  String get offlineCached =>
      'तपाईं अफलाइन हुनुहुन्छ — सेभ गरिएको डेटा देखाइँदैछ।';

  @override
  String get errorGeneric => 'केही गलत भयो।';

  @override
  String get retry => 'फेरि प्रयास गर्नुहोस्';

  @override
  String get noSavedAreas => 'अहिलेसम्म कुनै क्षेत्र सेभ गरिएको छैन।';

  @override
  String get noSavedAreasHint =>
      'यहाँ पानीको समय ट्र्याक गर्न Explore मा क्षेत्र सेभ गर्नुहोस्।';

  @override
  String get exploreCta => 'क्षेत्रहरू खोज्नुहोस्';

  @override
  String get savedAreas => 'सेभ गरिएका क्षेत्रहरू';

  @override
  String get nextWater => 'अर्को पानी';

  @override
  String get noUpcomingWindow => 'आगामी पानी आपूर्ति समय भेटिएन।';

  @override
  String get reportWaterFlowing => 'पानी आएको छ';

  @override
  String get reportDryTap => 'पानी आएन';

  @override
  String get reportSubmitted => 'धन्यवाद! तपाईंको रिपोर्ट रेकर्ड भयो।';

  @override
  String get reportQueued =>
      'तपाईं अफलाइन हुनुहुन्छ — रिपोर्ट सिङ्कका लागि क्युमा राखियो।';

  @override
  String get searchHint => 'क्षेत्र खोज्नुहोस् (English वा नेपाली)…';

  @override
  String get search => 'खोज्नुहोस्';

  @override
  String get useMyLocation => 'मेरो स्थान प्रयोग गर्नुहोस्';

  @override
  String get locationServicesDisabled =>
      'लोकेसन बन्द छ। डिभाइस लोकेसन अन गरेर फेरि प्रयास गर्नुहोस्।';

  @override
  String get locationPermissionDenied => 'लोकेसन अनुमति अस्वीकार गरियो।';

  @override
  String get locationPermissionPermanentlyDenied =>
      'लोकेसन अनुमति स्थायी रूपमा अस्वीकार गरिएको छ। सेटिङहरूमा यसलाई सक्षम गर्नुहोस्।';

  @override
  String get locationUnavailable =>
      'तपाईंको स्थान प्राप्त गर्न सकिएन। झ्याल नजिक वा बाहिर गएर फेरि प्रयास गर्नुहोस्।';

  @override
  String get openSettings => 'सेटिङहरू खोल्नुहोस्';

  @override
  String get nearbyResults => 'नजिकका क्षेत्रहरू';

  @override
  String get noResults => 'कुनै नतिजा भेटिएन।';

  @override
  String get branches => 'शाखाहरू';

  @override
  String get language => 'भाषा';

  @override
  String get themeMode => 'थिम';

  @override
  String get themeSystem => 'प्रणाली';

  @override
  String get themeLight => 'उज्यालो';

  @override
  String get themeDark => 'गाढा';

  @override
  String get dynamicColor => 'Material You गतिशील रङ';

  @override
  String get calendarPrimary => 'मुख्य पात्रो';

  @override
  String get calendarsBs => 'वि.सं. पहिले';

  @override
  String get calendarsAd => 'ई.सं. पहिले';

  @override
  String get devanagariDigits => 'देवनागरी अंक (०-९)';

  @override
  String get alertLeadTime => 'अलर्ट अगुवाइ समय';

  @override
  String leadMinutes(int minutes) {
    return '$minutes मिनेट पहिले';
  }

  @override
  String get apiBaseUrl => 'API बेस URL (डिबग)';

  @override
  String get apiBaseUrlHint => 'पूर्वनिर्धारितका लागि खाली छोड्नुहोस्';

  @override
  String get developer => 'विकासकर्ता';

  @override
  String get call => 'कल गर्नुहोस्';

  @override
  String get waterFlowingNow => 'अहिले पानी आइरहेको छ';

  @override
  String get dryTapNow => 'पानी नआएको रिपोर्ट';

  @override
  String get scheduleDetail => 'तालिका विवरण';

  @override
  String get areaDetail => 'क्षेत्र तालिका';

  @override
  String get noticeDetail => 'सूचना';

  @override
  String get noNotices => 'अहिलेसम्म नागरिक सूचना छैन।';

  @override
  String get noHelplines => 'हेल्पलाइन सम्पर्क भेटिएन।';

  @override
  String get tankerNotices => 'ट्यांकर सेवा';

  @override
  String get disruptionNotices => 'आपूर्ति बाधा';

  @override
  String crowdReports(int flowing, int dry) {
    return '$flowing आएको · $dry नआएको (६ घण्टा)';
  }

  @override
  String get saved => 'सेभ भयो';

  @override
  String get saveArea => 'क्षेत्र सेभ गर्नुहोस्';

  @override
  String get onboardingWelcome => 'पानी आयोमा स्वागत छ!';

  @override
  String get onboardingSubtitle =>
      'काठमाडौं उपत्यकामा तपाईंको धारामा पानी कहिले आउँछ थाहा पाउनुहोस्।';

  @override
  String get onboardingFeatureSchedules =>
      'वि.सं. र ई.सं. मितिसहित KUKL तालिकाहरू';

  @override
  String get onboardingFeatureReports =>
      'छिमेकीहरूबाट प्रत्यक्ष धारा रिपोर्टहरू';

  @override
  String get onboardingFeatureNotices => 'अवरोध सूचनाहरू र हेल्पलाइनहरू';

  @override
  String get onboardingChooseArea => 'मेरो क्षेत्र छान्नुहोस्';

  @override
  String get onboardingSkip => 'छोड्नुहोस्';

  @override
  String get onboardingBack => 'पछाडि';

  @override
  String get onboardingStepLocation => 'तपाईंको क्षेत्र छान्नुहोस्';

  @override
  String get onboardingUseGps => 'मेरो GPS स्थान प्रयोग गर्नुहोस्';

  @override
  String get onboardingMapHint =>
      'नजिकका KUKL क्षेत्रहरू खोज्न नक्सामा जहाँ पनि थिच्नुहोस्';

  @override
  String get onboardingSelectAreaHint =>
      'खोज्नुहोस्, नक्सा थिच्नुहोस्, वा GPS प्रयोग गर्नुहोस् — त्यसपछि कम्तीमा एउटा क्षेत्र छान्नुहोस्।';

  @override
  String get onboardingSaveContinue => 'सेभ गरेर अगाडि बढ्नुहोस्';

  @override
  String onboardingSaveAreas(int count) {
    return '$count क्षेत्रहरू सेभ गरेर अगाडि बढ्नुहोस्';
  }

  @override
  String onboardingSelectedCount(int count) {
    return '$count छानियो';
  }

  @override
  String get onboardingNoNearby =>
      'नजिकका KUKL क्षेत्रहरू भेटिएनन्। खोज्ने वा अर्को ठाउँ थिच्ने प्रयास गर्नुहोस्।';

  @override
  String onboardingStepOf(int current, int total) {
    return 'चरण $current / $total';
  }

  @override
  String get removeArea => 'हटाउनुहोस्';

  @override
  String countdownUntilWater(String duration) {
    return 'पानी आउन $duration बाँकी';
  }

  @override
  String countdownFlowingUntil(String duration) {
    return 'अहिले पानी आइरहेको छ · $duration मा सकिन्छ';
  }

  @override
  String get tomorrow => 'भोलि';

  @override
  String offlineLastSynced(String time) {
    return 'अफलाइन — $time को सेभ गरिएको डेटा देखाइँदैछ';
  }

  @override
  String reportsQueuedCount(int count) {
    return '$count रिपोर्ट सिङ्कका लागि क्युमा छन्';
  }

  @override
  String get syncNow => 'अहिले सिङ्क गर्नुहोस्';

  @override
  String get manageSavedAreas => 'सेभ गरिएका क्षेत्रहरू व्यवस्थापन गर्नुहोस्';

  @override
  String get areaRemoved => 'क्षेत्र हटाइयो।';

  @override
  String get undo => 'पूर्ववत् गर्नुहोस्';

  @override
  String get allBranches => 'सबै शाखाहरू';

  @override
  String get allCategories => 'सबै वर्गहरू';

  @override
  String get relevantOnly => 'सान्दर्भिक मात्र';

  @override
  String get waterReminders => 'पानी रिमाइन्डरहरू';

  @override
  String get waterRemindersHint => 'धारामा पानी आउनु अघि सम्झाइदिनेछ।';

  @override
  String get reminder15Min => '१५ मिनेट पहिले';

  @override
  String get reminder1Hour => '१ घण्टा पहिले';

  @override
  String get reminderEveningBefore => 'अघिल्लो साँझ (८ बजे)';

  @override
  String waterReminderTitle(String area) {
    return '$area मा चाँडै पानी';
  }

  @override
  String waterReminderBody(String date, String time) {
    return '$date · $time';
  }

  @override
  String get openOriginalNotice => 'मूल सूचना खोल्नुहोस्';

  @override
  String get couldNotOpenLink => 'त्यो लिङ्क खोल्न सकिएन।';

  @override
  String get couldNotCall => 'कल सुरु गर्न सकिएन।';

  @override
  String get tapMapHint => 'त्यो स्थान खोज्न नक्सामा थिच्नुहोस्';

  @override
  String get viewSchedule => 'तालिका हेर्नुहोस्';

  @override
  String get alreadySaved => 'सेभ गरिएको';

  @override
  String get saveToMyWater => 'मेरो पानीमा सेभ गर्नुहोस्';

  @override
  String verificationStatus(String status) {
    return 'स्थिति: $status';
  }

  @override
  String get contact => 'सम्पर्क';

  @override
  String get noSavedAreasManageHint =>
      'क्षेत्रहरू हटाउन व्यवस्थापन थिच्नुहोस्।';

  @override
  String lastSynced(String time) {
    return 'अन्तिम सिङ्क $time';
  }

  @override
  String get tabInsights => 'अन्तर्दृष्टि';

  @override
  String get insightsTitle => 'विश्वसनीयता अन्तर्दृष्टि';

  @override
  String get insightsBranches => 'शाखाहरू';

  @override
  String get insightsMyArea => 'मेरो क्षेत्र';

  @override
  String get insightsChanges => 'परिवर्तनहरू';

  @override
  String avgSupplyDaysMonth(String v) {
    return 'महिना $v दिन आपूर्ति';
  }

  @override
  String avgIntervalDays(Object v) {
    return 'औसत अन्तर: $v दिन';
  }

  @override
  String get drySeason => 'सुक्खा मौसम';

  @override
  String get monsoon => 'मनसुन';

  @override
  String schedulesCount(int count, int rows) {
    return '$count तालिका · $rows पङ्क्तिहरू';
  }

  @override
  String insightsAreaHistoryFor(String area) {
    return '$area को इतिहास';
  }

  @override
  String crowdRatioFlowing(String pct) {
    return 'रिपोर्टहरूको $pct%: पानी आएको';
  }

  @override
  String get noCrowdReports => 'यो क्षेत्रका लागि अझै कुनै दर्शक रिपोर्ट छैन।';

  @override
  String historyIntervalDays(String v) {
    return 'अन्तर: $v दिन';
  }

  @override
  String rowsCount(int count) {
    return '$count पङ्क्तिहरू';
  }

  @override
  String get insightsNoHistory => 'यो क्षेत्रका लागि मासिक इतिहास भेटिएन।';

  @override
  String scheduleDiffFor(String branch) {
    return '$branch मा परिवर्तनहरू';
  }

  @override
  String get latestSchedule => 'नवीनतम';

  @override
  String get previousSchedule => 'अघिल्लो';

  @override
  String get addedAreas => 'थपिएका क्षेत्रहरू';

  @override
  String get removedAreas => 'हटाइएका क्षेत्रहरू';

  @override
  String get changedRows => 'परिवर्तित पङ्क्तिहरू';

  @override
  String get noScheduleChanges => 'कुनै तालिका परिवर्तन भेटिएन।';

  @override
  String beforeAfter(Object after, Object before) {
    return '$before → $after';
  }

  @override
  String get pushAlertsSaved => 'पुश अलर्टहरू (सेभ गरिएका स्थानहरू)';

  @override
  String pushSubscribeFor(String area) {
    return '$area का लागि पुश अलर्टहरू';
  }

  @override
  String get pushStubModeNotice =>
      'Firebase अझै कन्फिगर गरिएको छैन (google-services.json / GoogleService-Info.plist छैन), त्यसैले पुश अलर्टहरू स्थानीय-मात्र मोडमा छन्। स्थानीय रिमाइन्डरहरू अफलाइनमा काम गर्नेछन्।';

  @override
  String subscriptionSubscribed(Object area) {
    return '$area का लागि पुश अलर्ट सक्रिय।';
  }

  @override
  String get subscriptionUnsubscribed => 'पुश अलर्ट बन्द।';

  @override
  String get subscriptionRateLimited =>
      'धेरै अनुरोधहरू — एक मिनेटमा पुनः प्रयास गर्नुहोस्।';

  @override
  String get widgetNoSchedule => 'आगामी पानी समय छैन';

  @override
  String get widgetTitle => 'अर्को पानी';

  @override
  String get checkingArea => 'क्षेत्र जाँच्दै…';

  @override
  String get whatsNewTitle => 'के नयाँ छ';

  @override
  String get whatsNewSubtitle => 'यो अपडेटमा के परिवर्तन भएको छ हेर्नुहोस्।';

  @override
  String get whatsNewGotIt => 'बुझें';

  @override
  String get changelogTitle => 'परिवर्तन इतिहास';

  @override
  String get changelogCategoryFeature => 'नयाँ सुविधा';

  @override
  String get changelogCategoryImprovement => 'सुधार';

  @override
  String get changelogCategoryFix => 'त्रुटि सुधार';

  @override
  String get aboutSection => 'बारेमा';

  @override
  String appVersionLabel(String version) {
    return 'संस्करण $version';
  }

  @override
  String get debugPreviewWhatsNew => '‘के नयाँ छ’ पूर्वावलोकन';

  @override
  String get changelogEmpty => 'अहिलेसम्म रिलिज नोटहरू छैनन्।';
}
