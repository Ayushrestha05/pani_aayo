import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import '../../features/home/data/home_repository.dart';
import '../config/app_config.dart';
import '../network/api_client.dart';
import '../notifications/push_notification_service.dart';
import '../storage/app_database.dart';
import '../storage/preferences_service.dart';
import '../widget/home_widget_service.dart';

const periodicTaskName = 'pani_aayo_periodic_sync';
const periodicUniqueName = 'pani_aayo_periodic_sync_unique';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task != periodicTaskName) return true;
    try {
      await runBackgroundSync();
    } catch (e) {
      debugPrint('[bg-sync] skipped: $e');
    }
    return true;
  });
}

/// One background pass: refresh schedules for saved locations, flush queued
/// reports, reschedule local reminders, refresh the home-screen widget.
Future<void> runBackgroundSync() async {
  final prefs = await SharedPreferences.getInstance();
  final settings = PreferencesService(prefs).load();
  final database = await AppDatabase.open();
  final client = ApiClient(
    AppConfig.resolve(override: settings.apiBaseUrlOverride),
  );
  final repo = HomeRepository(client, database);
  final saved = await repo.savedLocations();
  final result = await repo.schedulesForSavedLocations(saved);
  await repo.syncPendingReports();
  final localizer = reminderLocalizerFor(settings.locale);
  await LocalReminderService().rescheduleForSchedules(
    rows: result.rows,
    settings: settings,
    localizer: localizer,
  );
  await HomeWidgetService().updateFromSchedules(result.rows, settings);
  await database.close();
}

/// Registers the periodic (6h, network-connected) Android task. No-ops on
/// non-Android platforms and when the plugin is unavailable.
Future<void> registerBackgroundSync() async {
  if (defaultTargetPlatform != TargetPlatform.android) return;
  try {
    final workmanager = Workmanager();
    await workmanager.initialize(callbackDispatcher);
    await workmanager.registerPeriodicTask(
      periodicUniqueName,
      periodicTaskName,
      frequency: const Duration(hours: 6),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
      constraints: Constraints(networkType: NetworkType.connected),
    );
  } catch (e) {
    debugPrint('[bg-sync] registration skipped: $e');
  }
}
