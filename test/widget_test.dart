import 'package:dailymate/data/settings_repository.dart';
import 'package:dailymate/data/task_repository.dart';
import 'package:dailymate/main.dart';
import 'package:dailymate/services/reminder_service_stub.dart';
import 'package:dailymate/state/app_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AppState> pumpApp(WidgetTester tester) async {
    // A phone-sized surface, so layouts are tested the way they are used.
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final state = AppState(
      taskRepository: TaskRepository(),
      settingsRepository: SettingsRepository(),
      reminders: NoopReminderService(),
    );
    await state.load();
    await tester.pumpWidget(DailyMateRoot(state: state));
    await tester.pumpAndSettle();
    return state;
  }

  testWidgets('home shows the greeting, progress and today\'s tasks', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.textContaining('Jasmine'), findsOneWidget);
    expect(find.text('2 of 6 completed'), findsOneWidget);
    expect(find.text("Today's tasks"), findsOneWidget);
    expect(find.text('Submit research proposal'), findsOneWidget);
  });

  testWidgets('adding a task stores it and lists it', (tester) async {
    final state = await pumpApp(tester);

    await tester.tap(find.text('Add task').first);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Buy groceries');
    await tester.drag(find.byType(ListView).first, const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save task'));
    await tester.pumpAndSettle();

    expect(state.tasks.any((task) => task.title == 'Buy groceries'), isTrue);
    expect(find.text('Task saved'), findsOneWidget);

    await tester.tap(find.text('Tasks').last);
    await tester.pumpAndSettle();
    expect(find.text('Buy groceries'), findsOneWidget);
  });

  testWidgets('a task without a title is rejected', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Add task').first);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save task'));
    await tester.pumpAndSettle();

    expect(find.text('Give your task a title'), findsOneWidget);
  });

  testWidgets('completing a task from the dashboard moves the progress bar', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.text('2 of 6 completed'), findsOneWidget);
    await tester.tap(
      find.bySemanticsLabel('Mark "Submit research proposal" as done'),
    );
    await tester.pumpAndSettle();

    expect(find.text('3 of 6 completed'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
  });

  testWidgets('settings can switch the theme to dark', (tester) async {
    final state = await pumpApp(tester);

    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Theme'));
    await tester.pumpAndSettle();
    expect(find.text('Bright surfaces, dark text'), findsOneWidget);
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(state.settings.theme.name, 'dark');
    expect(
      Theme.of(tester.element(find.text('Settings').last)).brightness,
      Brightness.dark,
    );
  });
}
