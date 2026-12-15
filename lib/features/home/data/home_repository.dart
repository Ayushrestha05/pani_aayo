import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_models.dart';
import '../../../core/notifications/push_notification_service.dart';
import '../../../core/storage/app_database.dart';
import '../../../core/storage/preferences_service.dart';
import '../../../core/widget/home_widget_service.dart';
import '../domain/saved_location.dart';

/// Result of loading Home schedules, so the UI can show an accurate
/// offline / last-synced / queued-reports banner.
class HomeSchedulesResult {
  const HomeSchedulesResult({
    required this.rows,
    this.isOffline = false,
    this.lastSyncedAt,
    this.pendingReportsCount = 0,
  });
  final List<ScheduleRow> rows;
  final bool isOffline;
  final DateTime? lastSyncedAt;
  final int pendingReportsCount;
}

/// Offline-first: API first, sqflite cache on failure; reports queue offline.
class HomeRepository {
  HomeRepository(this._client, this._database);
  final ApiClient _client;
  final AppDatabase _database;
  Database get _db => _database.db;

  static const schedulesSyncKey = 'schedules_last_sync';

  Future<List<SavedLocation>> savedLocations() async {
    final rows = await _db.query('saved_locations', orderBy: 'created_at DESC');
    return rows.map(SavedLocation.fromDb).toList();
  }

  Future<void> saveLocation(SavedLocation loc) async {
    await _db.insert('saved_locations', loc.toDb());
  }

  Future<void> removeLocation(int id) async {
    await _db.delete('saved_locations', where: 'id = ?', whereArgs: [id]);
  }

  /// Loads (and caches) schedules for one area; falls back to cache and
  /// reports whether the fallback happened via [onOffline] is unnecessary —
  /// prefer [schedulesForSavedLocations] which surfaces offline state.
  Future<List<ScheduleRow>> schedulesForArea(String areaQuery) async {
    final result = await _fetchForArea(areaQuery);
    return result.rows;
  }

  Future<({List<ScheduleRow> rows, bool isOffline})> _fetchForArea(
    String areaQuery,
  ) async {
    try {
      final data = await _client.get(
        '/v1/schedules/current',
        query: {'area': areaQuery},
      );
      final rows = ((data as List?) ?? const [])
          .map((e) => ScheduleRow.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      await _cacheRows(areaQuery, rows);
      await _database.setSyncStamp(schedulesSyncKey);
      return (rows: rows, isOffline: false);
    } on ApiException {
      return (rows: await _cachedRows(areaQuery), isOffline: true);
    }
  }

  /// Aggregated, de-duplicated schedules for all saved locations.
  Future<HomeSchedulesResult> schedulesForSavedLocations(
    List<SavedLocation> saved,
  ) async {
    final byRowId = <int, ScheduleRow>{};
    var anyOffline = false;
    for (final loc in saved) {
      final r = await _fetchForArea(loc.query);
      if (r.isOffline) anyOffline = true;
      for (final row in r.rows) {
        byRowId.putIfAbsent(row.rowId, () => row);
      }
    }
    return HomeSchedulesResult(
      rows: byRowId.values.toList(),
      // Banner shows when any area fell back to cache (fresh data for
      // other areas may still be shown alongside it).
      isOffline: saved.isNotEmpty && anyOffline,
      lastSyncedAt: await _database.getSyncStamp(schedulesSyncKey),
      pendingReportsCount: await pendingReportsCount(),
    );
  }

  Future<void> _cacheRows(String areaQuery, List<ScheduleRow> rows) async {
    final batch = _db.batch();
    for (final row in rows) {
      batch.insert('cached_schedule_rows', {
        'row_id': row.rowId,
        'branch': row.branch,
        'area_query': areaQuery,
        'payload_json': jsonEncode(row.toJson()),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  Future<List<ScheduleRow>> _cachedRows(String areaQuery) async {
    final rows = await _db.query(
      'cached_schedule_rows',
      where: 'area_query = ?',
      whereArgs: [areaQuery],
      orderBy: 'fetched_at DESC',
    );
    return rows
        .map(
          (r) => ScheduleRow.fromJson(
            Map<String, dynamic>.from(
              jsonDecode('${r['payload_json']}') as Map,
            ),
          ),
        )
        .toList();
  }

  Future<int> pendingReportsCount() async {
    final rows = await _db.query('pending_tap_reports', columns: ['id']);
    return rows.length;
  }

  /// Returns true if sent now, false if queued (offline **or** HTTP 429).
  Future<bool> reportTap({
    required String branch,
    required String area,
    String zone = '',
    required TapStatus status,
    String note = '',
  }) async {
    final payload = {
      'branch': branch,
      'area': area,
      'zone': zone,
      'status': status.apiValue,
      'note': note,
    };
    try {
      await _client.post('/v1/reports', payload);
      return true;
    } on ApiException catch (e) {
      if (e.isOffline || e.isRateLimited) {
        await _db.insert('pending_tap_reports', {
          'branch': branch,
          'area': area,
          'zone': zone,
          'status': status.apiValue,
          'note': note,
        });
        return false;
      }
      rethrow;
    }
  }

  Future<int> syncPendingReports() async {
    final pending = await _db.query('pending_tap_reports', orderBy: 'id ASC');
    var sent = 0;
    for (final row in pending) {
      try {
        await _client.post('/v1/reports', {
          'branch': row['branch'],
          'area': row['area'],
          'zone': row['zone'],
          'status': row['status'],
          'note': row['note'],
        });
        await _db.delete(
          'pending_tap_reports',
          where: 'id = ?',
          whereArgs: [row['id']],
        );
        sent++;
      } on ApiException catch (e) {
        if (e.isRateLimited || e.isOffline) break;
      }
    }
    return sent;
  }
}

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return HomeRepository(
    ref.watch(apiClientProvider),
    ref.watch(appDatabaseProvider),
  );
});

final savedLocationsProvider = FutureProvider<List<SavedLocation>>((ref) async {
  return ref.watch(homeRepositoryProvider).savedLocations();
});

final homeSchedulesProvider = FutureProvider<HomeSchedulesResult>((ref) async {
  final repo = ref.watch(homeRepositoryProvider);
  final saved = await ref.watch(savedLocationsProvider.future);
  final result = await repo.schedulesForSavedLocations(saved);
  await repo.syncPendingReports();
  final pending = await repo.pendingReportsCount();
  final enriched = HomeSchedulesResult(
    rows: result.rows,
    isOffline: result.isOffline,
    lastSyncedAt: result.lastSyncedAt,
    pendingReportsCount: pending,
  );
  unawaited(
    ref.read(reminderCoordinatorProvider).reschedule(rows: enriched.rows),
  );
  unawaited(
    ref
        .read(homeWidgetServiceProvider)
        .updateFromSchedules(enriched.rows, ref.read(appSettingsProvider)),
  );
  debugPrint(
    '[home] loaded ${enriched.rows.length} rows offline=${enriched.isOffline}',
  );
  return enriched;
});
