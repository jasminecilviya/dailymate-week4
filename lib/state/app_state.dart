import 'package:flutter/foundation.dart';

import '../data/demo_tasks.dart';
import '../data/settings_repository.dart';
import '../data/task_repository.dart';
import '../models/app_settings.dart';
import '../models/task.dart';
import '../models/task_filter.dart';
import '../services/reminder_service.dart';

/// The single source of truth for the app.
///
/// Screens never talk to storage directly: they read tasks and settings from
/// here and call one of the mutation methods, and this class writes the new
/// state back to the phone before telling the UI to rebuild.
class AppState extends ChangeNotifier {
  AppState({
    required this._taskRepository,
    required this._settingsRepository,
    ReminderService? reminders,
  }) : _reminders = reminders ?? reminderService;

  final TaskRepository _taskRepository;
  final SettingsRepository _settingsRepository;
  final ReminderService _reminders;

  List<Task> _tasks = const [];
  AppSettings _settings = const AppSettings();
  bool _isReady = false;

  List<Task> get tasks => List.unmodifiable(_tasks);
  AppSettings get settings => _settings;
  bool get isReady => _isReady;

  /// Reads everything the app needs before the first frame.
  Future<void> load() async {
    _settings = await _settingsRepository.readSettings();
    final stored = await _taskRepository.readTasks();
    if (stored == null && !await _taskRepository.hasSeededDemoTasks()) {
      _tasks = demoTasksFor(DateTime.now());
      await _taskRepository.markDemoTasksSeeded();
      await _taskRepository.writeTasks(_tasks);
    } else {
      _tasks = stored ?? const [];
    }
    _isReady = true;
    notifyListeners();
  }

  // ---------------------------------------------------------------- queries

  /// Tasks due on [day], unfinished first and then by the clock.
  List<Task> tasksForDay(DateTime day) {
    final scheduled = _tasks.where((task) => task.isScheduledOn(day)).toList();
    return _sorted(scheduled);
  }

  List<Task> get todayTasks => tasksForDay(DateTime.now());

  List<Task> filteredTasks(TaskFilter filter) =>
      _sorted(_tasks.where(filter.matches).toList());

  int get completedTodayCount =>
      todayTasks.where((task) => task.completed).length;

  int get todayTaskCount => todayTasks.length;

  /// 0..1 share of today's tasks that are finished.
  double get todayProgress =>
      todayTaskCount == 0 ? 0 : completedTodayCount / todayTaskCount;

  String dailyProgressMessage() {
    if (todayTaskCount == 0) {
      return 'Nothing scheduled yet. Add your first task.';
    }
    if (completedTodayCount == todayTaskCount) {
      return 'Everything done. Enjoy the rest of your day.';
    }
    if (completedTodayCount == 0) {
      return 'A fresh day. Pick one task and start.';
    }
    if (todayProgress >= 0.5) return 'More than halfway there.';
    return 'Keep the momentum going.';
  }

  // -------------------------------------------------------------- mutations

  Future<void> saveTask(Task task) async {
    final existingIndex = _tasks.indexWhere(
      (candidate) => candidate.id == task.id,
    );
    if (existingIndex == -1) {
      _tasks = [..._tasks, task];
    } else {
      _tasks = [..._tasks]..[existingIndex] = task;
    }
    notifyListeners();
    await _persistTasks();
    await _reminders.scheduleTaskReminder(
      task,
      enabled: _settings.taskReminders,
    );
  }

  Future<void> toggleCompleted(Task task) async {
    final toggled = task.toggled();
    final index = _tasks.indexWhere((candidate) => candidate.id == task.id);
    if (index == -1) return;
    _tasks = [..._tasks]..[index] = toggled;
    notifyListeners();
    await _persistTasks();
    await _reminders.scheduleTaskReminder(
      toggled,
      enabled: _settings.taskReminders,
    );
  }

  /// Removes [task] and returns the index it sat at, so the UI can offer undo.
  Future<int> deleteTask(Task task) async {
    final index = _tasks.indexWhere((candidate) => candidate.id == task.id);
    if (index == -1) return -1;
    _tasks = [..._tasks]..removeAt(index);
    notifyListeners();
    await _persistTasks();
    await _reminders.cancelTaskReminder(task.id);
    return index;
  }

  Future<void> restoreTask(Task task, {int? at}) async {
    final restored = [..._tasks];
    final index = at == null || at > restored.length ? restored.length : at;
    restored.insert(index, task);
    _tasks = restored;
    notifyListeners();
    await _persistTasks();
    await _reminders.scheduleTaskReminder(
      task,
      enabled: _settings.taskReminders,
    );
  }

  /// Asks the phone for notification permission, then remembers whether it was
  /// needed so the settings screen can explain itself if it was refused.
  Future<void> requestReminderPermission() => _reminders.requestPermission();

  Future<void> updateSettings(AppSettings settings) async {
    _settings = settings;
    notifyListeners();
    await _settingsRepository.writeSettings(settings);
    await _reminders.applyDailySummary(settings);

    // Every task that is still open gets a reminder, not only today's: a task
    // planned for next week must survive the user flipping the switch off and
    // on again.
    if (settings.taskReminders) {
      for (final task in _tasks.where((task) => !task.completed)) {
        await _reminders.scheduleTaskReminder(task, enabled: true);
      }
    } else {
      await _reminders.cancelAllTaskReminders();
    }
  }

  // ----------------------------------------------------------------- helpers

  List<Task> _sorted(List<Task> input) {
    final sorted = [...input];
    sorted.sort((a, b) {
      if (a.completed != b.completed) return a.completed ? 1 : -1;
      return a.dueAt.compareTo(b.dueAt);
    });
    return List.unmodifiable(sorted);
  }

  Future<void> _persistTasks() => _taskRepository.writeTasks(_tasks);
}
