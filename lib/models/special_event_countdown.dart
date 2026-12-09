import 'special_event.dart';

class SpecialEventCountdown {
  const SpecialEventCountdown({
    required this.event,
    required this.remaining,
    required this.isCompleted,
  });

  final SpecialEvent event;
  final Duration remaining;
  final bool isCompleted;

  int get secondsRemaining =>
      (remaining.inMicroseconds + Duration.microsecondsPerSecond - 1) ~/
      Duration.microsecondsPerSecond;
}

SpecialEventCountdown specialEventCountdown(SpecialEvent event, DateTime now) {
  final completed = !now.isBefore(event.startsAt);

  return SpecialEventCountdown(
    event: event,
    remaining: completed ? Duration.zero : event.startsAt.difference(now),
    isCompleted: completed,
  );
}
