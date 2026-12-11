class DayCountdown {
  DayCountdown(this.now, {this.startMinutes = 300, this.endMinutes = 1260})
    : assert(startMinutes >= 0),
      assert(endMinutes < 1440),
      assert(endMinutes > startMinutes);

  final int startMinutes;
  final int endMinutes;

  final DateTime now;

  static DateTime nepalNow() {
    return DateTime.now().toUtc().add(const Duration(hours: 5, minutes: 45));
  }

  DateTime get start => DateTime.utc(
    now.year,
    now.month,
    now.day,
  ).add(Duration(minutes: startMinutes));

  DateTime get end => DateTime.utc(
    now.year,
    now.month,
    now.day,
  ).add(Duration(minutes: endMinutes));

  bool get sleeping => now.isBefore(start) || !now.isBefore(end);

  DateTime get nextStart =>
      now.isBefore(start) ? start : start.add(const Duration(days: 1));

  Duration get remaining =>
      sleeping ? nextStart.difference(now) : end.difference(now);

  double get progress =>
      (now.difference(start).inMilliseconds /
              end.difference(start).inMilliseconds)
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
