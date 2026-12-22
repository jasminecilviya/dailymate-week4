import 'package:material_ui/material_ui.dart';

import 'models/task.dart';
import 'screens/add_task_screen.dart';
import 'state/app_state.dart';

/// Navigator used by code that lives outside the widget tree — a tapped
/// reminder, for example — so it can open a screen without a BuildContext.
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

/// Opens the task a reminder was about, so tapping a notification lands on the
/// thing it is reminding you of instead of the dashboard.
void openTaskFromReminder(AppState state, String taskId) {
  Task? match;
  for (final task in state.tasks) {
    if (task.id == taskId) {
      match = task;
      break;
    }
  }
  if (match == null) return;
  appNavigatorKey.currentState?.push(
    MaterialPageRoute<void>(builder: (_) => AddTaskScreen(task: match)),
  );
}
