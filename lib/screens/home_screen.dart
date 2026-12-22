import 'package:material_ui/material_ui.dart';

import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';
import '../widgets/brand_mark.dart';
import '../widgets/daily_progress_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_header.dart';
import '../widgets/task_tile.dart';
import 'add_task_screen.dart';

/// Screen 1: the dashboard. Greeting, today's progress, and what is left today.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onViewAllTasks});

  /// Jumps to the Tasks tab, so "View all" lands on the full list.
  final VoidCallback onViewAllTasks;

  /// Home previews a few tasks and leaves the rest to the Tasks tab.
  static const _previewLimit = 4;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final now = DateTime.now();
    final todayTasks = state.todayTasks;
    final openTasks = todayTasks.where((task) => !task.completed).toList();
    final preview = openTasks.take(_previewLimit).toList();
    final hiddenCount = openTasks.length - preview.length;

    return Scaffold(
      appBar: AppBar(
        title: const BrandLockup(),
        toolbarHeight: 64,
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 168),
        children: [
          Text(
            '${Dates.greeting(now)}, ${state.settings.userName}',
            style: textTheme.headlineSmall?.copyWith(
              fontSize: 24,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            Dates.longDate(now),
            style: textTheme.bodyMedium?.copyWith(color: palette.muted),
          ),
          const SizedBox(height: 20),
          DailyProgressCard(
            completed: state.completedTodayCount,
            total: state.todayTaskCount,
            message: state.dailyProgressMessage(),
          ),
          const SizedBox(height: 26),
          SectionHeader(
            title: "Today's tasks",
            actionLabel: 'View all',
            onAction: onViewAllTasks,
          ),
          const SizedBox(height: 10),
          if (preview.isEmpty)
            EmptyState(
              icon: todayTasks.isEmpty
                  ? Icons.event_available_rounded
                  : Icons.task_alt_rounded,
              title: todayTasks.isEmpty
                  ? 'Nothing scheduled today'
                  : 'Everything is done',
              message: todayTasks.isEmpty
                  ? 'Add a task and DailyMate will keep an eye on the clock for you.'
                  : 'Nice work. Add another task whenever you are ready.',
              actionLabel: 'Add task',
              onAction: () => Navigator.of(context).pushNamed('/add'),
            )
          else
            for (final task in preview) ...[
              TaskTile(
                task: task,
                showDate: true,
                onToggle: () => state.toggleCompleted(task),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => AddTaskScreen(task: task)),
                ),
              ),
              const SizedBox(height: 10),
            ],
          if (hiddenCount > 0)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: TextButton(
                onPressed: onViewAllTasks,
                style: TextButton.styleFrom(foregroundColor: palette.primary),
                child: Text(
                  '$hiddenCount more task${hiddenCount == 1 ? '' : 's'} today',
                ),
              ),
            ),
        ],
      ),
    );
  }
}
