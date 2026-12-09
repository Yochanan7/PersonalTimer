import 'nepal_time.dart';
import 'weekly_class.dart';

class ClassCountdown {
  const ClassCountdown({
    required this.session,
    required this.remaining,
    required this.isOngoing,
    this.occurrenceDate,
  });

  final WeeklyClass session;
  final Duration remaining;
  final bool isOngoing;
  final DateTime? occurrenceDate;

  int get secondsRemaining =>
      (remaining.inMicroseconds + Duration.microsecondsPerSecond - 1) ~/
      Duration.microsecondsPerSecond;
}

ClassCountdown classCountdown(List<WeeklyClass> timetable, DateTime now) {
  final today = nepalDate(now);
  final midnight = today.subtract(nepalOffset);
  const week = Duration(days: 7);
  ClassCountdown? upcoming;

  for (final session in timetable) {
    final daysAhead = (session.weekday - today.weekday) % 7;

    final date = midnight.add(Duration(days: daysAhead));

    var start = date.add(session.start);
    final end = date.add(session.end);

    if (!now.isBefore(start)) {
      if (now.isBefore(end)) {
        return ClassCountdown(
          session: session,
          remaining: end.difference(now),
          isOngoing: true,
          occurrenceDate: nepalDate(start),
        );
      }

      start = start.add(week);
    }

    final remaining = start.difference(now);

    if (upcoming == null || remaining < upcoming.remaining) {
      upcoming = ClassCountdown(
        session: session,
        remaining: remaining,
        isOngoing: false,
        occurrenceDate: nepalDate(start),
      );
    }
  }

  return upcoming!;
}
