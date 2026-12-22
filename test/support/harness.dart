import 'package:dailymate/data/settings_repository.dart';
import 'package:dailymate/data/task_repository.dart';
import 'package:dailymate/main.dart';
import 'package:dailymate/services/reminder_service_stub.dart';
import 'package:dailymate/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Puts the real app on a phone-sized surface with a chosen starting state.
Future<AppState> openApp(WidgetTester tester, {bool seeded = true}) async {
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

/// Scrolls the first scrollable until [finder] is on screen.
Future<void> reveal(WidgetTester tester, Finder finder) async {
  await tester.dragUntilVisible(
    finder,
    find.byType(Scrollable).first,
    const Offset(0, -140),
  );
  await tester.pumpAndSettle();
}

/// Captures the screen exactly as a user would see it.
Future<void> capture(WidgetTester tester, String name) async {
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}
