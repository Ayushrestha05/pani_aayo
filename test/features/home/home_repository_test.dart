import 'package:flutter_test/flutter_test.dart';
import 'package:pani_aayo/core/network/api_client.dart';
import 'package:pani_aayo/core/network/api_models.dart';
import 'package:pani_aayo/core/storage/app_database.dart';
import 'package:pani_aayo/features/home/data/home_repository.dart';
import 'package:pani_aayo/features/home/domain/saved_location.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class FakeApiClient extends ApiClient {
  FakeApiClient() : super('http://test.invalid');
  Object? Function(String path, Map<String, dynamic>? query)? onGet;
  Object? Function(String path, Map<String, dynamic> body)? onPost;

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    final r = onGet?.call(path, query);
    if (r is Exception) throw r;
    if (r is ApiException) throw r;
    return r;
  }

  @override
  Future<dynamic> post(String path, Map<String, dynamic> body) async {
    final r = onPost?.call(path, body);
    if (r is ApiException) throw r;
    if (r is Exception) throw r;
    return r;
  }
}

Map<String, dynamic> rowJson(int id) => {
  'row_id': id,
  'schedule_id': 7,
  'branch': 'Thimi',
  'bs_year': 2082,
  'bs_month': 'Poush',
  'zone': 'Z1',
  'areas': 'Bode',
  'days_raw': '',
  'days': [1],
  'weekdays': [],
  'time_raw': '5-8 AM',
  'contact_name': '',
  'contact_phone': '',
  'remarks': '',
  'verification_status': 'verified',
  'upcoming_windows': [
    {
      'bs_date': '2082-09-24',
      'ad_date': '2025-12-09',
      'weekday': 'Tuesday',
      'start_at': '2025-12-09T05:00:00+05:45',
      'end_at': '2025-12-09T08:00:00+05:45',
      'time_raw': '5-8 AM',
    },
  ],
  'crowd_reports_6h': {'water_flowing': 2, 'dry_tap': 0},
};

void main() {
  late AppDatabase db;
  late FakeApiClient client;
  late HomeRepository repo;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    db = await AppDatabase.openInMemory();
    client = FakeApiClient();
    repo = HomeRepository(client, db);
  });

  tearDown(() async => db.close());

  test('deduplicates rows shared across saved areas', () async {
    client.onGet = (_, _) => [rowJson(42)];
    final result = await repo.schedulesForSavedLocations(const [
      SavedLocation(branch: 'Thimi', areaName: 'Bode'),
      SavedLocation(branch: 'Thimi', areaName: 'Thimi'),
    ]);
    expect(result.rows, hasLength(1));
    expect(result.isOffline, isFalse);
    expect(result.lastSyncedAt, isNotNull);
  });

  test('offline fallback returns cached rows', () async {
    client.onGet = (_, _) => [rowJson(42)];
    await repo.schedulesForArea('Bode');
    client.onGet = (_, _) =>
        const ApiException('down', kind: ApiErrorKind.network);
    final rows = await repo.schedulesForArea('Bode');
    expect(rows, hasLength(1));
    final result = await repo.schedulesForSavedLocations(const [
      SavedLocation(branch: 'Thimi', areaName: 'Bode'),
    ]);
    expect(result.isOffline, isTrue);
    expect(result.rows.single.rowId, 42);
  });

  test('queues tap report on HTTP 429 and flushes on sync', () async {
    client.onPost = (_, _) => const ApiException(
      'slow down',
      kind: ApiErrorKind.rateLimited,
      statusCode: 429,
    );
    final sent = await repo.reportTap(
      branch: 'Thimi',
      area: 'Bode',
      status: TapStatus.waterFlowing,
    );
    expect(sent, isFalse);
    expect(await repo.pendingReportsCount(), 1);

    client.onPost = (_, _) => {'id': 1};
    expect(await repo.syncPendingReports(), 1);
    expect(await repo.pendingReportsCount(), 0);
  });

  test('queues tap report offline too', () async {
    client.onPost = (_, _) =>
        const ApiException('down', kind: ApiErrorKind.network);
    final sent = await repo.reportTap(
      branch: 'Thimi',
      area: 'Bode',
      status: TapStatus.dryTap,
    );
    expect(sent, isFalse);
    expect(await repo.pendingReportsCount(), 1);
  });
}
