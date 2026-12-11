import '../utils/manual_activity_store.dart';
import 'manual_activity_dialog.dart';
import '../utils/gym_schedule.dart';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/daily_schedule.dart';
import '../screens/gym_screen.dart';
import 'gym_settings_dialog.dart';
import 'duration_pill.dart';
import 'activity_gap.dart';

// Every activity uses the same structure.
class DayTimeline extends StatefulWidget {
  const DayTimeline({super.key, required this.now});

  final DateTime now;

  @override
  State<DayTimeline> createState() => _DayTimelineState();
}

class _DayTimelineState extends State<DayTimeline> {
  static const green = Color(0xFF306646);

  int codingStart = 840;
  int codingDuration = 60;
  String? codingDate;
  bool savingCoding = false;

  int gymStart = 900;
  int gymDuration = 90;
  String? gymDate;
  bool saving = false;
  bool showFinished = false;
  String? expandedActivity;

  int selectedDay = 0;
  Map<String, (int, int)> gymPlans = {};
  double swipeDistance = 0;
  Map<String, List<ManualActivity>> manualPlans = {};
  bool manualBusy = false;
  bool manualReady = false;

  @override
  void didUpdateWidget(covariant DayTimeline oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (ManualActivityStore.dateKey(oldWidget.now) != today) {
      selectedDay = 0;
      expandedActivity = null;
      showFinished = false;
      loadManual();
      loadGym();
      loadCoding();
    }
  }

  Future<void> loadManual() async {
    final base = now;
    final plans = <String, List<ManualActivity>>{};
    try {
      for (int i = 0; i < 4; i++) {
        final date = base.add(Duration(days: i));
        plans[ManualActivityStore.dateKey(date)] =
            await ManualActivityStore.load(date);
      }
      if (!mounted || ManualActivityStore.dateKey(base) != today) return;
      setState(() {
        manualPlans = plans;
        manualReady = true;
      });
    } catch (_) {
      if (mounted) {
        setState(() => manualReady = false);
        plannerError();
      }
    }
  }

  void plannerError() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not load or save activities.')),
    );
  }

  Future<void> manageActivity([DailyActivity? activity]) async {
    if (manualBusy || !manualReady) return;
    final base = now;
    final sourceDate = routineDate;
    final sourceKey = ManualActivityStore.dateKey(sourceDate);
    ManualActivity? existing;

    if (activity != null) {
      for (final item in manualPlans[sourceKey] ?? <ManualActivity>[]) {
        if (item.id == activity.manualId) existing = item;
      }
      if (existing == null) return;
    }

    setState(() => manualBusy = true);
    try {
      final result = await showDialog<(int, ManualActivity)>(
        context: context,
        builder: (_) => ManualActivityDialog(
          now: base,
          initialDay: selectedDay,
          activity: existing,
        ),
      );
      if (result == null || !mounted) return;

      final date = base.add(Duration(days: result.$1));
      final items = await ManualActivityStore.load(date);
      final updated = result.$2;

      items.removeWhere((a) => a.id == updated.id);
      items.add(updated);

      await ManualActivityStore.save(date, items);
      await loadManual();

      if (mounted && ManualActivityStore.dateKey(base) == today) {
        setState(() {
          selectedDay = result.$1;
          expandedActivity = null;
        });
      }
    } catch (_) {
      if (mounted) plannerError();
    } finally {
      if (mounted) setState(() => manualBusy = false);
    }
  }

  Future<void> manualAction(DailyActivity a, String action) async {
    if (manualBusy || !manualReady) return;
    if (action == 'edit') {
      await manageActivity(a);
      return;
    }
    final date = routineDate;
    setState(() => manualBusy = true);
    try {
      final items = await ManualActivityStore.load(date);
      final matches = items.where((item) => item.id == a.manualId);
      if (matches.isEmpty) return;
      final item = matches.first;

      if (action == 'remove') {
        if (!mounted) return;
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Remove activity?'),
            content: Text(item.name),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Remove'),
              ),
            ],
          ),
        );
        if (confirmed != true) return;
        items.removeWhere((value) => value.id == item.id);
      } else if (action == 'duplicate') {
        items.add(
          ManualActivity(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            name: item.name,
            category: item.category,
            start: item.start,
            end: item.end,
          ),
        );
      } else {
        return;
      }

      await ManualActivityStore.save(date, items);
      await loadManual();
      if (mounted) setState(() => expandedActivity = null);
    } catch (_) {
      if (mounted) plannerError();
    } finally {
      if (mounted) setState(() => manualBusy = false);
    }
  }

  void selectDay(int day) {
    if (day < 0 || day > 3 || day == selectedDay) return;

    setState(() {
      selectedDay = day;
      expandedActivity = null;
      showFinished = false;
    });
  }

  String dayName(int day) {
    if (day == 0) return 'Today';
    if (day == 1) return 'Tomorrow';

    return const [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ][now.add(Duration(days: day)).weekday - 1];
  }

  DateTime get routineDate => now.add(Duration(days: selectedDay));

  String get routineDateLabel {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return '${days[routineDate.weekday - 1]}, '
        '${routineDate.day}/${routineDate.month}';
  }

  DateTime get now => widget.now;

  String get today => '${now.year}-${now.month}-${now.day}';

  @override
  void initState() {
    super.initState();
    loadManual();
    loadGym();
    loadCoding();
  }

  // Load today's saved gym timing.
  Future<void> loadGym() async {
    final plans = <String, (int, int)>{};

    for (int i = 0; i < 4; i++) {
      final date = now.add(Duration(days: i));
      final plan = await GymSchedule.load(date);
      if (plan != null) {
        plans[GymSchedule.dateKey(date)] = plan;
      }
    }

    if (!mounted) return;

    final current = plans[today];
    setState(() {
      gymPlans = plans;
      gymDate = current == null ? null : today;
      gymStart = current?.$1 ?? 900;
      gymDuration = current?.$2 ?? 90;
    });
  }

  // Only gym timing can be edited.
  Future<void> editGym() async {
    if (saving) return;

    final plan = gymPlans[GymSchedule.dateKey(routineDate)];

    final result = await showDialog<bool>(
      context: context,
      builder: (_) => GymSettingsDialog(
        now: now,
        initialDay: selectedDay,
        startMinutes: plan?.$1 ?? 900,
        durationMinutes: plan?.$2 ?? 90,
      ),
    );

    if (result != true || !mounted) return;

    await loadGym();

    if (mounted) {
      setState(() => expandedActivity = null);
    }
  }

  Future<void> loadCoding() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('coding_session');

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
          codingDate = parts[0];
          codingStart = start;
          codingDuration = duration;
        });
        return;
      }
    }

    setState(() {
      codingDate = null;
      codingStart = 840;
      codingDuration = 60;
    });
  }

  Future<void> editCoding() async {
    if (selectedDay != 0 || savingCoding) return;

    final date = today;

    final picked = await showDialog<(int, ManualActivity)>(
      context: context,
      builder: (_) => ManualActivityDialog(
        now: now,
        initialDay: 0,
        coding: true,
        activity: ManualActivity(
          id: 'default-coding',
          name: 'Coding',
          category: 'Coding',
          start: codingDate == today ? codingStart : 840,
          end: codingDate == today ? codingStart + codingDuration : 900,
        ),
      ),
    );
    final result = picked == null
        ? null
        : (picked.$2.start, picked.$2.end - picked.$2.start);

    if (result == null || !mounted || date != today) return;

    setState(() => savingCoding = true);

    try {
      final prefs = await SharedPreferences.getInstance();

      final saved = await prefs.setString(
        'coding_session',
        '$date|${result.$1}|${result.$2}',
      );

      if (!saved) throw StateError('Save failed');

      if (!mounted) return;

      await loadCoding();

      if (mounted && date == today) {
        setState(() => expandedActivity = null);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save coding timing.')),
        );
      }
    } finally {
      if (mounted) setState(() => savingCoding = false);
    }
  }

  DateTime at(int minutes) {
    return DateTime.utc(
      routineDate.year,
      routineDate.month,
      routineDate.day,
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
        .clamp(0, 345600)
        .toInt();

    final h = (total ~/ 3600).toString().padLeft(2, '0');
    final m = ((total ~/ 60) % 60).toString().padLeft(2, '0');
    final s = (total % 60).toString().padLeft(2, '0');

    return seconds ? '${h}h ${m}m ${s}s' : '${h}h ${m}m';
  }

  List<DailyActivity> activities() {
    return dailyActivities(
      routineDate: routineDate,
      isToday: selectedDay == 0,
      manual: manualPlans[ManualActivityStore.dateKey(routineDate)] ?? const [],
      hasGym: gymPlans.containsKey(GymSchedule.dateKey(routineDate)),
      gymStart: selectedDay == 0
          ? (gymDate == today ? gymStart : 900)
          : (gymPlans[GymSchedule.dateKey(routineDate)]?.$1 ?? 900),
      gymDuration: selectedDay == 0
          ? (gymDate == today ? gymDuration : 90)
          : (gymPlans[GymSchedule.dateKey(routineDate)]?.$2 ?? 90),
      codingStart: codingDate == today ? codingStart : 840,
      codingDuration: codingDate == today ? codingDuration : 60,
    );
  }

  Widget activityCard(DailyActivity a, bool upNext) {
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
                if (a.manualId != null)
                  PopupMenuButton<String>(
                    tooltip: 'Activity options',
                    enabled: !manualBusy,
                    icon: const Icon(
                      Icons.more_vert,
                      size: 18,
                      color: Colors.grey,
                    ),
                    onSelected: (action) => manualAction(a, action),
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: Text('Edit activity'),
                      ),
                      PopupMenuItem(
                        value: 'duplicate',
                        child: Text('Duplicate'),
                      ),
                      PopupMenuItem(value: 'remove', child: Text('Remove')),
                    ],
                  ),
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

            if (finished)
              const Text(
                'Scheduled session ended',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              )
            else if (ongoing)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: sessionProgress(
                      label: 'TIME SPENT',
                      duration: now.difference(start),
                      progress: progress,
                      remaining: false,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: sessionProgress(
                      label: 'TIME LEFT',
                      duration: end.difference(now),
                      progress: 1.0 - progress,
                      remaining: true,
                    ),
                  ),
                ],
              )
            else ...[
              const Text(
                'STARTS IN',
                style: TextStyle(color: Colors.grey, fontSize: 11),
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  countdown(start.difference(now), upNext),
                  style: TextStyle(
                    color: color,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget sessionProgress({
    required String label,
    required Duration duration,
    required double progress,
    required bool remaining,
  }) {
    final accent = remaining ? green : const Color(0xFF666666);
    final seconds = duration.inSeconds < 0 ? 0 : duration.inSeconds;
    final hours = (seconds ~/ 3600).toString().padLeft(2, '0');
    final minutes = ((seconds ~/ 60) % 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    final value = progress.clamp(0.0, 1.0).toDouble();

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: remaining ? const Color(0xFFDCEEE0) : const Color(0xFFE9ECE9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              label,
              style: TextStyle(
                color: accent,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              '$hours:$minutes:$secs',
              style: TextStyle(
                color: accent,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: value,
            minHeight: 6,
            color: accent,
            backgroundColor: remaining
                ? const Color(0xFFC5DBCC)
                : const Color(0xFFD1D5D1),
            borderRadius: BorderRadius.circular(8),
          ),
          const SizedBox(height: 8),
          Text(
            '${(value * 100).toStringAsFixed(1)}%',
            style: TextStyle(
              color: accent,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${(seconds / 60).toStringAsFixed(1)} min',
            style: TextStyle(color: accent, fontSize: 11),
          ),
        ],
      ),
    );
  }

  String activityKey(DailyActivity a) =>
      '$selectedDay-${a.manualId ?? '${a.name}-${a.start}'}';

  Widget compactActivity(DailyActivity a, {bool upNext = false}) {
    final start = at(a.start);
    final end = at(a.end);
    final finished = !now.isBefore(end);
    final ongoing = !now.isBefore(start) && now.isBefore(end);
    final key = activityKey(a);
    final expanded = expandedActivity == key;

    final color = ongoing
        ? green
        : finished
        ? Colors.grey
        : Colors.black;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 60,
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      timeLabel(a.start),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      timeLabel(a.end),
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),

            // Vertical timeline and status dot.
            SizedBox(
              width: 16,
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  Container(width: 1, color: const Color(0xFFE0E0E0)),
                  Positioned(
                    top: 16,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: ongoing
                            ? green
                            : upNext
                            ? Colors.black87
                            : Colors.grey.shade400,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: ongoing ? const Color(0xFFF0F8F2) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: ongoing ? green : const Color(0xFFE5E5E5),
                  ),
                ),
                child: Column(
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => setState(() {
                        expandedActivity = expanded ? null : key;
                      }),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Icon(a.icon, size: 19, color: color),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    a.name,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: color,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    finished
                                        ? 'Session ended'
                                        : '${ongoing ? "Ends in" : "In"} '
                                              '${countdown((ongoing ? end : start).difference(now), ongoing || upNext)}',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: ongoing
                                          ? green
                                          : Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              expanded ? Icons.expand_less : Icons.expand_more,
                              size: 18,
                              color: Colors.grey,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (expanded)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                        child: Column(
                          children: [
                            activityCard(a, false),
                            if (a.name == 'Coding' &&
                                a.manualId == null &&
                                selectedDay == 0)
                              TextButton.icon(
                                icon: const Icon(Icons.settings_outlined),
                                label: const Text('Edit coding time'),
                                onPressed: savingCoding ? null : editCoding,
                              ),

                            if (a.gym)
                              TextButton.icon(
                                icon: const Icon(Icons.fitness_center),
                                label: const Text('Open workout'),
                                onPressed: () async {
                                  await Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => const GymScreen(),
                                    ),
                                  );
                                  if (mounted) await loadGym();
                                },
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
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

    final planned = occupiedSeconds(list, 0, 86400) ~/ 60;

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
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$count activities',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                IconButton(
                  tooltip: 'Add activity',
                  onPressed: manualBusy || !manualReady
                      ? null
                      : () => manageActivity(),
                  icon: const Icon(Icons.add, size: 16, color: Colors.grey),
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
          ],
        ),
      );
    }

    final remaining = list.where((a) => now.isBefore(at(a.end))).toList();

    final gaps = <DailyActivity, String>{};
    int? visibleEnd;

    for (final a in remaining) {
      if (visibleEnd != null) {
        final gap = a.start - visibleEnd;
        final overlapEnd = visibleEnd < a.end ? visibleEnd : a.end;

        gaps[a] = gap > 0
            ? '${DurationPill.label(gap)} gap'
            : gap == 0
            ? 'Back-to-back'
            : '${DurationPill.label(overlapEnd - a.start)} schedule overlap';
      }

      if (visibleEnd == null || a.end > visibleEnd) {
        visibleEnd = a.end;
      }
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragStart: (_) {
        swipeDistance = 0;
      },
      onHorizontalDragUpdate: (details) {
        swipeDistance += details.delta.dx;
      },
      onHorizontalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;

        if (swipeDistance < -45 || velocity < -350) {
          selectDay(selectedDay + 1);
        } else if (swipeDistance > 45 || velocity > 350) {
          selectDay(selectedDay - 1);
        }

        swipeDistance = 0;
      },
      onHorizontalDragCancel: () {
        swipeDistance = 0;
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'My routine',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              Text(
                '${DurationPill.label(planned)} planned',
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dayName(selectedDay),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      routineDateLabel,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),

              // Compact, tappable pagination indicators.
              for (int i = 0; i < 4; i++)
                Semantics(
                  button: true,
                  selected: selectedDay == i,
                  label: dayName(i),
                  child: Tooltip(
                    message: dayName(i),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => selectDay(i),
                      child: SizedBox(
                        width: 28,
                        height: 44,
                        child: Center(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: selectedDay == i ? 18 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: selectedDay == i
                                  ? Colors.black87
                                  : const Color(0xFFCCCCCC),
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 12),

          heading('Timeline', remaining.length),

          for (final a in remaining) ...[
            if (gaps.containsKey(a))
              Padding(
                padding: const EdgeInsets.only(left: 84),
                child: ActivityGap(label: gaps[a]!),
              ),
            compactActivity(
              a,
              upNext:
                  selectedDay == 0 &&
                  upcoming.isNotEmpty &&
                  identical(a, upcoming.first),
            ),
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
              for (final a in finished) ...[compactActivity(a)],
          ],
        ],
      ),
    );
  }
}
