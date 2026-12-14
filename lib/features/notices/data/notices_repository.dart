import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_models.dart';

class NoticesRepository {
  NoticesRepository(this._client);
  final ApiClient _client;

  Future<List<KuklNotice>> notices({bool relevantOnly = true}) async {
    final data = await _client.get(
      '/v1/notices',
      query: {'relevant_only': relevantOnly, 'limit': 20},
    );
    return ((data as List?) ?? const [])
        .map((e) => KuklNotice.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<HelplineDirectory> helplines({String branch = ''}) async {
    final data = await _client.get(
      '/v1/helplines',
      query: {if (branch.isNotEmpty) 'branch': branch},
    );
    return HelplineDirectory.fromJson(
      Map<String, dynamic>.from((data as Map?) ?? const {}),
    );
  }
}

final noticesRepositoryProvider = Provider<NoticesRepository>(
  (ref) => NoticesRepository(ref.watch(apiClientProvider)),
);

final noticesProvider = FutureProvider<List<KuklNotice>>((ref) {
  return ref.watch(noticesRepositoryProvider).notices();
});

final helplinesProvider = FutureProvider<HelplineDirectory>((ref) {
  return ref.watch(noticesRepositoryProvider).helplines();
});
