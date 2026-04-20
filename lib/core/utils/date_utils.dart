import 'package:intl/intl.dart';

class AppDateUtils {
  static final _dateFormat = DateFormat('yyyy-MM-dd');
  static final _displayFormat = DateFormat('MMMM d, yyyy');
  static final _shortDisplay = DateFormat('EEE, MMM d');
  static final _monthYear = DateFormat('MMMM yyyy');
  static final _timeFormat = DateFormat('h:mm a');

  static String toDateKey(DateTime date) => _dateFormat.format(date);

  static DateTime fromDateKey(String key) => _dateFormat.parse(key);

  static String toDisplayDate(DateTime date) {
    if (isToday(date)) return 'Today';
    if (isYesterday(date)) return 'Yesterday';
    if (isTomorrow(date)) return 'Tomorrow';
    return _shortDisplay.format(date);
  }

  static String toLongDisplayDate(DateTime date) => _displayFormat.format(date);

  static String toMonthYear(DateTime date) => _monthYear.format(date);

  static String formatTime(DateTime date) => _timeFormat.format(date);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static bool isToday(DateTime date) => isSameDay(date, DateTime.now());

  static bool isYesterday(DateTime date) =>
      isSameDay(date, DateTime.now().subtract(const Duration(days: 1)));

  static bool isTomorrow(DateTime date) =>
      isSameDay(date, DateTime.now().add(const Duration(days: 1)));

  static bool isFuture(DateTime date) {
    final today = DateTime.now();
    return date.isAfter(DateTime(today.year, today.month, today.day));
  }

  static DateTime startOfDay(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static DateTime startOfMonth(DateTime date) =>
      DateTime(date.year, date.month, 1);

  static DateTime endOfMonth(DateTime date) =>
      DateTime(date.year, date.month + 1, 0);

  static int daysInMonth(DateTime date) => endOfMonth(date).day;

  static DateTime previousDay(DateTime date) =>
      date.subtract(const Duration(days: 1));

  static DateTime nextDay(DateTime date) => date.add(const Duration(days: 1));

  /// Parse "HH:mm" to {hour, minute}
  static (int hour, int minute) parseTaskTime(String taskTime) {
    final parts = taskTime.split(':');
    return (int.parse(parts[0]), int.parse(parts[1]));
  }

  /// Format hour (24h) to display string e.g. "09:00"
  static String formatHour(int hour) =>
      '${hour.toString().padLeft(2, '0')}:00';
}
