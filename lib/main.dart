import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/network/api_client.dart';
import 'core/notifications/fcm_push_notification_service.dart';
import 'core/notifications/push_notification_service.dart';
import 'core/sync/background_sync.dart';
import 'core/storage/app_database.dart';
import 'core/storage/preferences_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final database = await AppDatabase.open();

  // Safe Firebase bootstrap: without google-services.json /
  // GoogleService-Info.plist this throws and we stay in stub (local-only)
  // mode instead of crashing.
  var firebaseAvailable = false;
  try {
    await Firebase.initializeApp();
    firebaseAvailable = true;
  } catch (e) {
    debugPrint('[firebase] not configured, stub push: $e');
  }

  await registerBackgroundSync();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(database),
        firebaseAvailableProvider.overrideWithValue(firebaseAvailable),
        pushNotificationServiceProvider.overrideWith(
          (ref) => firebaseAvailable
              ? FcmPushNotificationService(
                  client: ref.watch(apiClientProvider),
                  database: ref.watch(appDatabaseProvider),
                  localReminders: ref.watch(localReminderServiceProvider),
                )
              : StubPushNotificationService(),
        ),
      ],
      child: const PaniAayoApp(),
    ),
  );
}
