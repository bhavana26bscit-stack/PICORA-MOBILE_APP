import 'package:intl/intl.dart';

/// Human-friendly date and timeline grouping helpers for photo entries.
abstract final class DateFormatter {
  static final DateFormat _fullDate = DateFormat('MMM d, yyyy');
  static final DateFormat _monthYear = DateFormat('MMMM yyyy');
  static final DateFormat _shortDate = DateFormat('MMM d');
  static final DateFormat _dateTime = DateFormat('MMM d, yyyy • h:mm a');

  static String fullDate(DateTime date) => _fullDate.format(date);

  static String shortDate(DateTime date) => _shortDate.format(date);

  static String dateTime(DateTime date) => _dateTime.format(date);

  static String monthYear(DateTime date) => _monthYear.format(date);

  /// Returns a friendly timeline bucket heading (e.g. Today, This Week, Month Year).
  static String timelineLabel(DateTime date, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final today = DateTime(reference.year, reference.month, reference.day);
    final target = DateTime(date.year, date.month, date.day);
    final difference = today.difference(target).inDays;

    if (difference == 0) return 'Today';
    if (difference == 1) return 'Yesterday';
    if (difference > 1 && difference < 7) return 'This Week';
    return _monthYear.format(date);
  }
}
