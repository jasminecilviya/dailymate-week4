import '../models/app_settings.dart';
import '../models/task.dart';

/// Reminders are the one part of DailyMate that needs Android APIs, so the
/// rest of the app only ever talks to this interface. The web preview and
/// tests get a no-op implementation; Android gets real local notifications.
abstract class ReminderService {
  /// [onTaskTapped] fires when the user taps a reminder, with the id of the
  /// task it was about, so the app can open that task instead of the home tab.
  Future<void> initialise({void Function(String taskId)? onTaskTapped});

  /// Asks the phone for permission to post notifications (Android 13+).
  Future<void> requestPermission();

  /// Schedules (or reschedules) the "due soon" reminder for [task].
  Future<void> scheduleTaskReminder(Task task, {required bool enabled});

  Future<void> cancelTaskReminder(String taskId);

  Future<void> cancelAllTaskReminders();

  /// Keeps the once-a-day summary notification in sync with Settings.
  Future<void> applyDailySummary(AppSettings settings);
}
