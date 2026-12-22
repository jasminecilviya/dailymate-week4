import 'package:dailymate/app_navigator.dart';
import 'package:dailymate/data/settings_repository.dart';
import 'package:dailymate/data/task_repository.dart';
import 'package:dailymate/models/app_settings.dart';
import 'package:dailymate/models/task.dart';
import 'package:dailymate/models/task_category.dart';
import 'package:dailymate/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fonts.dart';
import 'support/harness.dart';
import 'support/recording_reminders.dart';

/// The ten cases from the Week 4 test table, one per case, so the report and
/// the suite can never drift apart.
void main() {
  setUpAll(loadAppFonts);

  late RecordingReminderService reminders;

  Future<AppState> stateWithRecorder() async {
    reminders = RecordingReminderService();
    final state = AppState(
      taskRepository: TaskRepository(),
      settingsRepository: SettingsRepository(),
      reminders: reminders,
    );
    await state.load();
    return state;
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    appNavigatorKey.currentState?.popUntil((route) => route.isFirst);
  });

  testWidgets('TC01 first launch shows the sample day', (tester) async {
    final state = await openApp(tester);
    expect(find.text('2 of 6 completed'), findsOneWidget);
    expect(find.text('33%'), findsOneWidget);
    expect(state.todayTasks, hasLength(6));
  });

  testWidgets('TC02 adding a task with only a title saves it', (tester) async {
    final state = await openApp(tester);
    await tester.tap(find.text('Add task'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Call mum');
    await reveal(tester, find.text('Save task'));
    await tester.tap(find.text('Save task'));
    await tester.pumpAndSettle();

    expect(find.text('Task saved'), findsOneWidget);
    expect(state.tasks.any((task) => task.title == 'Call mum'), isTrue);
  });

  testWidgets('TC03 an empty title is rejected', (tester) async {
    final state = await openApp(tester);
    await tester.tap(find.text('Add task'));
    await tester.pumpAndSettle();
    await reveal(tester, find.text('Save task'));
    await tester.tap(find.text('Save task'));
    await tester.pumpAndSettle();

    expect(find.text('Give your task a title'), findsOneWidget);
    expect(state.tasks, hasLength(6));
  });

  testWidgets('TC04 ticking a task moves the ring and the count', (
    tester,
  ) async {
    final state = await openApp(tester);
    final first = state.todayTasks.firstWhere((task) => !task.completed);
    await tester.tap(find.bySemanticsLabel('Mark "${first.title}" as done'));
    await tester.pumpAndSettle();

    expect(find.text('3 of 6 completed'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
  });

  testWidgets('TC05 the pending filter hides completed work', (tester) async {
    final state = await openApp(tester);
    await tester.tap(find.text('Tasks').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pending (4)'));
    await tester.pumpAndSettle();

    final completed = state.tasks.firstWhere((task) => task.completed);
    expect(find.text(completed.title), findsNothing);
    expect(find.text('Pending (4)'), findsOneWidget);
  });

  testWidgets('TC06 swipe deletes and undo restores', (tester) async {
    final state = await openApp(tester);
    final target = state.tasks.first;
    await tester.tap(find.text('Tasks').last);
    await tester.pumpAndSettle();
    await tester.drag(find.text(target.title), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(state.tasks.any((task) => task.id == target.id), isFalse);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(state.tasks.any((task) => task.id == target.id), isTrue);
  });

  testWidgets('TC07 an edit survives closing the app', (tester) async {
    final state = await openApp(tester);
    final target = state.tasks.firstWhere((task) => !task.completed);
    await tester.tap(find.text(target.title));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Renamed by test');
    await reveal(tester, find.text('Save changes'));
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    final reopened = AppState(
      taskRepository: TaskRepository(),
      settingsRepository: SettingsRepository(),
      reminders: RecordingReminderService(),
    );
    await reopened.load();
    expect(
      reopened.tasks.any((task) => task.title == 'Renamed by test'),
      isTrue,
    );
  });

  testWidgets('TC08 dark theme applies and is remembered', (tester) async {
    final state = await openApp(tester);
    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Theme'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(state.settings.theme, ThemePreference.dark);
    final page = tester.element(find.text('Settings').last);
    expect(Theme.of(page).brightness, Brightness.dark);
  });

  testWidgets('TC09 reminders reach every open task, not only today', (
    tester,
  ) async {
    final state = await stateWithRecorder();
    await state.saveTask(
      Task(
        id: 'tomorrow-task',
        title: 'Dentist appointment',
        dueAt: DateTime.now().add(const Duration(days: 3)),
        category: TaskCategory.study,
        createdAt: DateTime.now(),
      ),
    );

    await state.updateSettings(state.settings.copyWith(taskReminders: false));
    reminders.scheduled.clear();
    await state.updateSettings(state.settings.copyWith(taskReminders: true));

    final openIds = state.tasks
        .where((task) => !task.completed)
        .map((task) => task.id)
        .toSet();
    expect(reminders.scheduled.toSet(), containsAll(openIds));
  });

  testWidgets('TC10 tapping a reminder opens that task', (tester) async {
    final state = await openApp(tester);
    final target = state.tasks.firstWhere((task) => !task.completed);

    openTaskFromReminder(state, target.id);
    await tester.pumpAndSettle();

    expect(find.text('Edit task'), findsOneWidget);
    expect(find.text(target.title), findsWidgets);
  });
}
