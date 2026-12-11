import 'duration_pill.dart';
import 'activity_gap.dart';
import '../screens/gym_screen.dart';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../utils/gym_schedule.dart';

import 'gym_settings_dialog.dart';

class GymCountdownCard extends StatefulWidget {
  const GymCountdownCard({
    super.key,
    required this.now,
    this.enableNavigation = true,
    this.showDailySummary = false,
  });

  final bool enableNavigation;
  final bool showDailySummary;

  final DateTime now;

  @override
  State<GymCountdownCard> createState() => _GymCountdownCardState();
}

class _GymCountdownCardState extends State<GymCountdownCard> {
  DateTime get now => widget.now;

  int startMinutes = 900;
  int durationMinutes = 90;
  String? sessionDate;
  bool saving = false;
  Map<String, (int, int)> futurePlans = {};

  String get today => '${now.year}-${now.month}-${now.day}';

  @override
  void initState() {
    super.initState();
    loadSchedule();
  }

  Future<void> loadSchedule() async {
    final current = await GymSchedule.load(now);
    final plans = <String, (int, int)>{};

    for (int i = 1; i < 4; i++) {
      final date = now.add(Duration(days: i));
      final plan = await GymSchedule.load(date);
      if (plan != null) {
        plans[GymSchedule.dateKey(date)] = plan;
      }
    }

    if (!mounted) return;

    setState(() {
      sessionDate = today;
      startMinutes = current?.$1 ?? 900;
      durationMinutes = current?.$2 ?? 90;
      futurePlans = plans;
    });
  }

  String formatTime(int minutes) {
    final hour = minutes ~/ 60;
    final minute = minutes % 60;
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;

    return '${displayHour.toString().padLeft(2, '0')}:'
        '${minute.toString().padLeft(2, '0')} $period';
  }

  Future<void> editSchedule() async {
    if (saving) return;
    setState(() => saving = true);

    try {
      final result = await showDialog<bool>(
        context: context,
        builder: (_) => GymSettingsDialog(
          now: now,
          startMinutes: startMinutes,
          durationMinutes: durationMinutes,
        ),
      );

      if (result == true && mounted) {
        await loadSchedule();
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  void didUpdateWidget(covariant GymCountdownCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (GymSchedule.dateKey(oldWidget.now) != today) {
      loadSchedule();
    }
  }

  static const green = Color(0xFF306646);

  String formatDuration(Duration duration) {
    final total = (duration.inMilliseconds / 1000).ceil();
    final hours = total ~/ 3600;
    final minutes = (total ~/ 60) % 60;
    final seconds = total % 60;

    return '${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final effectiveStart = sessionDate == today ? startMinutes : 900;

    final effectiveDuration = sessionDate == today ? durationMinutes : 90;

    final start = DateTime.utc(
      now.year,
      now.month,
      now.day,
    ).add(Duration(minutes: effectiveStart));

    final end = start.add(Duration(minutes: effectiveDuration));

    final ongoing = !now.isBefore(start) && now.isBefore(end);

    final finished = !now.isBefore(end);

    DateTime? futureStart;
    int? futureDuration;

    for (int i = 1; i < 4; i++) {
      final date = DateTime.utc(now.year, now.month, now.day + i);
      final plan = futurePlans[GymSchedule.dateKey(date)];
      if (plan != null) {
        futureStart = date.add(Duration(minutes: plan.$1));
        futureDuration = plan.$2;
        break;
      }
    }

    final nextStart = finished ? (futureStart ?? now) : start;

    final remaining = ongoing ? end.difference(now) : nextStart.difference(now);

    final elapsed = ongoing ? now.difference(start) : Duration.zero;

    final progress =
        (elapsed.inMilliseconds / end.difference(start).inMilliseconds)
            .clamp(0.0, 1.0)
            .toDouble();

    final gymEnd = effectiveStart + effectiveDuration;

    final card = GestureDetector(
      onTap: widget.enableNavigation
          ? () async {
              await Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const GymScreen()),
              );
              if (mounted) await loadSchedule();
            }
          : null,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ongoing ? green : const Color(0xFFE5E5E5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!ongoing &&
                !finished &&
                (effectiveStart <= 1140 ||
                    now.hour * 60 + now.minute >= 1200)) ...[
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
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: ongoing
                        ? const Color(0xFFDCEEE0)
                        : const Color(0xFFF2F2F2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.fitness_center,
                    color: ongoing ? green : Colors.black,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 2),
                      Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text(
                            'Gym',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          DurationPill(
                            minutes: finished
                                ? (futureDuration ?? effectiveDuration)
                                : effectiveDuration,
                          ),
                        ],
                      ),
                      Text(
                        finished
                            ? (futureStart == null
                                  ? 'No upcoming session'
                                  : '${futureStart.day}/${futureStart.month}, '
                                        '${formatTime(futureStart.hour * 60 + futureStart.minute)}')
                            : '${formatTime(effectiveStart)} - '
                                  '${formatTime(effectiveStart + effectiveDuration)}',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                if (ongoing)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCEEE0),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Ongoing',
                      style: TextStyle(color: green, fontSize: 12),
                    ),
                  ),
                IconButton(
                  tooltip: 'Edit gym timing',
                  onPressed: saving ? null : editSchedule,
                  icon: Icon(
                    Icons.settings_outlined,
                    color: ongoing ? green : Colors.grey,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              ongoing
                  ? 'SESSION ENDS IN'
                  : finished
                  ? 'NEXT SESSION IN'
                  : 'GYM STARTS IN',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 10),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                finished && futureStart == null
                    ? 'Not scheduled'
                    : formatDuration(remaining),
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: ongoing ? green : Colors.black,
                ),
              ),
            ),
            if (finished) ...[
              const SizedBox(height: 8),
              const Text(
                "Today's scheduled session ended",
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
            if (ongoing) ...[
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  color: green,
                  backgroundColor: const Color(0xFFDCEEE0),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(formatTime(effectiveStart)),
                  Text(formatTime(gymEnd)),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        const Text(
                          'TIME SPENT',
                          style: TextStyle(color: Colors.grey, fontSize: 11),
                        ),
                        const SizedBox(height: 12),
                        FittedBox(
                          child: Text(
                            formatDuration(elapsed),
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: green,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'of $effectiveDuration minutes',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 100,
                    color: const Color(0xFFE5E5E5),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        SizedBox(
                          width: 100,
                          height: 100,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox.expand(
                                child: CircularProgressIndicator(
                                  value: progress,
                                  strokeWidth: 6,
                                  color: green,
                                  backgroundColor: const Color(0xFFE5EBE6),
                                  strokeCap: StrokeCap.round,
                                ),
                              ),
                              Text(
                                '${(progress * 100).toStringAsFixed(2)}%',
                                style: const TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.bold,
                                  color: green,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'SESSION ELAPSED',
                          style: TextStyle(fontSize: 10, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );

    if (!widget.showDailySummary) return card;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Gap between afternoon coding and gym.
        ActivityGap(
          label: effectiveStart > 900
              ? '${DurationPill.label(effectiveStart - 900)} gap before gym'
              : effectiveStart == 900
              ? 'Back-to-back'
              : gymEnd <= 840
              ? 'Gym scheduled before coding'
              : 'Overlapping activities',
        ),
        card,
        ActivityGap(
          label: gymEnd < 1140
              ? '${DurationPill.label(1140 - gymEnd)} gap before Daiko Dokan'
              : gymEnd == 1140
              ? 'Back-to-back'
              : 'Overlapping evening activities',
        ),
      ],
    );
  }
}
