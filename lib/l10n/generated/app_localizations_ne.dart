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
  String get removeArea => 'हटाउनुहोस्';
}
