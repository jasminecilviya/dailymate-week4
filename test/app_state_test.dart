import 'package:dailymate/data/settings_repository.dart';
import 'package:dailymate/data/task_repository.dart';
import 'package:dailymate/models/app_settings.dart';
import 'package:dailymate/models/task.dart';
import 'package:dailymate/models/task_category.dart';
import 'package:dailymate/models/task_filter.dart';
import 'package:dailymate/services/reminder_service_stub.dart';
import 'package:dailymate/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppState state;

  AppState buildState() => AppState(
    taskRepository: TaskRepository(),
    settingsRepository: SettingsRepository(),
    reminders: NoopReminderService(),
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    state = buildState();
    await state.load();
  });

  Task newTask(String title, {DateTime? dueAt, bool completed = false}) {
    final due = dueAt ?? DateTime.now().add(const Duration(hours: 2));
    return Task(
      id: 'task-$title',
      title: title,
      dueAt: due,
      category: TaskCategory.work,
      createdAt: DateTime.now(),
      completed: completed,
      completedAt: completed ? DateTime.now() : null,
    );
  }

  group('first launch', () {
    test('seeds the sample day and reports progress', () {
      expect(state.todayTasks, hasLength(6));
      expect(state.completedTodayCount, 2);
      expect(state.todayProgress, closeTo(2 / 6, 0.0001));
    });
  });

  group('tasks', () {
    test('saveTask writes the task so it survives a restart', () async {
      await state.saveTask(newTask('Call the bank'));

      final reopened = buildState();
      await reopened.load();

      expect(
        reopened.tasks.map((task) => task.title),
        contains('Call the bank'),
      );
    });

    test('toggleCompleted updates progress and is persisted', () async {
      final pending = state.todayTasks.firstWhere((task) => !task.completed);
      final before = state.completedTodayCount;

      await state.toggleCompleted(pending);

      expect(state.completedTodayCount, before + 1);
      expect(
        state.tasks.firstWhere((task) => task.id == pending.id).completed,
        isTrue,
      );

      final reopened = buildState();
      await reopened.load();
      expect(
        reopened.tasks.firstWhere((task) => task.id == pending.id).completed,
        isTrue,
      );

      await state.toggleCompleted(
        state.tasks.firstWhere((task) => task.id == pending.id),
      );
      expect(state.completedTodayCount, before);
    });

    test('delete returns the old position so undo can restore it', () async {
      final target = state.tasks[2];
      final index = await state.deleteTask(target);

      expect(state.tasks.any((task) => task.id == target.id), isFalse);
      expect(index, 2);

      await state.restoreTask(target, at: index);
      expect(state.tasks[2].id, target.id);
    });

    test('filters split pending and completed', () {
      expect(state.filteredTasks(TaskFilter.all), hasLength(6));
      expect(state.filteredTasks(TaskFilter.pending), hasLength(4));
      expect(state.filteredTasks(TaskFilter.completed), hasLength(2));
    });

    test('completion is kept after an edit', () async {
      final done = state.tasks.firstWhere((task) => task.completed);
      await state.saveTask(done.copyWith(title: 'Renamed'));

      expect(
        state.tasks.firstWhere((task) => task.id == done.id).completed,
        isTrue,
      );
      expect(
        state.tasks.firstWhere((task) => task.id == done.id).title,
        'Renamed',
      );
    });
  });

  group('settings', () {
    test('choices are stored on the device', () async {
      await state.updateSettings(
        state.settings.copyWith(
          theme: ThemePreference.dark,
          taskReminders: false,
          userName: 'Sam',
        ),
      );

      final reopened = buildState();
      await reopened.load();

      expect(reopened.settings.theme, ThemePreference.dark);
      expect(reopened.settings.taskReminders, isFalse);
      expect(reopened.settings.userName, 'Sam');
    });
  });

  test('progress message reacts to the day', () async {
    expect(state.dailyProgressMessage(), 'Keep the momentum going.');
    for (final task in state.todayTasks.where((task) => !task.completed)) {
      await state.toggleCompleted(task);
    }
    expect(
      state.dailyProgressMessage(),
      'Everything done. Enjoy the rest of your day.',
    );
  });
}
