import 'manual_activity_store.dart';
import 'gym_schedule.dart';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/church_schedule.dart';
import 'college_timetable.dart';

class DailyActivity {
  const DailyActivity(
    this.name,
    this.start,
    this.end,
    this.icon, {
    this.details = '',
    this.gym = false,
    this.manualId,
  });

  final String name;
  final int start;
  final int end;
  final IconData icon;
  final String details;
  final bool gym;
  final String? manualId;
}

IconData collegeIcon(String name) {
  if (name == 'Databases') return Icons.storage;
  if (name == 'Network Operating System') {
    return Icons.account_tree_outlined;
  }
  if (name == 'IoT') return Icons.sensors;
  return Icons.computer;
}

// Build today's routine from the permanent timetable.
List<DailyActivity> dailyActivities({
  required DateTime routineDate,
  required bool isToday,
  bool hasGym = false,
  List<ManualActivity> manual = const [],
  required int gymStart,
  required int gymDuration,
  required int codingStart,
  required int codingDuration,
}) {
  final start = gymStart;
  final duration = gymDuration;

  return [
    for (final entry in churchSchedule.entries)
      if (entry.value.weekday == routineDate.weekday)
        DailyActivity(
          entry.key,
          entry.value.start.inMinutes,
          entry.value.end.inMinutes,
          Icons.church_outlined,
          details: 'Church · Weekly activity',
        ),

    for (final c in CollegeTimetable.forDay(routineDate))
      DailyActivity(
        c.name,
        c.start,
        c.end,
        collegeIcon(c.name),
        details: '${c.type} · ${c.location}',
      ),
    if (isToday)
      DailyActivity(
        'Coding',
        codingStart,
        codingStart + codingDuration,
        Icons.code,
      ),

    if (isToday || hasGym)
      DailyActivity(
        'Gym',
        start,
        start + duration,
        Icons.fitness_center,
        gym: true,
      ),
    for (final a in manual)
      DailyActivity(
        a.name,
        a.start,
        a.end,
        manualActivityIcon(a.category),
        manualId: a.id,
      ),
    const DailyActivity('Daiko Dokan', 1140, 1200, Icons.code),
    const DailyActivity('Time for God', 1200, 1260, Icons.menu_book_outlined),
  ]..sort((a, b) => a.start.compareTo(b.start));
}

class DailySettings {
  const DailySettings({
    this.start = 300,
    this.end = 1260,
    this.gymStart = 900,
    this.gymDuration = 90,
    this.codingStart = 840,
    this.codingDuration = 60,
    this.date = '',
    this.manual = const [],
  });

  final int start;
  final int end;
  final int gymStart;
  final int gymDuration;
  final int codingStart;
  final int codingDuration;
  final String date;
  final List<ManualActivity> manual;

  static String dateKey(DateTime now) => '${now.year}-${now.month}-${now.day}';

  static Future<DailySettings> load(DateTime now) async {
    final prefs = await SharedPreferences.getInstance();
    final date = dateKey(now);

    int start = 300;
    int end = 1260;

    final window = prefs.getString('daily_window')?.split('|') ?? [];

    if (window.length == 2) {
      final a = int.tryParse(window[0]);
      final b = int.tryParse(window[1]);

      if (a != null && b != null && a >= 0 && b < 1440 && a < b) {
        start = a;
        end = b;
      }
    }

    (int, int) session(String key, int defaultStart, int defaultDuration) {
      final parts = prefs.getString(key)?.split('|') ?? [];

      if (parts.length == 3 && parts[0] == date) {
        final a = int.tryParse(parts[1]);
        final b = int.tryParse(parts[2]);

        if (a != null &&
            b != null &&
            a >= 300 &&
            b >= 30 &&
            b <= 180 &&
            a + b <= 1260) {
          return (a, b);
        }
      }

      return (defaultStart, defaultDuration);
    }

    final gym = await GymSchedule.load(now) ?? (900, 90);
    final coding = session('coding_session', 840, 60);

    return DailySettings(
      start: start,
      end: end,
      gymStart: gym.$1,
      gymDuration: gym.$2,
      codingStart: coding.$1,
      codingDuration: coding.$2,
      date: date,
      manual: await ManualActivityStore.load(now),
    );
  }

  List<DailyActivity> activities(DateTime now) {
    final valid = date == dateKey(now);

    return dailyActivities(
      routineDate: now,
      isToday: true,
      manual: valid ? manual : const [],
      gymStart: valid ? gymStart : 900,
      gymDuration: valid ? gymDuration : 90,
      codingStart: valid ? codingStart : 840,
      codingDuration: valid ? codingDuration : 60,
    );
  }
}

// Calculate occupied time without counting overlaps twice.
int occupiedSeconds(List<DailyActivity> activities, int from, int until) {
  if (until <= from) return 0;

  final sorted = [...activities]..sort((a, b) => a.start.compareTo(b.start));

  int coveredUntil = from;
  int total = 0;

  for (final a in sorted) {
    final start = (a.start * 60).clamp(from, until).toInt();

    final end = (a.end * 60).clamp(from, until).toInt();

    final effectiveStart = start > coveredUntil ? start : coveredUntil;

    if (end > effectiveStart) {
      total += end - effectiveStart;
    }

    if (end > coveredUntil) {
      coveredUntil = end;
    }
  }

  return total;
}

int scheduleOverlaps(List<DailyActivity> activities) {
  final sorted = [...activities]..sort((a, b) => a.start.compareTo(b.start));

  int end = 0;
  int conflicts = 0;

  for (final a in sorted) {
    if (a.start < end) conflicts++;
    if (a.end > end) end = a.end;
  }

  return conflicts;
}

IconData manualActivityIcon(String category) {
  switch (category) {
    case 'Study':
      return Icons.school_outlined;
    case 'Coding':
      return Icons.code;
    case 'Futsal':
      return Icons.sports_soccer;
    case 'Guitar Practice':
      return Icons.music_note;
    case 'Bible Study':
      return Icons.menu_book_outlined;
    case 'Prayer':
      return Icons.favorite_border;
    case 'Rest':
      return Icons.bedtime_outlined;
    default:
      return Icons.event_note_outlined;
  }
}
