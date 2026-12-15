import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// sqflite bootstrap (v2). v2 adds [cached_json] + [alert_subscriptions];
/// v1 tables are preserved by the onUpgrade migration.
class AppDatabase {
  AppDatabase._(this._db);
  final Database _db;
  Database get db => _db;

  static const _newTables = [
    '''CREATE TABLE IF NOT EXISTS cached_json (
      cache_key TEXT PRIMARY KEY,
      payload_json TEXT NOT NULL,
      fetched_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
    )''',
    '''CREATE TABLE IF NOT EXISTS alert_subscriptions (
      id INTEGER PRIMARY KEY,
      saved_location_id INTEGER NOT NULL,
      branch TEXT NOT NULL,
      area_query TEXT NOT NULL,
      lead_minutes INTEGER NOT NULL,
      active INTEGER NOT NULL DEFAULT 1,
      created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
    )''',
  ];

  static Future<void> _createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE saved_locations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        branch TEXT NOT NULL,
        area_name TEXT NOT NULL,
        name_ne TEXT NOT NULL DEFAULT '',
        lat REAL, lng REAL,
        created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
      )''');
    await db.execute('''
      CREATE TABLE cached_schedule_rows (
        row_id INTEGER PRIMARY KEY,
        branch TEXT NOT NULL,
        area_query TEXT NOT NULL DEFAULT '',
        payload_json TEXT NOT NULL,
        fetched_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
      )''');
    await db.execute('''
      CREATE TABLE cached_notices (
        id INTEGER PRIMARY KEY,
        payload_json TEXT NOT NULL,
        fetched_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
      )''');
    await db.execute('''
      CREATE TABLE pending_tap_reports (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        branch TEXT NOT NULL,
        area TEXT NOT NULL,
        zone TEXT NOT NULL DEFAULT '',
        status TEXT NOT NULL,
        note TEXT NOT NULL DEFAULT '',
        queued_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
      )''');
    await db.execute('''
      CREATE TABLE sync_meta (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL DEFAULT '',
        updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
      )''');
    for (final sql in _newTables) {
      await db.execute(sql);
    }
  }

  static Future<void> _upgrade(Database db, int oldVersion, int _) async {
    if (oldVersion < 2) {
      for (final sql in _newTables) {
        await db.execute(sql);
      }
    }
  }

  static Future<AppDatabase> open() async {
    final dir = await getDatabasesPath();
    final db = await openDatabase(
      p.join(dir, 'pani_aayo.db'),
      version: 2,
      onCreate: (db, _) => _createSchema(db),
      onUpgrade: _upgrade,
    );
    return AppDatabase._(db);
  }

  @visibleForTesting
  factory AppDatabase.fromDatabase(Database db) => AppDatabase._(db);

  @visibleForTesting
  static Future<AppDatabase> openInMemory() async {
    final db = await openDatabase(
      inMemoryDatabasePath,
      version: 2,
      onCreate: (db, _) => _createSchema(db),
      onUpgrade: _upgrade,
    );
    return AppDatabase._(db);
  }

  Future<DateTime?> getSyncStamp(String key) async {
    final rows = await _db.query(
      'sync_meta',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return DateTime.tryParse('${rows.first['value']}');
  }

  Future<void> setSyncStamp(String key, [DateTime? at]) async {
    final stamp = (at ?? DateTime.now()).toUtc().toIso8601String();
    await _db.insert('sync_meta', {
      'key': key,
      'value': stamp,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<String?> readJsonCache(String key) async {
    final rows = await _db.query(
      'cached_json',
      columns: ['payload_json'],
      where: 'cache_key = ?',
      whereArgs: [key],
      limit: 1,
    );
    return rows.isEmpty ? null : '${rows.first['payload_json']}';
  }

  Future<void> writeJsonCache(String key, String json) async {
    await _db.insert('cached_json', {
      'cache_key': key,
      'payload_json': json,
      'fetched_at': DateTime.now().toUtc().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> close() => _db.close();
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError('Override in main after AppDatabase.open()');
});
