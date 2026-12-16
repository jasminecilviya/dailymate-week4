import 'package:dailymate/utils/dates.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Dates.greeting', () {
    test('changes with the time of day', () {
      expect(Dates.greeting(DateTime(2026, 12, 8, 7)), 'Good morning');
      expect(Dates.greeting(DateTime(2026, 12, 8, 13)), 'Good afternoon');
      expect(Dates.greeting(DateTime(2026, 12, 8, 20)), 'Good evening');
    });
  });

  group('Dates.dueLabel', () {
    final now = DateTime(2026, 12, 8, 9);

    test('names today and tomorrow instead of a date', () {
      expect(
        Dates.dueLabel(DateTime(2026, 12, 8, 11, 59), now: now),
        'Today, 11:59 AM',
      );
      expect(
        Dates.dueLabel(DateTime(2026, 12, 9, 9), now: now),
        'Tomorrow, 9:00 AM',
      );
      expect(
        Dates.dueLabel(DateTime(2026, 12, 7, 18, 30), now: now),
        'Yesterday, 6:30 PM',
      );
    });

    test('falls back to a weekday and date further out', () {
      expect(
        Dates.dueLabel(DateTime(2026, 12, 10, 14), now: now),
        'Thu, 10 Dec, 2:00 PM',
      );
    });
  });

  test('Dates.longDate spells the day out', () {
    expect(Dates.longDate(DateTime(2026, 12, 8)), 'Tuesday, 8 December 2026');
  });
}
