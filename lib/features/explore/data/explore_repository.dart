import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_models.dart';
import '../../../core/storage/app_database.dart';

class ExploreRepository {
  ExploreRepository(this._client, [this._database]);
  final ApiClient _client;
  final AppDatabase? _database;

  static const _branchesCacheKey = 'branches';

  Future<List<AreaInfo>> searchAreas(String q, {String branch = ''}) async {
    final data = await _client.get(
      '/v1/areas',
      query: {'q': q, if (branch.isNotEmpty) 'branch': branch, 'limit': 30},
    );
    return ((data as List?) ?? const [])
        .map((e) => AreaInfo.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<NearbyZone>> nearby(
    double lat,
    double lng, {
    double radiusKm = 2.0,
    int limit = 5,
  }) async {
    final data = await _client.get(
      '/v1/nearby',
      query: {
        'lat': lat,
        'lng': lng,
        'radius_km': radiusKm,
        'limit': limit,
        'include_schedules': true,
      },
    );
    return ((data as List?) ?? const [])
        .map((e) => NearbyZone.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  /// Branches from `/v1/branches`, cached in `cached_json` for offline use.
  Future<List<BranchInfo>> branches() async {
    try {
      final data = await _client.get('/v1/branches');
      final branches = ((data as List?) ?? const [])
          .map((e) => BranchInfo.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      await _database?.writeJsonCache(
        _branchesCacheKey,
        jsonEncode(branches.map((b) => b.toJson()).toList()),
      );
      return branches;
    } on ApiException {
      final cached = await _database?.readJsonCache(_branchesCacheKey);
      if (cached == null) rethrow;
      return ((jsonDecode(cached) as List?) ?? const [])
          .map((e) => BranchInfo.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
  }

  Future<List<ScheduleRow>> schedulesForArea(
    String areaQuery, {
    String branch = '',
  }) async {
    final data = await _client.get(
      '/v1/schedules/current',
      query: {'area': areaQuery, if (branch.isNotEmpty) 'branch': branch},
    );
    return ((data as List?) ?? const [])
        .map((e) => ScheduleRow.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}

final exploreRepositoryProvider = Provider<ExploreRepository>(
  (ref) => ExploreRepository(
    ref.watch(apiClientProvider),
    ref.watch(appDatabaseProvider),
  ),
);

final branchesProvider = FutureProvider<List<BranchInfo>>((ref) {
  return ref.watch(exploreRepositoryProvider).branches();
});
