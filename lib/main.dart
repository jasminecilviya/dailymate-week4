import 'package:material_ui/material_ui.dart';

import 'app_navigator.dart';
import 'data/settings_repository.dart';
import 'data/task_repository.dart';
import 'screens/app_shell.dart';
import 'services/reminder_service.dart';
import 'state/app_scope.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final state = AppState(
    taskRepository: TaskRepository(),
    settingsRepository: SettingsRepository(),
  );
  await state.load();

  await reminderService.initialise(
    onTaskTapped: (taskId) => openTaskFromReminder(state, taskId),
  );
  await reminderService.applyDailySummary(state.settings);

  runApp(DailyMateRoot(state: state));
}

/// Puts [AppState] above the app so every screen can read it.
class DailyMateRoot extends StatelessWidget {
  const DailyMateRoot({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(state: state, child: const DailyMateApp());
  }
}
