class DayCountdown {
  DayCountdown(this.now);

  final DateTime now;

  static DateTime nepalNow() {
    return DateTime.now().toUtc().add(const Duration(hours: 5, minutes: 45));
  }

  DateTime get start => DateTime.utc(now.year, now.month, now.day, 5);

  DateTime get end => DateTime.utc(now.year, now.month, now.day, 21);

  bool get sleeping => now.isBefore(start) || !now.isBefore(end);

  DateTime get nextStart =>
      now.isBefore(start) ? start : start.add(const Duration(days: 1));

  Duration get remaining =>
      sleeping ? nextStart.difference(now) : end.difference(now);

  double get progress =>
      (now.difference(start).inMilliseconds /
              const Duration(hours: 16).inMilliseconds)
          .clamp(0.0, 1.0)
          .toDouble();

  String get formatted {
    final total = (remaining.inMilliseconds / 1000).ceil();
    final hours = total ~/ 3600;
    final minutes = (total ~/ 60) % 60;
    final seconds = total % 60;

    return '${hours.toString().padLeft(2, '0')}h '
        '${minutes.toString().padLeft(2, '0')}m '
        '${seconds.toString().padLeft(2, '0')}s';
  }

  String get dateLabel {
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${weekdays[now.weekday - 1]}, '
        '${now.day} ${months[now.month - 1]}';
  }
}
