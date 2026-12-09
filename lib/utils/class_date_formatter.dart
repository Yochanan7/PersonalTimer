class ClassDateFormatter {
  static const weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String dayLabel(DateTime date, DateTime now) {
    final today = DateTime.utc(now.year, now.month, now.day);

    final target = DateTime.utc(date.year, date.month, date.day);

    final difference = target.difference(today).inDays;

    if (difference == 0) return 'Today';
    if (difference == 1) return 'Tomorrow';

    return weekdays[date.weekday - 1];
  }

  static String dateLabel(DateTime date, DateTime now) {
    final day = dayLabel(date, now);
    final formatted = '${date.day} ${months[date.month - 1]}';

    if (day == 'Today' || day == 'Tomorrow') {
      return '${weekdays[date.weekday - 1]}, $formatted';
    }

    return formatted;
  }

  static String fullDate(DateTime date) {
    return '${weekdays[date.weekday - 1]}, '
        '${date.day} ${months[date.month - 1]} '
        '${date.year}';
  }
}
