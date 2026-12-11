
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_timer/data/weekly_timetable.dart';
import 'package:personal_timer/models/class_countdown.dart';
import 'package:personal_timer/models/nepal_time.dart';

void main() {
  final schedule = weeklyTimetable['SYP']!;

  DateTime nepalTime(int day, int hour, int minute) =>
      DateTime.utc(2026, 12, day, hour, minute)
          .subtract(nepalOffset);

  test('SYP counts down to Monday 8 AM', () {
    final result = classCountdown(
      schedule,
      nepalTime(14, 7, 30),
    );

    expect(result.isOngoing, isFalse);
    expect(result.remaining, const Duration(minutes: 30));
    expect(result.session.room, 'Lab-02 Dhankuta');
  });

  test('SYP becomes ongoing at 8 AM', () {
    final result = classCountdown(
      schedule,
      nepalTime(14, 8, 0),
    );

    expect(result.isOngoing, isTrue);
    expect(
      result.remaining,
      const Duration(hours: 1, minutes: 30),
    );
  });

  test('SYP repeats next Monday after finishing', () {
    final result = classCountdown(
      schedule,
      nepalTime(14, 9, 30),
    );

    expect(result.isOngoing, isFalse);
    expect(
      result.occurrenceDate,
      DateTime.utc(2026, 12, 21),
    );
    expect(
      result.remaining,
      const Duration(days: 6, hours: 22, minutes: 30),
    );
  });
}
