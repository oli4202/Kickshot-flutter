import 'package:intl/intl.dart';

class Formatters {
  static String currency(num amount) {
    final formatter = NumberFormat('#,##,###');
    return '৳${formatter.format(amount)}';
  }

  static String dateShort(DateTime date) {
    return DateFormat('EEE, d MMM').format(date);
  }

  static String dateFull(DateTime date) {
    return DateFormat('EEEE, d MMMM yyyy').format(date);
  }

  static String timeSlot(int startHour, double durationHours) {
    final startPeriod = startHour >= 12 ? 'PM' : 'AM';
    final startDisplayHour = startHour > 12
        ? startHour - 12
        : (startHour == 0 ? 12 : startHour);

    final endTotalMinutes = (startHour * 60) + (durationHours * 60).round();
    final endHour24 = (endTotalMinutes ~/ 60) % 24;
    final endMinute = endTotalMinutes % 60;
    final endPeriod = endHour24 >= 12 ? 'PM' : 'AM';
    final endDisplayHour = endHour24 > 12
        ? endHour24 - 12
        : (endHour24 == 0 ? 12 : endHour24);

    final minuteStr = endMinute > 0 ? ':${endMinute.toString().padLeft(2, '0')}' : '';
    return '$startDisplayHour:00 $startPeriod – $endDisplayHour$minuteStr $endPeriod';
  }
}

