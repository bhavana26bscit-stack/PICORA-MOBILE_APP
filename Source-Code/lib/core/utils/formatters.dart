import 'package:intl/intl.dart';

abstract final class Formatters {
  static String shortDate(DateTime date) => DateFormat('MMM d, y').format(date);
  static String monthYear(DateTime date) => DateFormat('MMMM y').format(date);
  static String dayMonth(DateTime date) => DateFormat('d MMM').format(date);

  static String relativeTime(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    if (diff.inDays < 30) return '${(diff.inDays / 7).floor()}w ago';
    return shortDate(date);
  }

  static String greetingForHour(int hour) {
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    if (hour < 21) return 'Good evening';
    return 'Late light';
  }
}
