import 'package:flutter_test/flutter_test.dart';
import 'package:pani_aayo/core/network/api_client.dart';
import 'package:pani_aayo/core/network/api_models.dart';
import 'package:pani_aayo/core/notifications/push_notification_service.dart';
import 'package:pani_aayo/core/storage/app_database.dart';
import 'package:pani_aayo/core/storage/preferences_service.dart';
import 'package:pani_aayo/features/home/domain/saved_location.dart';
import 'package:pani_aayo/features/settings/data/subscriptions_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FakePush implements PushNotificationService {
  bool failRateLimited = false;
  @override
  Future<void> initialize() async {}
  @override
  Future<String?> getToken() async => 'stub-token';
  @override
  Future<AlertSubscription?> subscribe({
    required String branch,
    required String areaQuery,
    required int leadMinutes,
  }) async {
    if (failRateLimited) {
      throw const ApiException(
        'slow down',
        kind: ApiErrorKind.rateLimited,
        statusCode: 429,
      );
    }
    return null; // stub mode: no server subscription
  }

  @override
  Future<void> unsubscribe(int subscriptionId) async {}
}

void main() {
  late AppDatabase db;
  late _FakePush push;
  late SubscriptionsRepository repo;
  const loc = SavedLocation(id: 7, branch: 'Thimi', areaName: 'Bode');

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    db = await AppDatabase.openInMemory();
    push = _FakePush();
    repo = SubscriptionsRepository(
      db,
      push,
      const AppSettings(leadMinutes: 15),
    );
  });

  tearDown(() async => db.close());

  test(
    'toggle persists in alert_subscriptions (stub mode) and removes',
    () async {
      await repo.subscribeFor(loc);
      final active = await repo.active();
      expect(active, hasLength(1));
      expect(active.single.branch, 'Thimi');
      expect(active.single.areaQuery, 'Bode');
      expect(active.single.leadMinutes, 15);

      await repo.unsubscribeFor(loc);
      expect(await repo.active(), isEmpty);
    },
  );

  test('429 surfaces and does not persist', () async {
    push.failRateLimited = true;
    await expectLater(
      repo.subscribeFor(loc),
      throwsA(
        isA<ApiException>().having(
          (e) => e.isRateLimited,
          'isRateLimited',
          isTrue,
        ),
      ),
    );
    expect(await repo.active(), isEmpty);
  });
}
