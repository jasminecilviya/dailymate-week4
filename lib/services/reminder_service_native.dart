import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/app_settings.dart';
import '../models/task.dart';
import 'reminder_service_contract.dart';

/// Real Android notifications: one "due soon" nudge per task plus the optional
/// once-a-day summary. Both are removed again when the user turns them off.
class NativeReminderService implements ReminderService {
  NativeReminderService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  static const _taskChannelId = 'dailymate_task_reminders';
  static const _summaryChannelId = 'dailymate_daily_summary';
  static const _summaryNotificationId = 1000000;

  /// Tasks are reminded this many minutes before they are due.
  static const _leadTime = Duration(minutes: 10);

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  void Function(String taskId)? _onTaskTapped;

  @override
  Future<void> initialise({void Function(String taskId)? onTaskTapped}) async {
    tz_data.initializeTimeZones();
    _onTaskTapped = onTaskTapped;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: (response) {
        final taskId = response.payload;
        if (taskId != null && taskId.isNotEmpty) _onTaskTapped?.call(taskId);
      },
    );
    await _android?.createNotificationChannel(
      const AndroidNotificationChannel(
        _taskChannelId,
        'Task reminders',
        description: 'A nudge shortly before a task is due',
        importance: Importance.high,
      ),
    );
    await _android?.createNotificationChannel(
      const AndroidNotificationChannel(
        _summaryChannelId,
        'Daily summary',
        description: 'One notification a day with the day ahead',
        importance: Importance.defaultImportance,
      ),
    );
  }

  @override
  Future<void> requestPermission() async {
    await _android?.requestNotificationsPermission();
  }

  @override
  Future<void> scheduleTaskReminder(Task task, {required bool enabled}) async {
    await cancelTaskReminder(task.id);
    if (!enabled || task.completed) return;

    final delay = task.dueAt.subtract(_leadTime).difference(DateTime.now());
    if (delay <= Duration.zero) return;

    await _plugin.zonedSchedule(
      id: _notificationIdFor(task.id),
      title: 'Due soon',
      body: task.title,
      scheduledDate: tz.TZDateTime.now(tz.local).add(delay),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _taskChannelId,
          'Task reminders',
          channelDescription: 'A nudge shortly before a task is due',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: task.id,
    );
  }

  @override
  Future<void> cancelTaskReminder(String taskId) =>
      _plugin.cancel(id: _notificationIdFor(taskId));

  @override
  Future<void> cancelAllTaskReminders() async {
    final pending = await _plugin.pendingNotificationRequests();
    for (final request in pending) {
      if (request.id != _summaryNotificationId) {
        await _plugin.cancel(id: request.id);
      }
    }
  }

  @override
  Future<void> applyDailySummary(AppSettings settings) async {
    await _plugin.cancel(id: _summaryNotificationId);
    if (!settings.dailySummary) return;

    final delay = _nextOccurrence(settings.summaryTime)
        .difference(DateTime.now());
    await _plugin.zonedSchedule(
      id: _summaryNotificationId,
      title: 'Good morning, ${settings.userName}',
      body: 'Your daily summary is ready. Take a look at what today holds.',
      scheduledDate: tz.TZDateTime.now(tz.local).add(delay),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _summaryChannelId,
          'Daily summary',
          channelDescription: 'One notification a day with the day ahead',
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  DateTime _nextOccurrence(TimeOfDay time) {
    final now = DateTime.now();
    final today = DateTime(
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    return today.isAfter(now) ? today : today.add(const Duration(days: 1));
  }

  /// Notification ids must be 32-bit ints, so the task's string id is folded
  /// down into a stable number.
  int _notificationIdFor(String taskId) => taskId.hashCode & 0x7fffffff;
}

ReminderService createPlatformReminderService() => NativeReminderService();
