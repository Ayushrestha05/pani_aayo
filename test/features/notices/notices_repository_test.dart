import 'package:flutter_test/flutter_test.dart';
import 'package:pani_aayo/core/network/api_client.dart';
import 'package:pani_aayo/core/storage/app_database.dart';
import 'package:pani_aayo/features/notices/data/notices_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class FakeApiClient extends ApiClient {
  FakeApiClient() : super('http://test.invalid');
  Object? Function(String path, Map<String, dynamic>? query)? onGet;
  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    final r = onGet?.call(path, query);
    if (r is ApiException) throw r;
    return r;
  }
}

void main() {
  late AppDatabase db;
  late FakeApiClient client;
  late NoticesRepository repo;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    db = await AppDatabase.openInMemory();
    client = FakeApiClient();
    repo = NoticesRepository(client, db);
  });

  tearDown(() async => db.close());

  final noticeJson = {
    'id': 9,
    'url': 'https://kukl.org.np/x',
    'title': 'Tanker notice',
    'date_bs': '1 Poush 2082',
    'category': 'tanker',
    'is_citizen_relevant': 1,
    'affected_branches': ['Thimi'],
    'affected_areas': ['Bode'],
    'summary_en': 'Tankers available',
    'summary_ne': null,
  };

  test('caches notices and falls back offline with local filtering', () async {
    client.onGet = (_, _) => [noticeJson];
    final fresh = await repo.notices();
    expect(fresh.isOffline, isFalse);
    expect(fresh.items.single.id, 9);

    client.onGet = (_, _) =>
        const ApiException('down', kind: ApiErrorKind.network);
    final cached = await repo.notices(category: 'tanker');
    expect(cached.isOffline, isTrue);
    expect(cached.items.single.id, 9);
    expect(cached.lastSyncedAt, isNotNull);

    final filteredOut = await repo.notices(branch: 'Bhaktapur');
    expect(filteredOut.items, isEmpty);
  });

  test('caches helplines in cached_json and falls back offline', () async {
    client.onGet = (_, _) => {
      'contacts': [
        {
          'contact_name': 'A',
          'contact_phone': '9800000000',
          'branch': 'Thimi',
          'zones': ['Z1'],
          'sample_areas': ['Bode'],
        },
      ],
      'tanker_notices': [],
      'supply_disruption_notices': [],
    };
    final fresh = await repo.helplines(branch: 'Thimi');
    expect(fresh.items.contacts.single.contactPhone, '9800000000');

    client.onGet = (_, _) =>
        const ApiException('down', kind: ApiErrorKind.network);
    final cached = await repo.helplines(branch: 'Thimi');
    expect(cached.isOffline, isTrue);
    expect(cached.items.contacts.single.zones, ['Z1']);
  });
}
