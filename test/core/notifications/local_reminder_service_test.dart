import 'package:flutter_test/flutter_test.dart';
import 'package:pani_aayo/core/network/api_models.dart';
import 'package:pani_aayo/core/notifications/push_notification_service.dart';
import 'package:pani_aayo/core/storage/preferences_service.dart';

ScheduleRow _row(int id, String adDate, String start) => ScheduleRow(
  rowId: id,
  scheduleId: 1,
  branch: 'Thimi',
  bsMonth: 'Poush',
  areas: 'Bode',
  timeRaw: '5-8 AM',
  upcomingWindows: [
    SupplyWindow(
      bsDate: '2082-09-25',
      adDate: adDate,
      weekday: 'Thursday',
      startAt: start,
      endAt: '08:00',
    ),
  ],
  crowdReports6h: const CrowdSummary(),
);

void main() {
  final now = DateTime(2025, 12, 7, 10);
  const settings = AppSettings(
    remindersEnabled: true,
    reminderPresets: {
      ReminderPreset.fifteenMin,
      ReminderPreset.oneHour,
      ReminderPreset.eveningBefore,
    },
  );

  test('plans 15m, 1h and evening-before (8 PM previous day) fire times', () {
    final planned = ReminderPlanner.plan(
      rows: [_row(42, '2025-12-09', '05:00')],
      settings: settings,
      now: now,
    );
    final byPreset = {for (final p in planned) p.preset: p};
    expect(
      byPreset[ReminderPreset.fifteenMin]?.at,
      DateTime(2025, 12, 9, 4, 45),
    );
    expect(byPreset[ReminderPreset.oneHour]?.at, DateTime(2025, 12, 9, 4));
    expect(
      byPreset[ReminderPreset.eveningBefore]?.at,
      DateTime(2025, 12, 8, 20),
    );
    // Deterministic ids: rowId*100 + windowIndex*10 + presetIndex.
    expect(byPreset[ReminderPreset.fifteenMin]?.id, 4200);
    expect(byPreset[ReminderPreset.eveningBefore]?.id, 4202);
  });

  test('disabled reminders plan nothing', () {
    final planned = ReminderPlanner.plan(
      rows: [_row(1, '2025-12-09', '05:00')],
      settings: settings.copyWith(remindersEnabled: false),
      now: now,
    );
    expect(planned, isEmpty);
  });

  test('past fire times are skipped', () {
    final planned = ReminderPlanner.plan(
      rows: [_row(1, '2025-12-07', '11:00')],
      settings: settings.copyWith(reminderPresets: {ReminderPreset.oneHour}),
      now: DateTime(2025, 12, 7, 10, 30),
    );
    expect(planned, isEmpty);
  });

  test('eveningBefore across month boundary', () {
    expect(
      ReminderPlanner.fireTime(
        DateTime(2026, 1, 1, 6),
        ReminderPreset.eveningBefore,
      ),
      DateTime(2025, 12, 31, 20),
    );
  });
}
