import 'package:flutter_test/flutter_test.dart';
import 'package:personal_timer/data/weekly_timetable.dart';
import 'package:personal_timer/models/class_countdown.dart';
import 'package:personal_timer/models/nepal_time.dart';

void main() {
  DateTime nepalTime(int day, int hour, [int minute = 0]) =>
      DateTime.utc(2026, 12, day, hour, minute).subtract(nepalOffset);

  ClassCountdown at(String code, DateTime instant) =>
      classCountdown(weeklyTimetable[code]!, instant);

  test('All modules select the correct Thursday or Friday class', () {
    final now = nepalTime(10, 7, 30);

    for (final (code, weekday, remaining, room) in [
      (
        'CC5051NT',
        DateTime.thursday,
        const Duration(minutes: 30),
        'TR-04 Sunkoshi',
      ),
      (
        'CT5052NT',
        DateTime.thursday,
        const Duration(hours: 3),
        'TR-04 Sunkoshi',
      ),
      (
        'CS5002NT',
        DateTime.friday,
        const Duration(days: 1, hours: 5),
        'TR-02 Barun',
      ),
      (
        'CS5053NT',
        DateTime.friday,
        const Duration(days: 1, hours: 7),
        'TR-02 Barun',
      ),
    ]) {
      final countdown = at(code, now);

      expect(countdown.isOngoing, isFalse);
      expect(countdown.session.weekday, weekday);
      expect(countdown.session.room, room);
      expect(countdown.remaining, remaining);
      expect(countdown.session.type, 'Tutorial');
    }
  });

  test('Database counts to start, end, then Sunday start', () {
    final start = nepalTime(10, 8);
    final end = nepalTime(10, 9, 30);

    final before = at(
      'CC5051NT',
      start.subtract(const Duration(milliseconds: 1)),
    );

    final ongoing = at('CC5051NT', start);

    final last = at('CC5051NT', end.subtract(const Duration(milliseconds: 1)));

    final next = at('CC5051NT', end);

    expect(before.isOngoing, isFalse);
    expect(before.secondsRemaining, 1);

    expect(ongoing.isOngoing, isTrue);
    expect(ongoing.remaining, const Duration(hours: 1, minutes: 30));

    expect(last.isOngoing, isTrue);
    expect(last.secondsRemaining, 1);

    expect(next.isOngoing, isFalse);
    expect(next.remaining, const Duration(days: 2, hours: 22, minutes: 30));

    expect(next.session.weekday, DateTime.sunday);
    expect(next.session.type, 'Workshop');
    expect(next.session.room, 'TR-06 Bhojpur');
  });

  test(
    'Friday and Saturday roll over to Sunday or Monday and repeat weekly',
    () {
      for (final (code, weekday, sundayOrMondayStart) in [
        ('CC5051NT', DateTime.sunday, nepalTime(13, 8)),
        ('CT5052NT', DateTime.sunday, nepalTime(13, 10, 30)),
        ('CS5002NT', DateTime.monday, nepalTime(14, 12, 30)),
        ('CS5053NT', DateTime.monday, nepalTime(14, 14, 30)),
      ]) {
        for (final now in [nepalTime(11, 23, 59), nepalTime(12, 0)]) {
          final countdown = at(code, now);

          final followingWeek = at(code, now.add(const Duration(days: 7)));

          expect(countdown.session.weekday, weekday);
          expect(countdown.remaining, sundayOrMondayStart.difference(now));

          expect(followingWeek.session, countdown.session);
          expect(followingWeek.remaining, countdown.remaining);
        }

        expect(at(code, sundayOrMondayStart).isOngoing, isTrue);
      }
    },
  );

  test('Friday tutorials start and finish at the correct times', () {
    for (final (code, start, end) in [
      ('CS5002NT', nepalTime(11, 12, 30), nepalTime(11, 14)),
      ('CS5053NT', nepalTime(11, 14, 30), nepalTime(11, 16)),
    ]) {
      final before = at(code, start.subtract(const Duration(seconds: 1)));

      expect(before.isOngoing, isFalse);
      expect(before.secondsRemaining, 1);

      final ongoing = at(code, start);

      expect(ongoing.isOngoing, isTrue);
      expect(ongoing.remaining, const Duration(hours: 1, minutes: 30));

      expect(ongoing.session.type, 'Tutorial');
      expect(ongoing.session.room, 'TR-02 Barun');

      final next = at(code, end);

      expect(next.isOngoing, isFalse);
      expect(next.session.weekday, DateTime.monday);
      expect(next.session.type, 'Workshop');
    }
  });
}
