import 'package:flutter_test/flutter_test.dart';
import 'package:pani_aayo/core/network/api_models.dart';
import 'package:pani_aayo/core/storage/preferences_service.dart';
import 'package:pani_aayo/core/widget/home_widget_service.dart';

void main() {
  test('buildValues picks soonest window and countdown', () {
    final row = ScheduleRow(
      rowId: 42,
      scheduleId: 7,
      branch: 'Thimi',
      bsMonth: 'Poush',
      areas: 'Bode',
      upcomingWindows: const [
        SupplyWindow(
          bsDate: '2082-09-24',
          adDate: '2025-12-09',
          weekday: 'Tuesday',
          startAt: '05:00',
          endAt: '08:00',
        ),
      ],
      crowdReports6h: CrowdSummary(),
    );
    final values = HomeWidgetService.buildValues(
      [row],
      const AppSettings(),
      now: DateTime(2025, 12, 9, 3),
    );
    expect(values['widget_area'], 'Bode');
    expect(values['widget_branch'], 'Thimi');
    expect(values['widget_countdown'], 'In 2h 0m');
  });

  test('buildValues empty when no window', () {
    expect(
      HomeWidgetService.buildValues(const [], const AppSettings()),
      isEmpty,
    );
  });
}
