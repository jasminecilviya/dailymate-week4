import '../models/task.dart';

/// The three tabs on the Tasks screen.
enum TaskFilter {
  all('All'),
  pending('Pending'),
  completed('Completed');

  const TaskFilter(this.label);

  final String label;

  bool matches(Task task) => switch (this) {
    TaskFilter.all => true,
    TaskFilter.pending => !task.completed,
    TaskFilter.completed => task.completed,
  };
}
