import 'package:material_ui/material_ui.dart';

/// The five buckets a DailyMate task can belong to.
///
/// Each category carries its own accent colour so a task's category is
/// recognisable at a glance in every list, without reading the label.
enum TaskCategory {
  study('Study', Color(0xFF6366F1)),
  work('Work', Color(0xFF0EA5E9)),
  personal('Personal', Color(0xFFF59E0B)),
  health('Health', Color(0xFF14B8A6)),
  errands('Errands', Color(0xFFF43F5E));

  const TaskCategory(this.label, this.accent);

  final String label;
  final Color accent;

  /// Reads a category back from storage, falling back to the most neutral
  /// option when the stored value is missing or was written by another version.
  static TaskCategory fromStorage(Object? value) {
    return values.firstWhere(
      (category) => category.name == value,
      orElse: () => TaskCategory.personal,
    );
  }
}
