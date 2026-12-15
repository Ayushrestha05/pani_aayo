import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

import '../network/api_models.dart';
import '../storage/preferences_service.dart';
import '../utils/date_formatters.dart';

/// Bridges the soonest upcoming supply window into the Android home-screen
/// widget (`PaniAayoWidgetProvider`). All calls are guarded so desktop/web
/// and tests without the plugin simply no-op.
class HomeWidgetService {
  static const androidName = 'PaniAayoWidgetProvider';

  Future<void> updateFromSchedules(
    List<ScheduleRow> rows,
    AppSettings settings,
  ) async {
    try {
      final next = PaniDateFormatters.soonestWindow(rows);
      final now = DateTime.now();
      final values = <String, String>{
        'widget_updated_at':
            '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
      };
      if (next == null) {
        values.addAll({
          'widget_area': '',
          'widget_branch': '',
          'widget_date': '',
          'widget_time': '',
          'widget_countdown': '',
        });
      } else {
        final status = PaniDateFormatters.formatCountdown(now, next.window);
        final countdown = switch (status.kind) {
          CountdownKind.flowingNow => 'Flowing now',
          CountdownKind.upcoming =>
            'In ${PaniDateFormatters.formatDuration(status.untilStart!)}',
          _ => '',
        };
        values.addAll({
          'widget_area': next.row.areas,
          'widget_branch': next.row.branch,
          'widget_date': PaniDateFormatters.paired(
            bsDate: next.window.bsDate,
            adDate: next.window.adDate,
            bsPrimary: settings.bsPrimary,
            devanagariDigits: settings.useDevanagariDigits,
          ),
          'widget_time': [
            next.window.startAt,
            next.window.endAt ?? '',
          ].where((e) => e.isNotEmpty).join(' – '),
          'widget_countdown': countdown,
        });
      }
      for (final entry in values.entries) {
        await HomeWidget.saveWidgetData<String>(entry.key, entry.value);
      }
      await HomeWidget.updateWidget(androidName: androidName);
    } catch (e) {
      debugPrint('[widget] update skipped: $e');
    }
  }

  /// Pure data builder (unit-testable without the plugin).
  static Map<String, String> buildValues(
    List<ScheduleRow> rows,
    AppSettings settings, {
    DateTime? now,
  }) {
    final at = now ?? DateTime.now();
    final next = PaniDateFormatters.soonestWindow(rows, now: at);
    if (next == null) return const {};
    final status = PaniDateFormatters.formatCountdown(at, next.window);
    return {
      'widget_area': next.row.areas,
      'widget_branch': next.row.branch,
      'widget_date': PaniDateFormatters.paired(
        bsDate: next.window.bsDate,
        adDate: next.window.adDate,
        bsPrimary: settings.bsPrimary,
        devanagariDigits: settings.useDevanagariDigits,
      ),
      'widget_countdown': switch (status.kind) {
        CountdownKind.flowingNow => 'Flowing now',
        CountdownKind.upcoming =>
          'In ${PaniDateFormatters.formatDuration(status.untilStart!)}',
        _ => '',
      },
    };
  }
}

final homeWidgetServiceProvider = Provider<HomeWidgetService>(
  (ref) => HomeWidgetService(),
);
