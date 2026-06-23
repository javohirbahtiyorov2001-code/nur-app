import 'package:intl/intl.dart';

class NurDateUtils {
  static String formatTime(DateTime dt) => DateFormat('hh:mm a').format(dt);
  static String formatTime24(DateTime dt) => DateFormat('HH:mm').format(dt);
  static String formatDate(DateTime dt) => DateFormat('EEEE, MMMM d').format(dt);

  static String formatDuration(Duration d) {
    if (d.inHours > 0) {
      return '${d.inHours}h ${d.inMinutes.remainder(60)}m';
    }
    return '${d.inMinutes}m ${d.inSeconds.remainder(60)}s';
  }

  static String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'goodMorning';
    if (hour < 17) return 'goodEvening';
    return 'goodNight';
  }

  static String todayKey() => DateFormat('yyyy-MM-dd').format(DateTime.now());

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
