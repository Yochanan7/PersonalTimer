class WeeklyClass {
  const WeeklyClass({
    required this.weekday,
    required this.start,
    required this.end,
    required this.type,
    required this.room,
  });

  final int weekday;
  final Duration start;
  final Duration end;
  final String type;
  final String room;
}
