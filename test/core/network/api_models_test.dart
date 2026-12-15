import 'package:flutter_test/flutter_test.dart';
import 'package:pani_aayo/core/network/api_models.dart';

void main() {
  group('ScheduleRow round-trip', () {
    final fixture = <String, dynamic>{
      'row_id': 42,
      'schedule_id': 7,
      'branch': 'Mahankalchaur',
      'bs_year': 2082,
      'bs_month': 'Mangsir',
      'zone': 'Zone A',
      'areas': 'Thimi, Bode',
      'days_raw': '1, 15',
      'days': [1, 15],
      'weekdays': ['Sunday'],
      'time_raw': '5-8 AM',
      'contact_name': 'Ram',
      'contact_phone': '9800000000',
      'remarks': '',
      'verification_status': 'verified',
      'upcoming_windows': [
        {
          'bs_date': '24 Mangsir 2082',
          'ad_date': '2025-12-09',
          'weekday': 'Monday',
          'start_at': '05:00',
          'end_at': '08:00',
          'time_raw': '5-8 AM',
        },
      ],
      'crowd_reports_6h': {'water_flowing': 3, 'dry_tap': 1},
    };

    test('parses nested window + crowd summary', () {
      final row = ScheduleRow.fromJson(fixture);
      expect(row.rowId, 42);
      expect(row.nextWindow?.adDate, '2025-12-09');
      expect(row.crowdReports6h.waterFlowing, 3);
      expect(row.days, [1, 15]);
    });

    test('toJson round-trips', () {
      final row = ScheduleRow.fromJson(fixture);
      expect(row.toJson(), fixture);
      expect(ScheduleRow.fromJson(row.toJson()).toJson(), fixture);
    });
  });

  test('BranchInfo with null latest_schedule', () {
    final b = BranchInfo.fromJson({
      'branch': 'Patan',
      'latest_schedule': null,
      'row_count': 0,
    });
    expect(b.latestSchedule, isNull);
    expect(b.toJson()['latest_schedule'], isNull);
  });

  test('NearbyZone with null schedule_row and lat/lng', () {
    final z = NearbyZone.fromJson({
      'branch': 'Bhaktapur',
      'zone': '',
      'distance_m': 120.5,
      'matched_area': {
        'id': 1,
        'branch': 'Bhaktapur',
        'name_ne': 'ठिमी',
        'name_en': 'Thimi',
        'lat': 27.67,
        'lng': 85.37,
        'geocode_source': 'osm',
        'geocode_confidence': 0.9,
      },
      'schedule_row': null,
    });
    expect(z.matchedArea.nameNe, 'ठिमी');
    expect(z.scheduleRow, isNull);
    expect(NearbyZone.fromJson(z.toJson()).distanceM, 120.5);
  });

  test('KuklNotice tolerates null summary/category', () {
    final n = KuklNotice.fromJson({
      'id': 9,
      'url': 'https://kukl.org.np/x',
      'title': 'Notice',
      'date_bs': '1 Poush 2082',
      'category': null,
      'is_citizen_relevant': 1,
      'affected_branches': ['Thimi'],
      'affected_areas': [],
      'summary_en': null,
      'summary_ne': null,
    });
    expect(n.summaryEn, isNull);
    expect(n.toJson()['summary_ne'], isNull);
  });

  test('TapReport status mapping + round-trip', () {
    final r = TapReport.fromJson({
      'id': 5,
      'branch': 'Thimi',
      'area': 'Bode',
      'zone': 'Z1',
      'status': 'dry_tap',
      'note': 'no water',
      'reported_at': '2025-12-09 06:00:00',
    });
    expect(r.status, TapStatus.dryTap);
    expect(TapReport.fromJson(r.toJson()).toJson(), r.toJson());
  });

  test('HelplineDirectory + AlertSubscription create payload', () {
    final h = HelplineDirectory.fromJson({
      'contacts': [
        {
          'contact_name': 'A',
          'contact_phone': '123',
          'branch': 'Thimi',
          'zones': [],
          'sample_areas': [],
        },
      ],
      'tanker_notices': [],
      'supply_disruption_notices': [],
    });
    expect(h.contacts.single.contactPhone, '123');

    const sub = AlertSubscription(
      id: 0,
      channel: 'fcm',
      target: 'tok',
      branch: 'Thimi',
      leadMinutes: 15,
    );
    expect(sub.toCreateJson()['lead_minutes'], 15);
    expect(sub.toCreateJson()['notify_notices'], isTrue);
  });
  test('BranchReliability parses nullable analytics fields', () {
    final b = BranchReliability.fromJson({
      'branch': 'Thimi',
      'schedules_count': 12,
      'active_rows': 30,
      'total_rows': 340,
      'avg_supply_days_per_month': 8.5,
      'avg_interval_days': null,
      'dry_season_avg_days': 4.25,
      'monsoon_avg_days': null,
      'latest_schedule_id': 9,
      'latest_bs_year': 2082,
      'latest_bs_month': 'Poush',
      'latest_bs_month_num': 9,
    });
    expect(b.branch, 'Thimi');
    expect(b.avgSupplyDaysPerMonth, 8.5);
    expect(b.avgIntervalDays, isNull);
    expect(b.drySeasonAvgDays, 4.25);
    expect(BranchReliability.fromJson(b.toJson()).toJson(), b.toJson());
  });

  test('AreaHistory + ScheduleDiff parse nested shapes', () {
    final h = AreaHistory.fromJson({
      'branch': 'Thimi',
      'query': 'Bode',
      'history': [
        {
          'bs_year': 2082,
          'bs_month': 'Poush',
          'bs_month_num': 9,
          'schedules_count': 1,
          'rows_count': 3,
          'avg_interval_days': 3.0,
        },
      ],
      'crowd': {
        'water_flowing': 8,
        'dry_tap': 2,
        'total': 10,
        'water_flowing_ratio': 0.8,
      },
    });
    expect(h.history.single.bsMonth, 'Poush');
    expect(h.crowd.waterFlowingRatio, 0.8);
    expect(AreaHistory.fromJson(h.toJson()).toJson(), h.toJson());

    final d = ScheduleDiff.fromJson({
      'branch': 'Thimi',
      'latest': {
        'schedule_id': 9,
        'title': 'Poush',
        'bs_year': 2082,
        'bs_month': 'Poush',
        'bs_month_num': 9,
      },
      'previous': null,
      'added_areas': ['Bode'],
      'removed_areas': [],
      'changed_rows': [
        {
          'zone': 'Z1',
          'areas': 'Bode',
          'before': {
            'days': [1],
            'weekdays': [],
            'time_raw': '5-8 AM',
          },
          'after': {
            'days': [5],
            'weekdays': ['Sunday'],
            'time_raw': '6-9 AM',
          },
        },
      ],
    });
    expect(d.latest?.scheduleId, 9);
    expect(d.previous, isNull);
    expect(d.changedRows.single.after.days, [5]);
    expect(ScheduleDiff.fromJson(d.toJson()).toJson(), d.toJson());
  });
}
