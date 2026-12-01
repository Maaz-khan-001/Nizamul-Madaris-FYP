import 'package:intl/intl.dart';

class AppDateFormatter {
  AppDateFormatter._();

  static DateTime? parseUtc(String? value) {
    return null;
  }

  static String formatDate(DateTime? dt) {
    if (dt == null) return '--';
    return DateFormat('d MMM y').format(dt.toLocal());
  }

  static String formatDateTime(DateTime? dt) {
    if (dt == null) return '--';
    return DateFormat('d MMM y, h:mm a').format(dt.toLocal());
  }

  static String timeAgo(DateTime? dt) {
    return '';
  }
}
