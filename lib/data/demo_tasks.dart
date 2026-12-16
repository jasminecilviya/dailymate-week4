import '../models/task.dart';
import '../models/task_category.dart';

/// The sample day the app opens with on a fresh install, so the dashboard is
/// never an empty shell during a demo.
///
/// Times are relative to [now] and kept inside today, so the sample always has
/// two finished tasks and four still ahead of the user, whatever the hour.
List<Task> demoTasksFor(DateTime now) {
  final startOfDay = DateTime(now.year, now.month, now.day);
  final lastMoment = startOfDay.add(const Duration(hours: 23, minutes: 50));
  final firstMoment = startOfDay.add(const Duration(minutes: 5));

  DateTime around(int minutesFromNow) {
    final target = now.add(Duration(minutes: minutesFromNow));
    // Round to a quarter hour so the sample day reads like a planned day.
    final rounded = DateTime(
      target.year,
      target.month,
      target.day,
      target.hour,
      (target.minute / 15).round() * 15,
    );
    if (rounded.isBefore(firstMoment)) return firstMoment;
    if (rounded.isAfter(lastMoment)) return lastMoment;
    return rounded;
  }

  Task task({
    required String id,
    required String title,
    required int minutesFromNow,
    required TaskCategory category,
    bool completed = false,
    String description = '',
  }) {
    final dueAt = around(minutesFromNow);
    return Task(
      id: id,
      title: title,
      description: description,
      dueAt: dueAt,
      category: category,
      completed: completed,
      createdAt: startOfDay,
      completedAt: completed ? dueAt : null,
    );
  }

  return [
    task(
      id: 'demo-read-chapter-6',
      title: 'Read chapter 6',
      minutesFromNow: -180,
      category: TaskCategory.study,
      completed: true,
    ),
    task(
      id: 'demo-plan-week',
      title: 'Plan the weekly schedule',
      minutesFromNow: -90,
      category: TaskCategory.personal,
      completed: true,
    ),
    task(
      id: 'demo-economics',
      title: 'Prepare economics presentation',
      minutesFromNow: 60,
      category: TaskCategory.study,
      description:
          'Outline the key findings, update the slides and rehearse '
          'the 10-minute presentation.',
    ),
    task(
      id: 'demo-research-proposal',
      title: 'Submit research proposal',
      minutesFromNow: 150,
      category: TaskCategory.study,
    ),
    task(
      id: 'demo-status-update',
      title: 'Send project status update',
      minutesFromNow: 240,
      category: TaskCategory.work,
    ),
    task(
      id: 'demo-statistics',
      title: 'Review statistics notes',
      minutesFromNow: 390,
      category: TaskCategory.study,
    ),
  ];
}
