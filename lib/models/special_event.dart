import 'nepal_time.dart';

class SpecialEvent {
  const SpecialEvent({
    required this.name,
    required this.year,
    required this.month,
    required this.day,
    this.hour = 0,
    this.minute = 0,
  });

  final String name;
  final int year;
  final int month;
  final int day;
  final int hour;
  final int minute;

  DateTime get date => DateTime.utc(year, month, day);

  DateTime get startsAt =>
      DateTime.utc(year, month, day, hour, minute).subtract(nepalOffset);
}
