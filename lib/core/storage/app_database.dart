import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// sqflite bootstrap (v1). Schema per vault Offline-Storage.
class AppDatabase {
  AppDatabase._(this._db);
  final Database _db;
  Database get db => _db;

  static Future<AppDatabase> open() async {
    final dir = await getDatabasesPath();
    final db = await openDatabase(
      p.join(dir, 'pani_aayo.db'),
      version: 1,
      onCreate: (db, _) async {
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
      },
    );
    return AppDatabase._(db);
  }
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError('Override in main after AppDatabase.open()');
});
