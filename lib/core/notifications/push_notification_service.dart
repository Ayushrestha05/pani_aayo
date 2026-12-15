import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../network/api_models.dart';
import '../storage/preferences_service.dart';
import '../utils/date_formatters.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/generated/app_localizations_en.dart';
import '../../l10n/generated/app_localizations_ne.dart';

/// Push abstraction. Phase 0 ships a stub; production FCM plugs in here.
abstract interface class PushNotificationService {
  Future<void> initialize();
  Future<String?> getToken();

  /// Returns the server subscription when the backend created one
  /// (FCM mode); null in stub mode.
  Future<AlertSubscription?> subscribe({
    required String branch,
    required String areaQuery,
    required int leadMinutes,
  });
  Future<void> unsubscribe(int subscriptionId);
}

class StubPushNotificationService implements PushNotificationService {
  @override
  Future<void> initialize() async {
    debugPrint('[push:stub] initialize (FCM not wired yet)');
  }

  @override
  Future<String?> getToken() async {
    debugPrint('[push:stub] getToken');
    return 'stub-token';
  }

  @override
  Future<AlertSubscription?> subscribe({
    required String branch,
    required String areaQuery,
    required int leadMinutes,
  }) async {
    debugPrint(
      '[push:stub] subscribe branch=$branch area=$areaQuery lead=${leadMinutes}m',
    );
    return null;
  }

  @override
  Future<void> unsubscribe(int subscriptionId) async {
    debugPrint('[push:stub] unsubscribe id=$subscriptionId');
  }
}

/// Localized strings needed to schedule a reminder without a BuildContext.
typedef ReminderLocalizer = ({
  String Function(ScheduleRow row, SupplyWindow window) title,
  String Function(ScheduleRow row, SupplyWindow window) body,
});

ReminderLocalizer reminderLocalizerFor(Locale locale) {
  final AppLocalizations l = locale.languageCode == 'ne'
      ? AppLocalizationsNe()
      : AppLocalizationsEn();
  return (
    title: (row, _) => l.waterReminderTitle(row.areas),
    body: (row, w) => l.waterReminderBody(
      PaniDateFormatters.formatAd(w.adDate),
      [w.startAt, w.endAt ?? ''].where((e) => e.isNotEmpty).join(' – '),
    ),
  );
}

class PlannedReminder {
  const PlannedReminder({
    required this.id,
    required this.at,
    required this.row,
    required this.window,
    required this.preset,
  });
  final int id;
  final DateTime at;
  final ScheduleRow row;
  final SupplyWindow window;
  final ReminderPreset preset;
}

/// Pure fire-time planning (unit-testable without the plugin).
abstract final class ReminderPlanner {
  static const maxScheduled = 48;

  static DateTime fireTime(DateTime windowStart, ReminderPreset preset) {
    return switch (preset) {
      ReminderPreset.fifteenMin => windowStart.subtract(
        const Duration(minutes: 15),
      ),
      ReminderPreset.oneHour => windowStart.subtract(
        const Duration(minutes: 60),
      ),
      ReminderPreset.eveningBefore => DateTime(
        windowStart.year,
        windowStart.month,
        windowStart.day - 1,
        20,
      ),
    };
  }

  static List<PlannedReminder> plan({
    required List<ScheduleRow> rows,
    required AppSettings settings,
    required DateTime now,
  }) {
    if (!settings.remindersEnabled || settings.reminderPresets.isEmpty) {
      return const [];
    }
    final seen = <int>{};
    final out = <PlannedReminder>[];
    final presets = ReminderPreset.values
        .where(settings.reminderPresets.contains)
        .toList();
    for (final row in rows) {
      for (var wi = 0; wi < row.upcomingWindows.length; wi++) {
        final window = row.upcomingWindows[wi];
        final start = PaniDateFormatters.windowStart(window);
        if (start == null) continue;
        for (var pi = 0; pi < presets.length; pi++) {
          final preset = presets[pi];
          final at = fireTime(start, preset);
          if (!at.isAfter(now)) continue;
          final id = row.rowId * 100 + wi * 10 + pi;
          if (!seen.add(id)) continue;
          out.add(
            PlannedReminder(
              id: id,
              at: at,
              row: row,
              window: window,
              preset: preset,
            ),
          );
          if (out.length >= maxScheduled) {
            out.sort((a, b) => a.at.compareTo(b.at));
            return out;
          }
        }
      }
    }
    out.sort((a, b) => a.at.compareTo(b.at));
    return out;
  }
}

/// Local scheduled reminders from cached supply windows (works offline).
class LocalReminderService {
  LocalReminderService([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();
  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;
  bool _tzReady = false;

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      if (!_tzReady) {
        tz_data.initializeTimeZones();
        try {
          tz.setLocalLocation(tz.getLocation('Asia/Kathmandu'));
        } catch (_) {
          // Fall back to the device locality already configured by tz.
        }
        _tzReady = true;
      }
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );
      _initialized = true;
    } catch (e) {
      debugPrint('[local-reminders] init skipped: $e');
    }
  }

  Future<bool> requestPermission() async {
    await initialize();
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final grantedAndroid = await android?.requestNotificationsPermission();
      if (grantedAndroid != null) return grantedAndroid;
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      final grantedIos = await ios?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return grantedIos ?? false;
    } catch (e) {
      debugPrint('[local-reminders] permission skipped: $e');
      return false;
    }
  }

  Future<void> show({required String title, required String body}) async {
    await initialize();
    if (!_initialized) return;
    try {
      await _plugin.show(
        id: DateTime.now().millisecondsSinceEpoch % 100000,
        title: title,
        body: body,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'water_reminders',
            'Water reminders',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
      );
    } catch (e) {
      debugPrint('[local-reminders] show skipped: $e');
    }
  }

  Future<void> scheduleReminder({
    required int id,
    required DateTime at,
    required String title,
    required String body,
  }) async {
    await initialize();
    if (!_initialized || at.isBefore(DateTime.now())) return;
    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.from(at, tz.local),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'water_reminders',
            'Water reminders',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (e) {
      debugPrint('[local-reminders] schedule skipped: $e');
    }
  }

  Future<void> cancel(int id) async {
    try {
      await _plugin.cancel(id: id);
    } catch (e) {
      debugPrint('[local-reminders] cancel skipped: $e');
    }
  }

  Future<void> cancelAll() async {
    try {
      await _plugin.cancelAll();
    } catch (e) {
      debugPrint('[local-reminders] cancelAll skipped: $e');
    }
  }

  /// Cancels previously scheduled water reminders, then schedules the next
  /// [ReminderPlanner.maxScheduled] upcoming reminders from [rows].
  Future<List<PlannedReminder>> rescheduleForSchedules({
    required List<ScheduleRow> rows,
    required AppSettings settings,
    required ReminderLocalizer localizer,
  }) async {
    await cancelAll();
    final planned = ReminderPlanner.plan(
      rows: rows,
      settings: settings,
      now: DateTime.now(),
    );
    for (final p in planned) {
      await scheduleReminder(
        id: p.id,
        at: p.at,
        title: localizer.title(p.row, p.window),
        body: localizer.body(p.row, p.window),
      );
    }
    return planned;
  }
}

final pushNotificationServiceProvider = Provider<PushNotificationService>(
  (ref) => StubPushNotificationService(),
);

final localReminderServiceProvider = Provider<LocalReminderService>(
  (ref) => LocalReminderService(),
);

/// Rebuilds local reminders whenever schedules/settings change. Invoked
/// fire-and-forget from repositories and Settings (never throws).
class ReminderCoordinator {
  ReminderCoordinator(this._ref);
  final Ref _ref;

  Future<void> reschedule({List<ScheduleRow>? rows}) async {
    try {
      final settings = _ref.read(appSettingsProvider);
      final service = _ref.read(localReminderServiceProvider);
      await service.rescheduleForSchedules(
        rows: rows ?? const [],
        settings: settings,
        localizer: reminderLocalizerFor(settings.locale),
      );
    } catch (e) {
      debugPrint('[reminders] reschedule skipped: $e');
    }
  }
}

final reminderCoordinatorProvider = Provider<ReminderCoordinator>(
  (ref) => ReminderCoordinator(ref),
);
