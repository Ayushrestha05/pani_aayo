import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum CalendarPrimary { bs, ad }

/// Local reminder lead presets. [leadMinutes] is the derived value sent to
/// `/v1/subscriptions` (server caps at 1440; evening-before uses 720).
enum ReminderPreset {
  fifteenMin(15),
  oneHour(60),
  eveningBefore(720);

  const ReminderPreset(this.leadMinutes);
  final int leadMinutes;

  static ReminderPreset fromLeadMinutes(int minutes) {
    if (minutes <= 15) return ReminderPreset.fifteenMin;
    if (minutes <= 60) return ReminderPreset.oneHour;
    return ReminderPreset.eveningBefore;
  }

  static ReminderPreset? fromName(String name) {
    for (final p in ReminderPreset.values) {
      if (p.name == name) return p;
    }
    return null;
  }
}

class AppSettings {
  const AppSettings({
    this.locale = const Locale('en'),
    this.themeMode = ThemeMode.system,
    this.useDynamicColor = false,
    this.calendarPrimary = CalendarPrimary.bs,
    this.useDevanagariDigits = false,
    this.apiBaseUrlOverride,
    this.leadMinutes = 60,
    this.remindersEnabled = true,
    this.reminderPresets = const {ReminderPreset.oneHour},
    this.onboardingCompleted = false,
    this.lastSeenChangelogVersion,
  });
  final Locale locale;
  final ThemeMode themeMode;
  final bool useDynamicColor;
  final CalendarPrimary calendarPrimary;
  final bool useDevanagariDigits;
  final String? apiBaseUrlOverride;

  /// Derived from [reminderPresets] (smallest lead wins) for backwards
  /// compatibility with existing callers and `/v1/subscriptions`.
  final int leadMinutes;
  final bool remindersEnabled;
  final Set<ReminderPreset> reminderPresets;
  final bool onboardingCompleted;
  final String? lastSeenChangelogVersion;

  bool get bsPrimary => calendarPrimary == CalendarPrimary.bs;

  static int deriveLeadMinutes(Set<ReminderPreset> presets) {
    if (presets.isEmpty) return 60;
    return presets.map((p) => p.leadMinutes).reduce((a, b) => a < b ? a : b);
  }

  AppSettings copyWith({
    Locale? locale,
    ThemeMode? themeMode,
    bool? useDynamicColor,
    CalendarPrimary? calendarPrimary,
    bool? useDevanagariDigits,
    String? apiBaseUrlOverride,
    bool clearApiOverride = false,
    int? leadMinutes,
    bool? remindersEnabled,
    Set<ReminderPreset>? reminderPresets,
    bool? onboardingCompleted,
    String? lastSeenChangelogVersion,
    bool clearLastSeenChangelogVersion = false,
  }) {
    final presets = reminderPresets ?? this.reminderPresets;
    return AppSettings(
      locale: locale ?? this.locale,
      themeMode: themeMode ?? this.themeMode,
      useDynamicColor: useDynamicColor ?? this.useDynamicColor,
      calendarPrimary: calendarPrimary ?? this.calendarPrimary,
      useDevanagariDigits: useDevanagariDigits ?? this.useDevanagariDigits,
      apiBaseUrlOverride: clearApiOverride
          ? null
          : (apiBaseUrlOverride ?? this.apiBaseUrlOverride),
      leadMinutes: leadMinutes ?? deriveLeadMinutes(presets),
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      reminderPresets: presets,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      lastSeenChangelogVersion: clearLastSeenChangelogVersion
          ? null
          : (lastSeenChangelogVersion ?? this.lastSeenChangelogVersion),
    );
  }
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
  static const _kRemindersEnabled = 'reminders_enabled';
  static const _kReminderPresets = 'reminder_presets';
  static const _kOnboardingCompleted = 'onboarding_completed';
  static const _kLastSeenChangelogVersion = 'last_seen_changelog_version';

  AppSettings load() {
    final lang = _prefs.getString(_kLocale);
    final theme = _prefs.getString(_kTheme);
    final cal = _prefs.getString(_kCalendar);
    final storedLead = _prefs.getInt(_kLead) ?? 60;
    final presetNames = _prefs.getStringList(_kReminderPresets);
    final presets = presetNames == null
        ? {ReminderPreset.fromLeadMinutes(storedLead)}
        : presetNames
              .map(ReminderPreset.fromName)
              .whereType<ReminderPreset>()
              .toSet();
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
      leadMinutes: AppSettings.deriveLeadMinutes(
        presets.isEmpty
            ? {ReminderPreset.fromLeadMinutes(storedLead)}
            : presets,
      ),
      remindersEnabled: _prefs.getBool(_kRemindersEnabled) ?? true,
      reminderPresets: presets.isEmpty
          ? {ReminderPreset.fromLeadMinutes(storedLead)}
          : presets,
      onboardingCompleted: _prefs.getBool(_kOnboardingCompleted) ?? false,
      lastSeenChangelogVersion: _prefs.getString(_kLastSeenChangelogVersion),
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
    await _prefs.setBool(_kRemindersEnabled, s.remindersEnabled);
    await _prefs.setStringList(
      _kReminderPresets,
      s.reminderPresets.map((p) => p.name).toList(),
    );
    await _prefs.setBool(_kOnboardingCompleted, s.onboardingCompleted);
    if (s.lastSeenChangelogVersion == null) {
      await _prefs.remove(_kLastSeenChangelogVersion);
    } else {
      await _prefs.setString(
        _kLastSeenChangelogVersion,
        s.lastSeenChangelogVersion!,
      );
    }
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

  /// Legacy single-lead setter: collapses presets to the matching preset.
  Future<void> setLeadMinutes(int v) => _update(
    state.copyWith(
      leadMinutes: v,
      reminderPresets: {ReminderPreset.fromLeadMinutes(v)},
    ),
  );

  Future<void> setRemindersEnabled(bool v) =>
      _update(state.copyWith(remindersEnabled: v));

  Future<void> toggleReminderPreset(ReminderPreset preset) async {
    final next = {...state.reminderPresets};
    if (!next.add(preset)) next.remove(preset);
    await _update(state.copyWith(reminderPresets: next));
  }

  Future<void> setOnboardingCompleted(bool v) =>
      _update(state.copyWith(onboardingCompleted: v));
  Future<void> setLastSeenChangelogVersion(String? v) async {
    await _update(
      v == null
          ? state.copyWith(clearLastSeenChangelogVersion: true)
          : state.copyWith(lastSeenChangelogVersion: v),
    );
  }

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
