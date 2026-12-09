import '../models/weekly_class.dart';

const _guildhall = 'LT-01 Guildhall';
const _bhojpur = 'TR-06 Bhojpur';
const _sunkoshi = 'TR-04 Sunkoshi';
const _barun = 'TR-02 Barun';

const weeklyTimetable = {
  'SYP': [
    WeeklyClass(
      weekday: DateTime.monday,
      start: Duration(hours: 8),
      end: Duration(hours: 9, minutes: 30),
      type: 'Mr. Pratik Mishra',
      room: 'Lab-02 Dhankuta',
    ),
  ],
  // Database
  'CC5051NT': [
    WeeklyClass(
      weekday: DateTime.sunday,
      start: Duration(hours: 8),
      end: Duration(hours: 9, minutes: 30),
      type: 'Workshop',
      room: _bhojpur,
    ),
    WeeklyClass(
      weekday: DateTime.wednesday,
      start: Duration(hours: 8),
      end: Duration(hours: 9, minutes: 30),
      type: 'Lecture',
      room: _guildhall,
    ),
    WeeklyClass(
      weekday: DateTime.thursday,
      start: Duration(hours: 8),
      end: Duration(hours: 9, minutes: 30),
      type: 'Tutorial',
      room: _sunkoshi,
    ),
  ],

  // Software Engineering
  'CS5002NT': [
    WeeklyClass(
      weekday: DateTime.monday,
      start: Duration(hours: 12, minutes: 30),
      end: Duration(hours: 14),
      type: 'Workshop',
      room: 'TR-12 Annapurna',
    ),
    WeeklyClass(
      weekday: DateTime.tuesday,
      start: Duration(hours: 12, minutes: 30),
      end: Duration(hours: 14),
      type: 'Lecture',
      room: _guildhall,
    ),
    WeeklyClass(
      weekday: DateTime.friday,
      start: Duration(hours: 12, minutes: 30),
      end: Duration(hours: 14),
      type: 'Tutorial',
      room: _barun,
    ),
  ],

  // Network Operating System
  'CT5052NT': [
    WeeklyClass(
      weekday: DateTime.sunday,
      start: Duration(hours: 10, minutes: 30),
      end: Duration(hours: 12),
      type: 'Workshop',
      room: 'Lab-02 Dhankuta',
    ),
    WeeklyClass(
      weekday: DateTime.wednesday,
      start: Duration(hours: 10, minutes: 30),
      end: Duration(hours: 12),
      type: 'Lecture',
      room: _guildhall,
    ),
    WeeklyClass(
      weekday: DateTime.thursday,
      start: Duration(hours: 10, minutes: 30),
      end: Duration(hours: 12),
      type: 'Tutorial',
      room: _sunkoshi,
    ),
  ],

  // Cloud Computing and IoT
  'CS5053NT': [
    WeeklyClass(
      weekday: DateTime.monday,
      start: Duration(hours: 14, minutes: 30),
      end: Duration(hours: 16),
      type: 'Workshop',
      room: 'Lab-04 Dhaulagiri',
    ),
    WeeklyClass(
      weekday: DateTime.tuesday,
      start: Duration(hours: 14, minutes: 30),
      end: Duration(hours: 16),
      type: 'Lecture',
      room: _guildhall,
    ),
    WeeklyClass(
      weekday: DateTime.friday,
      start: Duration(hours: 14, minutes: 30),
      end: Duration(hours: 16),
      type: 'Tutorial',
      room: _barun,
    ),
  ],
};
