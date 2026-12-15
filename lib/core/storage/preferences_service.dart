import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum CalendarPrimary { bs, ad }

class AppSettings {
  const AppSettings({
    this.locale = const Locale('en'),
    this.themeMode = ThemeMode.system,
    this.useDynamicColor = false,
    this.calendarPrimary = CalendarPrimary.bs,
    this.useDevanagariDigits = false,
    this.apiBaseUrlOverride,
    this.leadMinutes = 60,
    this.onboardingCompleted = false,
  });
  final Locale locale;
  final ThemeMode themeMode;
  final bool useDynamicColor;
  final CalendarPrimary calendarPrimary;
  final bool useDevanagariDigits;
  final String? apiBaseUrlOverride;
  final int leadMinutes;
  final bool onboardingCompleted;

  bool get bsPrimary => calendarPrimary == CalendarPrimary.bs;

  AppSettings copyWith({
    Locale? locale,
    ThemeMode? themeMode,
    bool? useDynamicColor,
    CalendarPrimary? calendarPrimary,
    bool? useDevanagariDigits,
    String? apiBaseUrlOverride,
    bool clearApiOverride = false,
    int? leadMinutes,
    bool? onboardingCompleted,
  }) => AppSettings(
    locale: locale ?? this.locale,
    themeMode: themeMode ?? this.themeMode,
    useDynamicColor: useDynamicColor ?? this.useDynamicColor,
    calendarPrimary: calendarPrimary ?? this.calendarPrimary,
    useDevanagariDigits: useDevanagariDigits ?? this.useDevanagariDigits,
    apiBaseUrlOverride: clearApiOverride
        ? null
        : (apiBaseUrlOverride ?? this.apiBaseUrlOverride),
    leadMinutes: leadMinutes ?? this.leadMinutes,
    onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
  );
}

/// Thin SharedPreferences wrapper; keys per vault Offline-Storage.
class PreferencesService {
  PreferencesService(this._prefs);
  final SharedPreferences _prefs;

  static const _kLocale = 'locale';
  static const _kTheme = 'theme_mode';
  static const _kDynamic = 'use_dynamic_color';
  static const _kCalendar = 'calendar_primary';
  static const _kDigits = 'devanagari_digits';
  static const _kApiOverride = 'api_base_url_override';
  static const _kLead = 'alert_lead_minutes';
  static const _kOnboardingCompleted = 'onboarding_completed';

  AppSettings load() {
    final lang = _prefs.getString(_kLocale);
    final theme = _prefs.getString(_kTheme);
    final cal = _prefs.getString(_kCalendar);
    return AppSettings(
      locale: Locale(lang == 'ne' ? 'ne' : 'en'),
      themeMode: switch (theme) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      },
      useDynamicColor: _prefs.getBool(_kDynamic) ?? false,
      calendarPrimary: cal == 'ad' ? CalendarPrimary.ad : CalendarPrimary.bs,
      useDevanagariDigits: _prefs.getBool(_kDigits) ?? false,
      apiBaseUrlOverride: _prefs.getString(_kApiOverride),
      leadMinutes: _prefs.getInt(_kLead) ?? 60,
      onboardingCompleted: _prefs.getBool(_kOnboardingCompleted) ?? false,
    );
  }

  Future<void> save(AppSettings s) async {
    await _prefs.setString(_kLocale, s.locale.languageCode);
    await _prefs.setString(_kTheme, s.themeMode.name);
    await _prefs.setBool(_kDynamic, s.useDynamicColor);
    await _prefs.setString(_kCalendar, s.calendarPrimary.name);
    await _prefs.setBool(_kDigits, s.useDevanagariDigits);
    if (s.apiBaseUrlOverride == null) {
      await _prefs.remove(_kApiOverride);
    } else {
      await _prefs.setString(_kApiOverride, s.apiBaseUrlOverride!);
    }
    await _prefs.setInt(_kLead, s.leadMinutes);
    await _prefs.setBool(_kOnboardingCompleted, s.onboardingCompleted);
  }
}

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Override in main with the real instance');
});

final preferencesServiceProvider = Provider<PreferencesService>(
  (ref) => PreferencesService(ref.watch(sharedPreferencesProvider)),
);

class AppSettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(preferencesServiceProvider).load();

  Future<void> _update(AppSettings next) async {
    state = next;
    await ref.read(preferencesServiceProvider).save(next);
  }

  Future<void> setLocale(Locale locale) =>
      _update(state.copyWith(locale: locale));
  Future<void> setThemeMode(ThemeMode mode) =>
      _update(state.copyWith(themeMode: mode));
  Future<void> setUseDynamicColor(bool v) =>
      _update(state.copyWith(useDynamicColor: v));
  Future<void> setCalendarPrimary(CalendarPrimary v) =>
      _update(state.copyWith(calendarPrimary: v));
  Future<void> setUseDevanagariDigits(bool v) =>
      _update(state.copyWith(useDevanagariDigits: v));
  Future<void> setLeadMinutes(int v) => _update(state.copyWith(leadMinutes: v));
  Future<void> setOnboardingCompleted(bool v) =>
      _update(state.copyWith(onboardingCompleted: v));
  Future<void> setApiBaseUrlOverride(String? v) async {
    final trimmed = v?.trim();
    await _update(
      trimmed == null || trimmed.isEmpty
          ? state.copyWith(clearApiOverride: true)
          : state.copyWith(apiBaseUrlOverride: trimmed),
    );
  }
}

final appSettingsProvider =
    NotifierProvider<AppSettingsController, AppSettings>(
      AppSettingsController.new,
    );
