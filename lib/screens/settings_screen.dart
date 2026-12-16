import 'package:material_ui/material_ui.dart';

import '../app_info.dart';
import '../models/app_settings.dart';
import '../services/reminder_service.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';
import '../widgets/settings_rows.dart';

/// Screen 5: notifications, appearance and general preferences.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final settings = state.settings;
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        toolbarHeight: 64,
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
        children: [
          Text(
            'Make DailyMate work for you.',
            style: textTheme.headlineSmall?.copyWith(fontSize: 22),
          ),
          const SizedBox(height: 6),
          Text(
            'Reminders, look and feel, and the small details.',
            style: textTheme.bodyMedium?.copyWith(color: palette.muted),
          ),
          const SizedBox(height: 24),
          SettingsSection(
            title: 'Notifications',
            children: [
              SettingsToggleRow(
                title: 'Task reminders',
                subtitle: 'Get alerts before a task is due',
                value: settings.taskReminders,
                onChanged: (value) async {
                  if (value) await reminderService.requestPermission();
                  await state.updateSettings(
                    settings.copyWith(taskReminders: value),
                  );
                },
              ),
              SettingsToggleRow(
                title: 'Daily summary',
                subtitle: 'A quick look at the day ahead',
                value: settings.dailySummary,
                onChanged: (value) async {
                  if (value) await reminderService.requestPermission();
                  await state.updateSettings(
                    settings.copyWith(dailySummary: value),
                  );
                },
              ),
              SettingsValueRow(
                title: 'Summary time',
                subtitle: settings.dailySummary
                    ? 'Every morning'
                    : 'Turn the daily summary on first',
                value: Dates.clock(settings.summaryTime),
                onTap: settings.dailySummary
                    ? () => _pickSummaryTime(context, state, settings)
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 22),
          SettingsSection(
            title: 'Appearance',
            children: [
              SettingsValueRow(
                title: 'Theme',
                subtitle: settings.theme.hint,
                value: settings.theme.label,
                onTap: () => _pickTheme(context, state, settings),
              ),
            ],
          ),
          const SizedBox(height: 22),
          SettingsSection(
            title: 'General',
            children: [
              SettingsValueRow(
                title: 'Your name',
                subtitle: 'Shown in the greeting',
                value: settings.userName,
                onTap: () => _editName(context, state, settings),
              ),
              SettingsValueRow(
                title: 'Start week on',
                value: settings.weekStartsOnSunday ? 'Sunday' : 'Monday',
                onTap: () => _pickWeekStart(context, state, settings),
              ),
              SettingsLinkRow(
                title: 'About DailyMate',
                subtitle: 'Version ${AppInfo.version}',
                leadingIcon: Icons.info_outline_rounded,
                onTap: () => Navigator.of(context).pushNamed('/about'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _pickTheme(
    BuildContext context,
    AppState state,
    AppSettings settings,
  ) async {
    final chosen = await showModalBottomSheet<ThemePreference>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Theme',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            for (final preference in ThemePreference.values)
              _ChoiceTile(
                title: preference.label,
                subtitle: preference.hint,
                selected: preference == settings.theme,
                onTap: () => Navigator.of(context).pop(preference),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (chosen != null) {
      await state.updateSettings(settings.copyWith(theme: chosen));
    }
  }

  Future<void> _pickSummaryTime(
    BuildContext context,
    AppState state,
    AppSettings settings,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: settings.summaryTime,
      helpText: 'Daily summary time',
    );
    if (picked != null) {
      await state.updateSettings(settings.copyWith(summaryTime: picked));
    }
  }

  Future<void> _pickWeekStart(
    BuildContext context,
    AppState state,
    AppSettings settings,
  ) async {
    final chosen = await showDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Start week on'),
        children: [
          _ChoiceTile(
            title: 'Monday',
            selected: settings.startWeekOn == DateTime.monday,
            onTap: () => Navigator.of(context).pop(DateTime.monday),
          ),
          _ChoiceTile(
            title: 'Sunday',
            selected: settings.startWeekOn == DateTime.sunday,
            onTap: () => Navigator.of(context).pop(DateTime.sunday),
          ),
        ],
      ),
    );
    if (chosen != null) {
      await state.updateSettings(settings.copyWith(startWeekOn: chosen));
    }
  }

  Future<void> _editName(
    BuildContext context,
    AppState state,
    AppSettings settings,
  ) async {
    final controller = TextEditingController(text: settings.userName);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Your name'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          maxLength: 24,
          decoration: const InputDecoration(
            hintText: 'Jasmine',
            counterText: '',
          ),
          onSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    final trimmed = name?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      await state.updateSettings(settings.copyWith(userName: trimmed));
    }
  }
}

/// A single choice row inside a picker sheet or dialog.
class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ListTile(
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: Icon(
        selected ? Icons.check_circle_rounded : Icons.circle_outlined,
        color: selected ? palette.primary : palette.border,
        size: 22,
      ),
      onTap: onTap,
    );
  }
}
