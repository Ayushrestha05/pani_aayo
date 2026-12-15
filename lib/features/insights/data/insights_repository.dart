import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_models.dart';
import '../../../core/storage/app_database.dart';
import '../../notices/data/notices_repository.dart' show CachedResult;

class InsightsRepository {
  InsightsRepository(this._client, this._database);
  final ApiClient _client;
  final AppDatabase _database;

  Future<CachedResult<T>> _cached<T>(
    String cacheKey,
    Future<dynamic> Function() fetch,
    T Function(dynamic json) parse,
  ) async {
    try {
      final data = await fetch();
      await _database.writeJsonCache(cacheKey, jsonEncode(data));
      return CachedResult(items: parse(data));
    } on ApiException {
      final cached = await _database.readJsonCache(cacheKey);
      if (cached == null) rethrow;
      return CachedResult(items: parse(jsonDecode(cached)), isOffline: true);
    }
  }

  Future<CachedResult<List<BranchReliability>>> branchReliability() async {
    return _cached<List<BranchReliability>>(
      'analytics_branches',
      () => _client.get('/v1/analytics/branches'),
      (json) => ((json as List?) ?? const [])
          .map(
            (e) =>
                BranchReliability.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList(),
    );
  }

  Future<CachedResult<AreaHistory>> areaHistory(
    String query, {
    String branch = '',
  }) async {
    return _cached<AreaHistory>(
      'analytics_area:$branch:$query',
      () => _client.get(
        '/v1/analytics/area',
        query: {'q': query, if (branch.isNotEmpty) 'branch': branch},
      ),
      (json) => AreaHistory.fromJson(Map<String, dynamic>.from(json as Map)),
    );
  }

  Future<CachedResult<ScheduleDiff>> scheduleDiff(String branch) async {
    return _cached<ScheduleDiff>(
      'analytics_diff:$branch',
      () => _client.get('/v1/analytics/diff', query: {'branch': branch}),
      (json) => ScheduleDiff.fromJson(Map<String, dynamic>.from(json as Map)),
    );
  }
}

final insightsRepositoryProvider = Provider<InsightsRepository>(
  (ref) => InsightsRepository(
    ref.watch(apiClientProvider),
    ref.watch(appDatabaseProvider),
  ),
);

final branchReliabilityProvider =
    FutureProvider<CachedResult<List<BranchReliability>>>((ref) {
      return ref.watch(insightsRepositoryProvider).branchReliability();
    });

class AreaHistoryKey {
  const AreaHistoryKey(this.query, {this.branch = ''});
  final String query;
  final String branch;
  @override
  bool operator ==(Object other) =>
      other is AreaHistoryKey && other.query == query && other.branch == branch;
  @override
  int get hashCode => Object.hash(query, branch);
}

final areaHistoryProvider =
    FutureProvider.family<CachedResult<AreaHistory>, AreaHistoryKey>((
      ref,
      key,
    ) {
      return ref
          .watch(insightsRepositoryProvider)
          .areaHistory(key.query, branch: key.branch);
    });

final scheduleDiffProvider =
    FutureProvider.family<CachedResult<ScheduleDiff>, String>((ref, branch) {
      return ref.watch(insightsRepositoryProvider).scheduleDiff(branch);
    });
