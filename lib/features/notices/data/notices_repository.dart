import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_models.dart';
import '../../../core/storage/app_database.dart';

/// Offline-aware result: items plus whether they came from cache.
class CachedResult<T> {
  const CachedResult({
    required this.items,
    this.isOffline = false,
    this.lastSyncedAt,
  });
  final T items;
  final bool isOffline;
  final DateTime? lastSyncedAt;
}

class NoticesRepository {
  NoticesRepository(this._client, this._database);
  final ApiClient _client;
  final AppDatabase _database;
  Database get _db => _database.db;

  static const noticesSyncKey = 'notices_last_sync';

  Future<CachedResult<List<KuklNotice>>> notices({
    bool relevantOnly = true,
    String branch = '',
    String category = '',
  }) async {
    try {
      final data = await _client.get(
        '/v1/notices',
        query: {
          'relevant_only': relevantOnly,
          if (branch.isNotEmpty) 'branch': branch,
          if (category.isNotEmpty) 'category': category,
          'limit': 20,
        },
      );
      final notices = ((data as List?) ?? const [])
          .map((e) => KuklNotice.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      final batch = _db.batch();
      for (final n in notices) {
        batch.insert('cached_notices', {
          'id': n.id,
          'payload_json': jsonEncode(n.toJson()),
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      await batch.commit(noResult: true);
      await _database.setSyncStamp(noticesSyncKey);
      return CachedResult(
        items: notices,
        lastSyncedAt: await _database.getSyncStamp(noticesSyncKey),
      );
    } on ApiException {
      final rows = await _db.query('cached_notices', orderBy: 'id DESC');
      var all = rows
          .map(
            (r) => KuklNotice.fromJson(
              Map<String, dynamic>.from(
                jsonDecode('${r['payload_json']}') as Map,
              ),
            ),
          )
          .toList();
      if (relevantOnly) {
        all = all
            .where(
              (n) => n.isCitizenRelevant == 1 || n.isCitizenRelevant == null,
            )
            .toList();
      }
      if (branch.isNotEmpty) {
        all = all
            .where(
              (n) =>
                  n.affectedBranches.isEmpty ||
                  n.affectedBranches.contains(branch),
            )
            .toList();
      }
      if (category.isNotEmpty) {
        all = all.where((n) => n.category == category).toList();
      }
      return CachedResult(
        items: all,
        isOffline: true,
        lastSyncedAt: await _database.getSyncStamp(noticesSyncKey),
      );
    }
  }

  Future<CachedResult<HelplineDirectory>> helplines({
    String branch = '',
  }) async {
    final key = 'helplines:$branch';
    try {
      final data = await _client.get(
        '/v1/helplines',
        query: {if (branch.isNotEmpty) 'branch': branch},
      );
      final dir = HelplineDirectory.fromJson(
        Map<String, dynamic>.from((data as Map?) ?? const {}),
      );
      await _database.writeJsonCache(key, jsonEncode(dir.toJson()));
      await _database.setSyncStamp(key);
      return CachedResult(
        items: dir,
        lastSyncedAt: await _database.getSyncStamp(key),
      );
    } on ApiException {
      final cached = await _database.readJsonCache(key);
      if (cached == null) rethrow;
      return CachedResult(
        items: HelplineDirectory.fromJson(
          Map<String, dynamic>.from(jsonDecode(cached) as Map),
        ),
        isOffline: true,
        lastSyncedAt: await _database.getSyncStamp(key),
      );
    }
  }
}

final noticesRepositoryProvider = Provider<NoticesRepository>(
  (ref) => NoticesRepository(
    ref.watch(apiClientProvider),
    ref.watch(appDatabaseProvider),
  ),
);

/// Filter key for [filteredNoticesProvider] (value equality for family).
class NoticesFilter {
  const NoticesFilter({
    this.relevantOnly = true,
    this.branch = '',
    this.category = '',
  });
  final bool relevantOnly;
  final String branch;
  final String category;

  @override
  bool operator ==(Object other) =>
      other is NoticesFilter &&
      other.relevantOnly == relevantOnly &&
      other.branch == branch &&
      other.category == category;

  @override
  int get hashCode => Object.hash(relevantOnly, branch, category);
}

final noticesProvider = FutureProvider<CachedResult<List<KuklNotice>>>((ref) {
  return ref.watch(noticesRepositoryProvider).notices();
});

final filteredNoticesProvider =
    FutureProvider.family<CachedResult<List<KuklNotice>>, NoticesFilter>((
      ref,
      filter,
    ) {
      return ref
          .watch(noticesRepositoryProvider)
          .notices(
            relevantOnly: filter.relevantOnly,
            branch: filter.branch,
            category: filter.category,
          );
    });

final helplinesProvider =
    FutureProvider.family<CachedResult<HelplineDirectory>, String>((
      ref,
      branch,
    ) {
      return ref.watch(noticesRepositoryProvider).helplines(branch: branch);
    });
