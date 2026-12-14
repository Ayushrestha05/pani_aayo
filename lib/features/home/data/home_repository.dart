import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_models.dart';
import '../../../core/storage/app_database.dart';
import '../domain/saved_location.dart';

/// Offline-first: API first, sqflite cache on failure; reports queue offline.
class HomeRepository {
  HomeRepository(this._client, this._database);
  final ApiClient _client;
  final AppDatabase _database;
  Database get _db => _database.db;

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

  Future<List<ScheduleRow>> schedulesForArea(String areaQuery) async {
    try {
      final data = await _client.get(
        '/v1/schedules/current',
        query: {'area': areaQuery},
      );
      final rows = ((data as List?) ?? const [])
          .map((e) => ScheduleRow.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      await _cacheRows(areaQuery, rows);
      return rows;
    } on ApiException {
      return _cachedRows(areaQuery);
    }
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

  /// Returns true if sent now, false if queued offline.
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
      if (e.isRateLimited) rethrow;
      await _db.insert('pending_tap_reports', {
        'branch': branch,
        'area': area,
        'zone': zone,
        'status': status.apiValue,
        'note': note,
      });
      return false;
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
        if (e.isRateLimited) break;
        if (e.isOffline) break;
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

final homeSchedulesProvider = FutureProvider<List<ScheduleRow>>((ref) async {
  final repo = ref.watch(homeRepositoryProvider);
  final saved = await ref.watch(savedLocationsProvider.future);
  final all = <ScheduleRow>[];
  for (final loc in saved) {
    all.addAll(await repo.schedulesForArea(loc.query));
  }
  await repo.syncPendingReports();
  return all;
});
