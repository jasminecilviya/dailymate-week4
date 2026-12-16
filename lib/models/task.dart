import 'package:flutter/foundation.dart';

import 'task_category.dart';

/// A single thing the user wants to get done.
///
/// Tasks are immutable: every edit produces a new instance, which keeps the
/// change path obvious for the store and for widgets comparing old and new.
@immutable
class Task {
  const Task({
    required this.id,
    required this.title,
    required this.dueAt,
    required this.category,
    required this.createdAt,
    this.description = '',
    this.completed = false,
    this.completedAt,
  });

  final String id;
  final String title;
  final String description;
  final DateTime dueAt;
  final TaskCategory category;
  final bool completed;
  final DateTime createdAt;
  final DateTime? completedAt;

  bool get isOverdue => !completed && dueAt.isBefore(DateTime.now());

  /// True when the task falls on the same calendar day as [day].
  bool isScheduledOn(DateTime day) =>
      dueAt.year == day.year &&
      dueAt.month == day.month &&
      dueAt.day == day.day;

  Task copyWith({
    String? title,
    String? description,
    DateTime? dueAt,
    TaskCategory? category,
    bool? completed,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueAt: dueAt ?? this.dueAt,
      category: category ?? this.category,
      completed: completed ?? this.completed,
      createdAt: createdAt,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
    );
  }

  /// Flips the completion state, stamping the moment a task is finished.
  Task toggled({DateTime? now}) => completed
      ? copyWith(completed: false, clearCompletedAt: true)
      : copyWith(completed: true, completedAt: now ?? DateTime.now());

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'dueAt': dueAt.toIso8601String(),
    'category': category.name,
    'completed': completed,
    'createdAt': createdAt.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
  };

  factory Task.fromJson(Map<String, Object?> json) {
    final dueAt =
        DateTime.tryParse(json['dueAt'] as String? ?? '') ?? DateTime.now();
    return Task(
      id: json['id'] as String? ?? 'task-${dueAt.microsecondsSinceEpoch}',
      title: json['title'] as String? ?? 'Untitled task',
      description: json['description'] as String? ?? '',
      dueAt: dueAt,
      category: TaskCategory.fromStorage(json['category']),
      completed: json['completed'] as bool? ?? false,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? dueAt,
      completedAt: DateTime.tryParse(json['completedAt'] as String? ?? ''),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Task &&
      other.id == id &&
      other.title == title &&
      other.description == description &&
      other.dueAt == dueAt &&
      other.category == category &&
      other.completed == completed &&
      other.completedAt == completedAt;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    description,
    dueAt,
    category,
    completed,
    completedAt,
  );
}
