import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Push abstraction. Phase 0 ships a stub; production FCM plugs in here.
abstract interface class PushNotificationService {
  Future<void> initialize();
  Future<String?> getToken();
  Future<void> subscribe({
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
  Future<void> subscribe({
    required String branch,
    required String areaQuery,
    required int leadMinutes,
  }) async {
    debugPrint(
      '[push:stub] subscribe branch=$branch area=$areaQuery lead=${leadMinutes}m',
    );
  }

  @override
  Future<void> unsubscribe(int subscriptionId) async {
    debugPrint('[push:stub] unsubscribe id=$subscriptionId');
  }
}

/// Local scheduled reminders from cached supply windows (works offline).
class LocalReminderService {
  LocalReminderService([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();
  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      tz_data.initializeTimeZones();
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(),
        ),
      );
      _initialized = true;
    } catch (e) {
      debugPrint('[local-reminders] init skipped: $e');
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
}

final pushNotificationServiceProvider = Provider<PushNotificationService>(
  (ref) => StubPushNotificationService(),
);

final localReminderServiceProvider = Provider<LocalReminderService>(
  (ref) => LocalReminderService(),
);
