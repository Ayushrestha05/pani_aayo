import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_models.dart';

class ExploreRepository {
  ExploreRepository(this._client);
  final ApiClient _client;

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
      query: {'lat': lat, 'lng': lng, 'radius_km': radiusKm, 'limit': limit},
    );
    return ((data as List?) ?? const [])
        .map((e) => NearbyZone.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<BranchInfo>> branches() async {
    final data = await _client.get('/v1/branches');
    return ((data as List?) ?? const [])
        .map((e) => BranchInfo.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}

final exploreRepositoryProvider = Provider<ExploreRepository>(
  (ref) => ExploreRepository(ref.watch(apiClientProvider)),
);
