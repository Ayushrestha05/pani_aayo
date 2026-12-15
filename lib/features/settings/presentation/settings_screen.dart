import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/notifications/push_notification_service.dart';
import '../../home/data/home_repository.dart' show homeSchedulesProvider;
import '../../../core/storage/preferences_service.dart';
import '../../../l10n/generated/app_localizations.dart';

Future<void> _reschedule(WidgetRef ref) async {
  final rows = ref.read(homeSchedulesProvider).value?.rows ?? const [];
  await ref.read(reminderCoordinatorProvider).reschedule(rows: rows);
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final settings = ref.watch(appSettingsProvider);
    final controller = ref.read(appSettingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l.language, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'en', label: Text('English')),
              ButtonSegment(value: 'ne', label: Text('नेपाली')),
            ],
            selected: {settings.locale.languageCode},
            onSelectionChanged: (s) => controller.setLocale(Locale(s.first)),
          ),
          const SizedBox(height: 24),
          Text(l.themeMode, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<ThemeMode>(
            segments: [
              ButtonSegment(
                value: ThemeMode.system,
                label: Text(l.themeSystem),
              ),
              ButtonSegment(value: ThemeMode.light, label: Text(l.themeLight)),
              ButtonSegment(value: ThemeMode.dark, label: Text(l.themeDark)),
            ],
            selected: {settings.themeMode},
            onSelectionChanged: (s) => controller.setThemeMode(s.first),
          ),
          SwitchListTile(
            title: Text(l.dynamicColor),
            value: settings.useDynamicColor,
            onChanged: controller.setUseDynamicColor,
          ),
          const Divider(),
          Text(
            l.calendarPrimary,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          SegmentedButton<CalendarPrimary>(
            segments: [
              ButtonSegment(
                value: CalendarPrimary.bs,
                label: Text(l.calendarsBs),
              ),
              ButtonSegment(
                value: CalendarPrimary.ad,
                label: Text(l.calendarsAd),
              ),
            ],
            selected: {settings.calendarPrimary},
            onSelectionChanged: (s) => controller.setCalendarPrimary(s.first),
          ),
          SwitchListTile(
            title: Text(l.devanagariDigits),
            value: settings.useDevanagariDigits,
            onChanged: controller.setUseDevanagariDigits,
          ),
          const Divider(),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.waterReminders),
            subtitle: Text(l.waterRemindersHint),
            value: settings.remindersEnabled,
            onChanged: (v) async {
              await controller.setRemindersEnabled(v);
              if (v) {
                await ref
                    .read(localReminderServiceProvider)
                    .requestPermission();
              }
              await _reschedule(ref);
            },
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final preset in ReminderPreset.values)
                FilterChip(
                  label: Text(switch (preset) {
                    ReminderPreset.fifteenMin => l.reminder15Min,
                    ReminderPreset.oneHour => l.reminder1Hour,
                    ReminderPreset.eveningBefore => l.reminderEveningBefore,
                  }),
                  selected: settings.reminderPresets.contains(preset),
                  onSelected: (_) async {
                    await controller.toggleReminderPreset(preset);
                    await _reschedule(ref);
                  },
                ),
            ],
          ),
          if (kDebugMode) ...[
            const Divider(),
            Text('${l.apiBaseUrl}: ${ref.watch(apiBaseUrlProvider)}'),
            const SizedBox(height: 8),
            _ApiOverrideField(initial: settings.apiBaseUrlOverride ?? ''),
          ],
        ],
      ),
    );
  }
}

class _ApiOverrideField extends ConsumerStatefulWidget {
  const _ApiOverrideField({required this.initial});
  final String initial;
  @override
  ConsumerState<_ApiOverrideField> createState() => _ApiOverrideFieldState();
}

class _ApiOverrideFieldState extends ConsumerState<_ApiOverrideField> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            decoration: InputDecoration(
              labelText: l.apiBaseUrl,
              hintText: l.apiBaseUrlHint,
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        const SizedBox(width: 8),
        FilledButton(
          onPressed: () => ref
              .read(appSettingsProvider.notifier)
              .setApiBaseUrlOverride(_controller.text),
          child: Text(l.saveArea),
        ),
      ],
    );
  }
}
