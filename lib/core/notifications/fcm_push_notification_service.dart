import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_client.dart';
import '../network/api_models.dart';
import '../storage/app_database.dart';
import 'push_notification_service.dart';

/// Production FCM push service. All Firebase calls are guarded: when
/// Firebase config files (google-services.json / GoogleService-Info.plist)
/// are absent, [firebaseAvailableProvider] is false and the stub service
/// stays active instead (see main.dart bootstrap).
class FcmPushNotificationService implements PushNotificationService {
  FcmPushNotificationService({
    required this.client,
    required this.database,
    required this.localReminders,
  });

  final ApiClient client;
  final AppDatabase database;
  final LocalReminderService localReminders;
  FirebaseMessaging? _messaging;
  StreamSubscription<String>? _tokenSub;
  StreamSubscription<dynamic>? _messageSub;

  FirebaseMessaging get _fm => _messaging ??= FirebaseMessaging.instance;

  @override
  Future<void> initialize() async {
    try {
      await _fm.requestPermission(alert: true, badge: true, sound: true);
      // ignore: deprecated_member_use
      _tokenSub ??= _fm.onTokenRefresh.listen((token) {
        debugPrint('[fcm] token refreshed');
      });
      _messageSub ??= FirebaseMessaging.onMessage.listen((message) {
        final notification = message.notification;
        if (notification != null) {
          unawaited(
            localReminders.show(
              title: notification.title ?? 'Pani Aayo!',
              body: notification.body ?? '',
            ),
          );
        }
      });
    } catch (e) {
      debugPrint('[fcm] initialize skipped: $e');
    }
  }

  @override
  Future<String?> getToken() async {
    try {
      return await _fm.getToken(); // ignore: deprecated_member_use
    } catch (e) {
      debugPrint('[fcm] getToken skipped: $e');
      return null;
    }
  }

  @override
  Future<AlertSubscription?> subscribe({
    required String branch,
    required String areaQuery,
    required int leadMinutes,
  }) async {
    final token = await getToken();
    if (token == null) return null;
    final data = await client.post('/v1/subscriptions', {
      'channel': 'fcm',
      'target': token,
      'branch': branch,
      'area_query': areaQuery,
      'lead_minutes': leadMinutes,
      'notify_notices': true,
    });
    return AlertSubscription.fromJson(Map<String, dynamic>.from(data as Map));
  }

  @override
  Future<void> unsubscribe(int subscriptionId) async {
    if (subscriptionId <= 0) return;
    await client.delete('/v1/subscriptions/$subscriptionId');
  }
}

/// True when Firebase.initializeApp() succeeded at startup.
final firebaseAvailableProvider = Provider<bool>((ref) => false);

final fcmPushNotificationServiceProvider = Provider<FcmPushNotificationService>(
  (ref) => FcmPushNotificationService(
    client: ref.watch(apiClientProvider),
    database: ref.watch(appDatabaseProvider),
    localReminders: ref.watch(localReminderServiceProvider),
  ),
);
