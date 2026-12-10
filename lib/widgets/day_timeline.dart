// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/college_timetable.dart';
import '../screens/gym_screen.dart';
import 'gym_settings_dialog.dart';
import 'duration_pill.dart';
import 'activity_gap.dart';

// Every activity uses the same structure.
class _Activity {
  const _Activity(
    this.name,
    this.start,
    this.end,
    this.icon, {
    this.details = '',
    this.gym = false,
  });

  final String name;
  final int start;
  final int end;
  final IconData icon;
  final String details;
  final bool gym;
}

class DayTimeline extends StatefulWidget {
  const DayTimeline({super.key, required this.now});

  final DateTime now;

  @override
  State<DayTimeline> createState() => _DayTimelineState();
}

class _DayTimelineState extends State<DayTimeline> {
  static const green = Color(0xFF306646);

  int gymStart = 900;
  int gymDuration = 90;
  String? gymDate;
  bool saving = false;
  bool showFinished = false;

  DateTime get now => widget.now;

  String get today => '${now.year}-${now.month}-${now.day}';

  @override
  void initState() {
    super.initState();
    loadGym();
  }

  // Load today's saved gym timing.
  Future<void> loadGym() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('gym_session');

    if (!mounted) return;

    final parts = saved?.split('|') ?? [];

    if (parts.length == 3 && parts[0] == today) {
      final start = int.tryParse(parts[1]);
      final duration = int.tryParse(parts[2]);

      if (start != null &&
          duration != null &&
          start >= 300 &&
          duration >= 30 &&
          duration <= 180 &&
          start + duration <= 1260) {
        setState(() {
          gymDate = parts[0];
          gymStart = start;
          gymDuration = duration;
        });
        return;
      }
    }

    setState(() {
      gymDate = null;
      gymStart = 900;
      gymDuration = 90;
    });
  }

  // Only gym timing can be edited.
  Future<void> editGym() async {
    final date = today;

    final result = await showDialog<(int, int)>(
      context: context,
      builder: (_) => GymSettingsDialog(
        startMinutes: gymDate == today ? gymStart : 900,
        durationMinutes: gymDate == today ? gymDuration : 90,
      ),
    );

    if (result == null || !mounted || date != today) return;

    setState(() => saving = true);

    try {
      final prefs = await SharedPreferences.getInstance();

      final saved = await prefs.setString(
        'gym_session',
        '$date|${result.$1}|${result.$2}',
      );

      if (!saved) throw StateError('Save failed');

      if (!mounted) return;

      await loadGym();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save gym timing.')),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  DateTime at(int minutes) {
    return DateTime.utc(
      now.year,
      now.month,
      now.day,
    ).add(Duration(minutes: minutes));
  }

  String timeLabel(int minutes) {
    final hour = minutes ~/ 60;
    final minute = minutes % 60;
    final h = hour % 12 == 0 ? 12 : hour % 12;

    return '${h.toString().padLeft(2, '0')}:'
        '${minute.toString().padLeft(2, '0')} '
        '${hour >= 12 ? 'PM' : 'AM'}';
  }

  String countdown(Duration duration, bool seconds) {
    final total = (duration.inMilliseconds / 1000)
        .ceil()
        .clamp(0, 86400)
        .toInt();

    final h = (total ~/ 3600).toString().padLeft(2, '0');
    final m = ((total ~/ 60) % 60).toString().padLeft(2, '0');
    final s = (total % 60).toString().padLeft(2, '0');

    return seconds ? '${h}h ${m}m ${s}s' : '${h}h ${m}m';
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
  List<_Activity> activities() {
    final start = gymDate == today ? gymStart : 900;
    final duration = gymDate == today ? gymDuration : 90;

    return [
      for (final c in CollegeTimetable.forDay(now))
        _Activity(
          c.name,
          c.start,
          c.end,
          collegeIcon(c.name),
          details: '${c.type} · ${c.location}',
        ),
      const _Activity('Coding — Session 1', 840, 900, Icons.code),
      _Activity(
        'Gym',
        start,
        start + duration,
        Icons.fitness_center,
        gym: true,
      ),
      const _Activity('Daiko Dokan', 1140, 1200, Icons.code),
      const _Activity('Time for God', 1200, 1260, Icons.menu_book_outlined),
    ]..sort((a, b) => a.start.compareTo(b.start));
  }

  Widget activityCard(_Activity a, bool upNext) {
    final start = at(a.start);
    final end = at(a.end);

    final finished = !now.isBefore(end);
    final ongoing = !now.isBefore(start) && now.isBefore(end);

    final color = finished
        ? Colors.grey.shade600
        : ongoing
        ? green
        : Colors.black;

    final progress =
        (now.difference(start).inMilliseconds /
                end.difference(start).inMilliseconds)
            .clamp(0.0, 1.0)
            .toDouble();

    return GestureDetector(
      onTap: a.gym
          ? () async {
              await Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const GymScreen()),
              );
              if (mounted) await loadGym();
            }
          : null,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: finished
              ? const Color(0xFFF6F6F6)
              : ongoing
              ? const Color(0xFFF0F8F2)
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ongoing ? green : const Color(0xFFE5E5E5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (upNext) ...[
              const Text(
                'UP NEXT',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 12),
            ],
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: ongoing
                        ? const Color(0xFFDCEEE0)
                        : const Color(0xFFEEEEEE),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(a.icon, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            a.name,
                            style: TextStyle(
                              color: color,
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          DurationPill(minutes: a.end - a.start),
                        ],
                      ),
                      Text(
                        '${timeLabel(a.start)} – ${timeLabel(a.end)}',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                      if (a.details.isNotEmpty)
                        Text(
                          a.details,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                ),
                if (finished)
                  const Icon(Icons.check_circle_outline, color: Colors.grey),
                if (a.gym)
                  IconButton(
                    tooltip: 'Edit gym timing',
                    onPressed: saving ? null : editGym,
                    icon: const Icon(
                      Icons.settings_outlined,
                      color: Colors.grey,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),

            // Finished activities become compact grey cards.
            if (finished)
              const Text(
                'Scheduled session ended',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              )
            else ...[
              Text(
                ongoing ? 'SESSION ENDS IN' : 'STARTS IN',
                style: const TextStyle(color: Colors.grey, fontSize: 11),
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  countdown(
                    (ongoing ? end : start).difference(now),
                    ongoing || upNext,
                  ),
                  style: TextStyle(
                    color: color,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (ongoing) ...[
                const SizedBox(height: 16),
                LinearProgressIndicator(
                  value: progress,
                  minHeight: 7,
                  color: green,
                  backgroundColor: const Color(0xFFDCEEE0),
                  borderRadius: BorderRadius.circular(8),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${now.difference(start).inMinutes} min elapsed',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    Text(
                      '${(progress * 100).toStringAsFixed(1)}% passed',
                      style: const TextStyle(fontSize: 12, color: green),
                    ),
                  ],
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = activities();

    // Separate activities by their current status.
    final finished = list.where((a) => !now.isBefore(at(a.end))).toList();

    final ongoing = list
        .where((a) => !now.isBefore(at(a.start)) && now.isBefore(at(a.end)))
        .toList();

    final upcoming = list.where((a) => now.isBefore(at(a.start))).toList();

    // Count overlapping planned minutes only once.
    int planned = 0;
    int previousEnd = 0;

    for (final a in list) {
      final coveredStart = previousEnd > a.start ? previousEnd : a.start;

      if (a.end > coveredStart) {
        planned += a.end - coveredStart;
      }

      if (a.end > previousEnd) {
        previousEnd = a.end;
      }
    }

    // Reusable section heading.
    Widget heading(String name, int count) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              name,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            Text(
              '$count activities',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      );
    }

    // Calculate gaps between visible activities.
    Widget gapBetween(int previousEnd, int nextStart, int nextEnd) {
      final gap = nextStart - previousEnd;
      final overlapEnd = previousEnd < nextEnd ? previousEnd : nextEnd;

      return ActivityGap(
        label: gap > 0
            ? '${DurationPill.label(gap)} gap'
            : gap == 0
            ? 'Back-to-back'
            : '${DurationPill.label(overlapEnd - nextStart)} schedule overlap',
      );
    }

    int? visibleEnd;

    for (final a in ongoing) {
      if (visibleEnd == null || a.end > visibleEnd) {
        visibleEnd = a.end;
      }
    }

    final upcomingWidgets = <Widget>[];

    for (int i = 0; i < upcoming.length; i++) {
      final a = upcoming[i];

      if (visibleEnd != null) {
        upcomingWidgets.add(gapBetween(visibleEnd, a.start, a.end));
      }

      upcomingWidgets.add(activityCard(a, i == 0));

      if (visibleEnd == null || a.end > visibleEnd) {
        visibleEnd = a.end;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Today's routine",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            Text(
              '${DurationPill.label(planned)} planned',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Current activities always appear first.
        if (ongoing.isNotEmpty) ...[
          heading('Happening now', ongoing.length),
          for (final a in ongoing) ...[
            activityCard(a, false),
            const SizedBox(height: 12),
          ],
        ],

        // Upcoming activities appear second.
        if (upcoming.isNotEmpty) ...[
          heading('Upcoming', upcoming.length),
          ...upcomingWidgets,
        ],

        if (ongoing.isEmpty && upcoming.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              "No remaining activities today",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ),

        const SizedBox(height: 20),
        const Divider(),

        // Finished activities are hidden until requested.
        if (finished.isNotEmpty) ...[
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              setState(() => showFinished = !showFinished);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_outline, color: Colors.grey),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Finished activities',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          '${finished.length} scheduled sessions ended',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(showFinished ? Icons.expand_less : Icons.expand_more),
                ],
              ),
            ),
          ),
          if (showFinished)
            for (final a in finished) ...[
              activityCard(a, false),
              const SizedBox(height: 10),
            ],
        ],
      ],
    );
  }
}
