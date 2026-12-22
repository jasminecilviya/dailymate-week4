@Tags(['golden'])
library;

import 'package:dailymate/data/settings_repository.dart';
import 'package:dailymate/data/task_repository.dart';
import 'package:dailymate/main.dart';
import 'package:dailymate/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fonts.dart';
import 'support/harness.dart';
import 'support/recording_reminders.dart';

/// Three scripted usability sessions against the real app widgets.
///
/// These are tagged `golden` because they write screenshots; the CI run skips
/// them with `--exclude-tags golden`, and they are regenerated here with
/// `flutter test --update-goldens test/sessions_test.dart`.
void main() {
  setUpAll(loadAppFonts);

  testWidgets('session A — first-time student reads the day and adds a task', (
    tester,
  ) async {
    final watch = Stopwatch()..start();
    final state = await openApp(tester);
    await capture(tester, 'a1-home-fresh');

    // She reads the greeting, then looks for what is left today.
    expect(find.textContaining('Jasmine'), findsOneWidget);
    expect(find.text('2 of 6 completed'), findsOneWidget);

    // Adds a task the way a new user would: straight from the dashboard.
    await tester.tap(find.text('Add task'));
    await tester.pumpAndSettle();
    await capture(tester, 'a2-add-empty');

    await tester.enterText(find.byType(TextFormField).first, 'Call mum');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await reveal(tester, find.text('Save task'));
    await capture(tester, 'a3-add-filled');
    await tester.tap(find.text('Save task'));
    await tester.pumpAndSettle();

    expect(find.text('Task saved'), findsOneWidget);
    expect(state.tasks.any((task) => task.title == 'Call mum'), isTrue);
    await capture(tester, 'a4-home-after-add');

    // Ticks it off from the dashboard.
    await tester.tap(find.bySemanticsLabel('Mark "Call mum" as done'));
    await tester.pumpAndSettle();
    expect(find.text('3 of 7 completed'), findsOneWidget);

    // Closes the app and opens it again.
    final reopened = AppState(
      taskRepository: TaskRepository(),
      settingsRepository: SettingsRepository(),
      reminders: RecordingReminderService(),
    );
    await reopened.load();
    await tester.pumpWidget(DailyMateRoot(state: reopened));
    await tester.pumpAndSettle();
    expect(reopened.tasks.any((task) => task.title == 'Call mum'), isTrue);
    await capture(tester, 'a5-reopened');

    watch.stop();
    debugPrint(
      'SESSION A: ${watch.elapsedMilliseconds} ms, ${state.tasks.length} tasks',
    );
  });

  testWidgets('session B — commuter completes one thing in ninety seconds', (
    tester,
  ) async {
    final watch = Stopwatch()..start();
    final state = await openApp(tester);

    // Tries to tick the second task straight from the list.
    final second = state.todayTasks
        .where((task) => !task.completed)
        .elementAt(1);
    await tester.tap(find.bySemanticsLabel('Mark "${second.title}" as done'));
    await tester.pumpAndSettle();
    await capture(tester, 'b1-one-ticked');

    // Then quickly adds a task: types a title and hunts for the save button.
    await tester.tap(find.text('Add task'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).first,
      'Print lab report',
    );
    await tester.pumpAndSettle();
    await capture(tester, 'b2-form-top');
    final saveVisible = find.text('Save task').evaluate().isNotEmpty;
    debugPrint(
      'SESSION B: save button reachable without scrolling: $saveVisible',
    );

    await reveal(tester, find.text('Save task'));
    await tester.tap(find.text('Save task'));
    await tester.pumpAndSettle();
    expect(state.tasks.any((task) => task.title == 'Print lab report'), isTrue);
    await capture(tester, 'b3-after-quick-add');

    watch.stop();
    debugPrint('SESSION B: ${watch.elapsedMilliseconds} ms');
  });

  testWidgets('session C — organiser plans tomorrow and turns reminders on', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final reminders = RecordingReminderService();
    final state = AppState(
      taskRepository: TaskRepository(),
      settingsRepository: SettingsRepository(),
      reminders: reminders,
    );
    await state.load();
    await tester.pumpWidget(DailyMateRoot(state: state));
    await tester.pumpAndSettle();

    // Adds a task for tomorrow, then switches reminders off and on again.
    await tester.tap(find.text('Add task'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).first,
      'Dentist appointment',
    );
    await tester.pumpAndSettle();
    await reveal(tester, find.text('Save task'));
    await tester.tap(find.text('Save task'));
    await tester.pumpAndSettle();

    final saved = state.tasks.firstWhere(
      (task) => task.title == 'Dentist appointment',
    );
    debugPrint('SESSION C: saved due ${saved.dueAt}');

    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    await capture(tester, 'c1-settings');

    await tester.tap(find.text('Task reminders'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Task reminders'));
    await tester.pumpAndSettle();

    debugPrint(
      'SESSION C: permission requests ${reminders.permissionRequests}',
    );
    debugPrint(
      'SESSION C: scheduled after re-enable ${reminders.scheduled.length}',
    );

    // Checks whether the new task kept a reminder through the toggle.
    final pendingIds = state.tasks
        .where((task) => !task.completed)
        .map((task) => task.id)
        .toSet();
    final missed = pendingIds.difference(reminders.scheduled.toSet());
    debugPrint(
      'SESSION C: open tasks with no reminder scheduled ${missed.length}',
    );

    await tester.tap(
      find.text('Appearance').evaluate().isEmpty
          ? find.text('Theme')
          : find.text('Theme'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    await capture(tester, 'c2-settings-dark');

    await tester.tap(find.text('Tasks').last);
    await tester.pumpAndSettle();
    await capture(tester, 'c3-tasks-dark');

    await tester.tap(find.text('Home').last);
    await tester.pumpAndSettle();
    await capture(tester, 'c4-home-dark');

    await tester.tap(find.text('Tasks').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('All (7)'));
    await tester.pumpAndSettle();
    await capture(tester, 'c5-tasks');
  });
}
