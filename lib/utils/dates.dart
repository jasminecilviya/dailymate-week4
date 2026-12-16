import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

/// Date and time wording shared by every screen, so "Today, 11:59 AM" reads the
/// same on the dashboard and in the task list.
abstract final class Dates {
  static String greeting(DateTime now) {
    if (now.hour < 12) return 'Good morning';
    if (now.hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  /// "Tuesday, 8 December 2026"
  static String longDate(DateTime day) =>
      DateFormat('EEEE, d MMMM y').format(day);

  /// "Tue, 8 Dec"
  static String shortDate(DateTime day) => DateFormat('EEE, d MMM').format(day);

  /// "11:59 AM"
  static String time(DateTime value) => DateFormat('h:mm a').format(value);

  /// "8:00 AM"
  static String clock(TimeOfDay value) =>
      DateFormat('h:mm a')
          .format(DateTime(2000, 1, 1, value.hour, value.minute));

  /// "Today, 11:59 AM", "Tomorrow, 9:00 AM" or "Wed, 9 Dec, 2:00 PM".
  static String dueLabel(DateTime dueAt, {DateTime? now}) {
    final today = now ?? DateTime.now();
    final startOfToday = DateTime(today.year, today.month, today.day);
    final startOfDue = DateTime(dueAt.year, dueAt.month, dueAt.day);
    final daysApart = startOfDue.difference(startOfToday).inDays;

    return switch (daysApart) {
      0 => 'Today, ${time(dueAt)}',
      1 => 'Tomorrow, ${time(dueAt)}',
      -1 => 'Yesterday, ${time(dueAt)}',
      _ => '${shortDate(dueAt)}, ${time(dueAt)}',
    };
  }
}
