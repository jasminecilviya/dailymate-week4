import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/task.dart';

/// Stores tasks on the phone.
///
/// The whole list is kept as one JSON string inside `SharedPreferences`, which
/// is the same idea as TinyDB in App Inventor: the data survives the app being
/// closed, and the app only ever holds a handful of tasks.
class TaskRepository {
  TaskRepository({Future<SharedPreferences> Function()? preferences})
    : _preferences = preferences ?? SharedPreferences.getInstance;

  final Future<SharedPreferences> Function() _preferences;

  static const _tasksKey = 'dailymate.tasks.v1';
  static const _seededKey = 'dailymate.hasSeededDemoTasks';

  /// Returns `null` when the phone has never stored tasks, which lets the app
  /// tell "first launch" apart from "the user deleted everything".
  Future<List<Task>?> readTasks() async {
    final prefs = await _preferences();
    final raw = prefs.getString(_tasksKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return null;
      return decoded
          .whereType<Map<String, Object?>>()
          .map(Task.fromJson)
          .toList(growable: false);
    } on FormatException {
      return null;
    }
  }

  Future<void> writeTasks(List<Task> tasks) async {
    final prefs = await _preferences();
    final payload = jsonEncode(tasks.map((task) => task.toJson()).toList());
    await prefs.setString(_tasksKey, payload);
  }

  Future<bool> hasSeededDemoTasks() async {
    final prefs = await _preferences();
    return prefs.getBool(_seededKey) ?? false;
  }

  Future<void> markDemoTasksSeeded() async {
    final prefs = await _preferences();
    await prefs.setBool(_seededKey, true);
  }
}
