import '../models/weekly_class.dart';

const churchSchedule = {
  'Choir Practice': WeeklyClass(
    weekday: DateTime.saturday,
    start: Duration(hours: 8, minutes: 30),
    end: Duration(hours: 10),
    type: 'Weekly',
    room: '',
  ),
  'Saturday Service': WeeklyClass(
    weekday: DateTime.saturday,
    start: Duration(hours: 11),
    end: Duration(hours: 13),
    type: 'Weekly',
    room: '',
  ),
  'Youth Fellowship': WeeklyClass(
    weekday: DateTime.saturday,
    start: Duration(hours: 13),
    end: Duration(hours: 14),
    type: 'Weekly',
    room: '',
  ),
  'Home Fellowship': WeeklyClass(
    weekday: DateTime.wednesday,
    start: Duration(hours: 18),
    end: Duration(hours: 19),
    type: 'Weekly',
    room: '',
  ),
};
