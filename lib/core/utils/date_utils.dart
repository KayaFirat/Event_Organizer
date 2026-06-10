import 'package:intl/intl.dart';

class AppDateUtils {
  static String formatDate(DateTime dt) =>
      DateFormat('EEE, MMM d · yyyy').format(dt);

  static String formatTime(DateTime dt) => DateFormat('HH:mm').format(dt);

  static String formatDateTime(DateTime dt) =>
      '${formatDate(dt)}  ${formatTime(dt)}';

  static String relativeDay(DateTime dt) {
    final now = DateTime.now();
    final diff = DateTime(
      dt.year,
      dt.month,
      dt.day,
    ).difference(DateTime(now.year, now.month, now.day)).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    if (diff == -1) return 'Yesterday';
    return formatDate(dt);
  }
}
