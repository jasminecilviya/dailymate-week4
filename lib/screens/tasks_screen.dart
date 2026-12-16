import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../models/task_filter.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/filter_pills.dart';
import '../widgets/task_tile.dart';
import 'add_task_screen.dart';

/// Screen 4: every task, filterable by status.
class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  TaskFilter _filter = TaskFilter.all;

  String _emptyMessage(TaskFilter filter) => switch (filter) {
    TaskFilter.all => 'Add your first task and it will show up here.',
    TaskFilter.pending => 'Everything is done. Enjoy the quiet.',
    TaskFilter.completed => 'Finished tasks will collect here.',
  };

  Future<void> _delete(AppState state, Task task, BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final index = await state.deleteTask(task);
    messenger.showSnackBar(
      SnackBar(
        content: Text('"${task.title}" deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => state.restoreTask(task, at: index),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final allTasks = state.tasks;
    final completedCount = allTasks.where((task) => task.completed).length;
    final visible = state.filteredTasks(_filter);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My tasks'),
        toolbarHeight: 64,
        automaticallyImplyLeading: false,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${allTasks.length} task${allTasks.length == 1 ? '' : 's'}',
                    style: textTheme.bodyMedium?.copyWith(color: palette.muted),
                  ),
                ),
                Text(
                  '$completedCount completed',
                  style: textTheme.bodySmall?.copyWith(
                    color: completedCount == 0
                        ? palette.muted
                        : palette.success,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: FilterPills<TaskFilter>(
              filters: TaskFilter.values,
              selected: _filter,
              labelOf: (filter) => filter.label,
              countOf: (filter) => allTasks.where(filter.matches).length,
              onSelected: (filter) => setState(() => _filter = filter),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: visible.isEmpty
                ? ListView(
                    children: [
                      EmptyState(
                        icon: _filter == TaskFilter.completed
                            ? Icons.task_alt_rounded
                            : Icons.checklist_rounded,
                        title: 'Nothing here yet',
                        message: _emptyMessage(_filter),
                        actionLabel: _filter == TaskFilter.all
                            ? 'Add task'
                            : null,
                        onAction: _filter == TaskFilter.all
                            ? () => Navigator.of(context).pushNamed('/add')
                            : null,
                      ),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                    itemCount: visible.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final task = visible[index];
                      return Dismissible(
                        key: ValueKey(task.id),
                        direction: DismissDirection.endToStart,
                        background: _DeleteBackground(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        onDismissed: (_) => _delete(state, task, context),
                        child: TaskTile(
                          task: task,
                          showDate: true,
                          onToggle: () => state.toggleCompleted(task),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => AddTaskScreen(task: task),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground({required this.borderRadius});

  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 22),
      decoration: BoxDecoration(
        color: const Color(0xFFE11D48),
        borderRadius: borderRadius,
      ),
      child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
    );
  }
}
