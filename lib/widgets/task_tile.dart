import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/task.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';

/// One row in any task list: a completion toggle, the title, and when it is due.
class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
    this.onTap,
    this.showDate = false,
  });

  final Task task;
  final VoidCallback onToggle;
  final VoidCallback? onTap;

  /// Home already shows today's date in the header, so it can skip it per row.
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final meta = [
      if (showDate) Dates.dueLabel(task.dueAt) else Dates.time(task.dueAt),
      task.category.label,
    ].join(' · ');

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // The whole tile is tappable to edit; only the circle completes.
              CompletionCheckbox(
                completed: task.completed,
                label: task.title,
                onPressed: onToggle,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall?.copyWith(
                          fontSize: 15,
                          height: 1.3,
                          fontWeight: FontWeight.w600,
                          color: task.completed ? palette.muted : palette.ink,
                          decoration: task.completed
                              ? TextDecoration.lineThrough
                              : null,
                          decorationColor: palette.muted,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: task.completed
                                  ? palette.muted
                                  : task.category.accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Flexible(
                            child: Text(
                              meta,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall?.copyWith(
                                color: task.isOverdue
                                    ? palette.warning
                                    : palette.muted,
                                fontWeight: task.isOverdue
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                          if (task.isOverdue) ...[
                            const SizedBox(width: 8),
                            Text(
                              'Overdue',
                              style: textTheme.labelSmall?.copyWith(
                                color: palette.warning,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The circular tick that marks a task done, sized for a comfortable thumb.
class CompletionCheckbox extends StatelessWidget {
  const CompletionCheckbox({
    super.key,
    required this.completed,
    required this.label,
    required this.onPressed,
  });

  final bool completed;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      checked: completed,
      label: completed ? 'Mark "$label" as not done' : 'Mark "$label" as done',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          onPressed();
        },
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: completed ? palette.success : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: completed
                      ? palette.success
                      : palette.muted.withValues(alpha: 0.55),
                  width: 2,
                ),
              ),
              child: completed
                  ? Icon(
                      Icons.check_rounded,
                      size: 17,
                      color: palette.onPrimary,
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
