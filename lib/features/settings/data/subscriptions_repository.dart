import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_models.dart';
import '../../../core/notifications/push_notification_service.dart';
import '../../../core/storage/app_database.dart';
import '../../../core/storage/preferences_service.dart';
import '../../home/domain/saved_location.dart';

/// Coordinates `/v1/subscriptions` + local `alert_subscriptions` persistence.
/// Persistence is uniform across stub/FCM modes (server id 0 in stub mode);
/// rate-limit (429) ApiExceptions propagate for localized UI feedback.
class SubscriptionsRepository {
  SubscriptionsRepository(this._db, this._push, this._settings);
  final AppDatabase _db;
  final PushNotificationService _push;
  final AppSettings _settings;
  Database get database => _db.db;

  Future<List<AlertSubscription>> active() async {
    final rows = await database.query(
      'alert_subscriptions',
      where: 'active = 1',
      orderBy: 'id ASC',
    );
    return rows
        .map(
          (r) => AlertSubscription(
            id: (r['id'] as num?)?.toInt() ?? 0,
            channel: 'fcm',
            target: '',
            branch: '${r['branch']}',
            areaQuery: '${r['area_query']}',
            leadMinutes: (r['lead_minutes'] as num?)?.toInt() ?? 60,
            active: (r['active'] as num?)?.toInt() ?? 1,
          ),
        )
        .toList();
  }

  Future<void> subscribeFor(SavedLocation loc) async {
    final existing = await active();
    if (existing.any(
      (s) => s.branch == loc.branch && s.areaQuery == loc.query,
    )) {
      return;
    }
    final AlertSubscription? server;
    try {
      server = await _push.subscribe(
        branch: loc.branch,
        areaQuery: loc.query,
        leadMinutes: _settings.leadMinutes,
      );
    } on ApiException {
      rethrow; // includes 429 — UI shows localized feedback
    }
    await database.insert('alert_subscriptions', {
      'id': server?.id ?? 0,
      'saved_location_id': loc.id ?? 0,
      'branch': loc.branch,
      'area_query': loc.query,
      'lead_minutes': _settings.leadMinutes,
      'active': 1,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> unsubscribeFor(SavedLocation loc) async {
    final existing = await active();
    final match = existing
        .where((s) => s.branch == loc.branch && s.areaQuery == loc.query)
        .firstOrNull;
    if (match != null && match.id > 0) {
      await _push.unsubscribe(match.id);
    }
    await database.delete(
      'alert_subscriptions',
      where: 'branch = ? AND area_query = ?',
      whereArgs: [loc.branch, loc.query],
    );
  }
}

final subscriptionsRepositoryProvider = Provider<SubscriptionsRepository>((
  ref,
) {
  return SubscriptionsRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(pushNotificationServiceProvider),
    ref.watch(appSettingsProvider),
  );
});

final alertSubscriptionsProvider = FutureProvider<List<AlertSubscription>>((
  ref,
) {
  return ref.watch(subscriptionsRepositoryProvider).active();
});
