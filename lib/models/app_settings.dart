import 'package:material_ui/material_ui.dart';

/// Which theme the user picked in Settings.
enum ThemePreference {
  system('System', 'Follow the phone setting'),
  light('Light', 'Bright surfaces, dark text'),
  dark('Dark', 'Soft dark surfaces, light text');

  const ThemePreference(this.label, this.hint);

  final String label;
  final String hint;

  ThemeMode get mode => switch (this) {
    ThemePreference.system => ThemeMode.system,
    ThemePreference.light => ThemeMode.light,
    ThemePreference.dark => ThemeMode.dark,
  };

  static ThemePreference fromStorage(Object? value) {
    return values.firstWhere(
      (preference) => preference.name == value,
      orElse: () => ThemePreference.system,
    );
  }
}

/// Everything the Settings screen can change, stored on the device so the app
/// opens exactly the way the user left it.
@immutable
class AppSettings {
  const AppSettings({
    this.theme = ThemePreference.system,
    this.taskReminders = true,
    this.dailySummary = true,
    this.summaryTime = const TimeOfDay(hour: 8, minute: 0),
    this.startWeekOn = DateTime.monday,
    this.userName = 'Jasmine',
  });

  final ThemePreference theme;

  /// Remind the user shortly before a task is due.
  final bool taskReminders;

  /// One notification a morning with the day ahead.
  final bool dailySummary;
  final TimeOfDay summaryTime;

  /// [DateTime.monday] or [DateTime.sunday], used to label the week.
  final int startWeekOn;
  final String userName;

  bool get weekStartsOnSunday => startWeekOn == DateTime.sunday;

  AppSettings copyWith({
    ThemePreference? theme,
    bool? taskReminders,
    bool? dailySummary,
    TimeOfDay? summaryTime,
    int? startWeekOn,
    String? userName,
  }) {
    return AppSettings(
      theme: theme ?? this.theme,
      taskReminders: taskReminders ?? this.taskReminders,
      dailySummary: dailySummary ?? this.dailySummary,
      summaryTime: summaryTime ?? this.summaryTime,
      startWeekOn: startWeekOn ?? this.startWeekOn,
      userName: userName ?? this.userName,
    );
  }

  Map<String, Object?> toJson() => {
    'theme': theme.name,
    'taskReminders': taskReminders,
    'dailySummary': dailySummary,
    'summaryTime': _formatTime(summaryTime),
    'startWeekOn': startWeekOn,
    'userName': userName,
  };

  factory AppSettings.fromJson(Map<String, Object?> json) {
    return AppSettings(
      theme: ThemePreference.fromStorage(json['theme']),
      taskReminders: json['taskReminders'] as bool? ?? true,
      dailySummary: json['dailySummary'] as bool? ?? true,
      summaryTime:
          _parseTime(json['summaryTime'] as String?) ??
          const TimeOfDay(hour: 8, minute: 0),
      startWeekOn: json['startWeekOn'] as int? ?? DateTime.monday,
      userName: (json['userName'] as String?)?.trim().isNotEmpty == true
          ? json['userName'] as String
          : 'Jasmine',
    );
  }

  static String _formatTime(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

  static TimeOfDay? _parseTime(String? value) {
    if (value == null) return null;
    final parts = value.split(':');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }
}
