import 'package:intl/intl.dart';

/// Date and time formatting helpers tailored for weather forecasts.
class DateFormatter {
  DateFormatter._();

  static final DateFormat _hourFormat = DateFormat('ha');
  static final DateFormat _timeFormat = DateFormat('h:mm a');
  static final DateFormat _dayShortFormat = DateFormat('EEE');
  static final DateFormat _dayFullFormat = DateFormat('EEEE');
  static final DateFormat _dateMonthFormat = DateFormat('MMM d');
  static final DateFormat _headerDateFormat = DateFormat('EEEE, MMM d');

  /// Formats an hour label like `Now`, `3 PM`, `12 AM`.
  static String formatHour(DateTime dateTime, {bool isNow = false}) {
    if (isNow) return 'Now';
    return _hourFormat.format(dateTime);
  }

  /// Formats a clock time like `6:42 AM`.
  static String formatTime(DateTime dateTime) => _timeFormat.format(dateTime);

  /// Formats a weekday abbreviation like `Today`, `Mon`, `Tue`.
  static String formatDayShort(DateTime dateTime, {bool isToday = false}) {
    if (isToday) return 'Today';
    return _dayShortFormat.format(dateTime);
  }

  /// Formats a full weekday like `Today` or `Wednesday`.
  static String formatDayFull(DateTime dateTime, {bool isToday = false}) {
    if (isToday) return 'Today';
    return _dayFullFormat.format(dateTime);
  }

  /// Formats a short calendar date like `Dec 24`.
  static String formatMonthDay(DateTime dateTime) =>
      _dateMonthFormat.format(dateTime);

  /// Formats the header date like `Thursday, Dec 24`.
  static String formatHeaderDate(DateTime dateTime) =>
      _headerDateFormat.format(dateTime);

  /// Formats how fresh the fetched data is relative to [now].
  static String formatUpdatedAgo(DateTime updatedAt, {DateTime? now}) {
    final diff = (now ?? DateTime.now()).difference(updatedAt);
    if (diff.inSeconds < 60) return 'Updated just now';
    if (diff.inMinutes < 60) return 'Updated ${diff.inMinutes}m ago';
    if (diff.inHours < 24) return 'Updated ${diff.inHours}h ago';
    return 'Updated ${formatMonthDay(updatedAt)}';
  }
}
