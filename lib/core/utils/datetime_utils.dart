import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DateTimeUtils {
  DateTimeUtils._();

  // e.g. "12 August 2026"
  static String formatDate(DateTime date) {
    return DateFormat('d MMMM yyyy').format(date);
  }

  // e.g. "Wed, Aug 12"
  static String formatShortDate(DateTime date) {
    return DateFormat('E, MMM d').format(date);
  }

  // e.g. "02:00 PM"
  static String formatTimeOfDay(TimeOfDay time) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    return DateFormat('hh:mm a').format(dt);
  }

  // Convert TimeOfDay to database string: "14:30"
  static String timeToString(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  // Parse TimeOfDay from database string: "14:30"
  static TimeOfDay stringToTime(String str) {
    final parts = str.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    return TimeOfDay(hour: hour, minute: minute);
  }

  // e.g. "12 Aug, 02:00 PM"
  static String formatDateTime(DateTime dateTime) {
    return DateFormat('d MMM, hh:mm a').format(dateTime);
  }

  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return isSameDay(date, now);
  }

  /// Normalizes [date] to local midnight (00:00:00).
  static DateTime dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  /// Returns true if [date] is strictly before today's calendar date.
  static bool isPastDate(DateTime date, {DateTime? now}) {
    final current = now ?? DateTime.now();
    return dateOnly(date).isBefore(dateOnly(current));
  }

  /// Returns true if [time] on [date] has already passed or equals the current
  /// minute (so alarms scheduled for today are always strictly in the future).
  static bool isPastTimeForDate(
    TimeOfDay time,
    DateTime date, {
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    final targetDay = dateOnly(date);
    final today = dateOnly(current);

    if (targetDay.isBefore(today)) return true;
    if (targetDay.isAfter(today)) return false;

    final selectedMinutes = time.hour * 60 + time.minute;
    final currentMinutes = current.hour * 60 + current.minute;
    return selectedMinutes <= currentMinutes;
  }

  /// Returns the earliest valid start date for a new medicine schedule
  /// (today, or tomorrow if right at 23:59 with no future minute left today).
  static DateTime defaultStartDate({DateTime? now}) {
    final current = now ?? DateTime.now();
    final today = dateOnly(current);
    if (current.hour == 23 && current.minute >= 59) {
      return today.add(const Duration(days: 1));
    }
    return today;
  }

  /// Returns a safe future [TimeOfDay] [minutesAhead] from [now].
  /// Clamps to 23:59 if adding [minutesAhead] would cross midnight.
  static TimeOfDay nextFutureTime({DateTime? now, int minutesAhead = 5}) {
    final current = now ?? DateTime.now();
    final target = current.add(Duration(minutes: minutesAhead));
    if (!isSameDay(target, current)) {
      return const TimeOfDay(hour: 23, minute: 59);
    }
    return TimeOfDay(hour: target.hour, minute: target.minute);
  }

  /// Returns the default reminder time string for a new medicine starting on
  /// [startDate].
  static String defaultReminderTimeForDate(
    DateTime startDate, {
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    if (isSameDay(startDate, current)) {
      return timeToString(nextFutureTime(now: current, minutesAhead: 5));
    }
    return '08:00';
  }

  static bool isSameDay(DateTime d1, DateTime d2) {
    return d1.year == d2.year && d1.month == d2.month && d1.day == d2.day;
  }

  static bool isDateInRange(DateTime date, DateTime start, DateTime end) {
    // Normalize dates to midnight to compare purely by days
    final check = DateTime(date.year, date.month, date.day);
    final s = DateTime(start.year, start.month, start.day);
    final e = DateTime(end.year, end.month, end.day);
    return (check.isAfter(s) || check.isAtSameMomentAs(s)) &&
        (check.isBefore(e) || check.isAtSameMomentAs(e));
  }
}
