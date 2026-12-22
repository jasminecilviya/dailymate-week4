import 'package:dailymate/models/app_settings.dart';
import 'package:dailymate/models/task.dart';
import 'package:dailymate/services/reminder_service_contract.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records what the app asks the platform to schedule, so a session can check
/// reminders without an Android phone attached.
class RecordingReminderService implements ReminderService {
  final List<String> scheduled = [];
  final List<String> cancelled = [];
  int permissionRequests = 0;
  AppSettings? lastSummary;

  void Function(String taskId)? onTaskTapped;

  @override
  Future<void> initialise({void Function(String taskId)? onTaskTapped}) async {
    this.onTaskTapped = onTaskTapped;
  }

  @override
  Future<void> requestPermission() async => permissionRequests++;

  @override
  Future<void> scheduleTaskReminder(Task task, {required bool enabled}) async {
    if (enabled && !task.completed) {
      scheduled.add(task.id);
    } else {
      cancelled.add(task.id);
    }
  }

  @override
  Future<void> cancelTaskReminder(String taskId) async => cancelled.add(taskId);

  @override
  Future<void> cancelAllTaskReminders() async => cancelled.add('*');

  @override
  Future<void> applyDailySummary(AppSettings settings) async =>
      lastSummary = settings;
}
