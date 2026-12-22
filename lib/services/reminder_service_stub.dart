import '../models/app_settings.dart';
import '../models/task.dart';
import 'reminder_service_contract.dart';

/// Used on the web build and in tests, where scheduling system notifications
/// is not available. Everything still works, it just does not buzz.
class NoopReminderService implements ReminderService {
  @override
  Future<void> initialise({void Function(String taskId)? onTaskTapped}) async {}

  @override
  Future<void> requestPermission() async {}

  @override
  Future<void> scheduleTaskReminder(Task task, {required bool enabled}) async {}

  @override
  Future<void> cancelTaskReminder(String taskId) async {}

  @override
  Future<void> cancelAllTaskReminders() async {}

  @override
  Future<void> applyDailySummary(AppSettings settings) async {}
}

ReminderService createPlatformReminderService() => NoopReminderService();
