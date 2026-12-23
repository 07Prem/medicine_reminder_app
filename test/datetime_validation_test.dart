import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_reminder_app/core/utils/datetime_utils.dart';

void main() {
  group('DateTimeUtils past date/time guards', () {
    final fixedNow = DateTime(2026, 12, 23, 12, 5);

    test('isPastDate rejects only dates strictly before today', () {
      expect(DateTimeUtils.isPastDate(DateTime(2026, 12, 22, 23, 59), now: fixedNow), isTrue);
      expect(DateTimeUtils.isPastDate(DateTime(2026, 12, 23, 0, 0), now: fixedNow), isFalse);
      expect(DateTimeUtils.isPastDate(DateTime(2026, 12, 24, 0, 0), now: fixedNow), isFalse);
    });

    test('isPastTimeForDate rejects past & current minute today, allows future and future dates', () {
      final today = DateTime(2026, 12, 23);
      final tomorrow = DateTime(2026, 12, 24);
      final yesterday = DateTime(2026, 12, 22);

      expect(DateTimeUtils.isPastTimeForDate(const TimeOfDay(hour: 12, minute: 4), today, now: fixedNow), isTrue);
      expect(DateTimeUtils.isPastTimeForDate(const TimeOfDay(hour: 12, minute: 5), today, now: fixedNow), isTrue);
      expect(DateTimeUtils.isPastTimeForDate(const TimeOfDay(hour: 12, minute: 6), today, now: fixedNow), isFalse);
      expect(DateTimeUtils.isPastTimeForDate(const TimeOfDay(hour: 23, minute: 59), today, now: fixedNow), isFalse);

      expect(DateTimeUtils.isPastTimeForDate(const TimeOfDay(hour: 0, minute: 0), tomorrow, now: fixedNow), isFalse);
      expect(DateTimeUtils.isPastTimeForDate(const TimeOfDay(hour: 23, minute: 59), yesterday, now: fixedNow), isTrue);
    });

    test('defaultStartDate rolls to tomorrow at 23:59', () {
      expect(DateTimeUtils.defaultStartDate(now: fixedNow), DateTime(2026, 12, 23));
      expect(DateTimeUtils.defaultStartDate(now: DateTime(2026, 12, 23, 23, 59)), DateTime(2026, 12, 24));
    });

    test('nextFutureTime and defaultReminderTimeForDate pick valid future times', () {
      expect(DateTimeUtils.nextFutureTime(now: fixedNow, minutesAhead: 5), const TimeOfDay(hour: 12, minute: 10));
      expect(DateTimeUtils.nextFutureTime(now: DateTime(2026, 12, 23, 23, 58), minutesAhead: 5), const TimeOfDay(hour: 23, minute: 59));
      expect(DateTimeUtils.defaultReminderTimeForDate(DateTime(2026, 12, 23), now: fixedNow), '12:10');
      expect(DateTimeUtils.defaultReminderTimeForDate(DateTime(2026, 12, 24), now: fixedNow), '08:00');
    });
  });
}
