// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../utils/daily_schedule.dart';

class DayOverviewCard extends StatelessWidget {
  const DayOverviewCard({
    super.key,
    required this.now,
    required this.settings,
    required this.onTap,
  });

  final DateTime now;
  final DailySettings settings;
  final VoidCallback onTap;

  static const green = Color(0xFF306646);
  static const muted = Color(0xFF666666);

  String shortTime(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds ~/ 60) % 60;
    return '${h}h ${m.toString().padLeft(2, '0')}m';
  }

  String countdown(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds ~/ 60) % 60;
    final s = seconds % 60;

    return '${h.toString().padLeft(2, '0')}:'
        '${m.toString().padLeft(2, '0')}:'
        '${s.toString().padLeft(2, '0')}';
  }

  String clock(int minutes) {
    final hour = minutes ~/ 60;
    final h = hour % 12 == 0 ? 12 : hour % 12;
    final m = (minutes % 60).toString().padLeft(2, '0');

    return '$h:$m ${hour >= 12 ? 'PM' : 'AM'}';
  }

  Widget metric(
    String label,
    String value, {
    double size = 20,
    Color color = green,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: muted)),
        const SizedBox(height: 6),
        SizedBox(
          width: double.infinity,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: size,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final activities = settings.activities(now);

    final current = now.hour * 3600 + now.minute * 60 + now.second;

    final start = settings.start * 60;
    final end = settings.end * 60;
    final total = end - start;

    final elapsed = (current - start).clamp(0, total).toInt();

    final left = total - elapsed;
    final progress = elapsed / total;

    final planned = occupiedSeconds(activities, 0, 86400);

    final remainingStart = current.clamp(start, end).toInt();

    final occupied = occupiedSeconds(activities, remainingStart, end);

    final free = (left - occupied).clamp(0, left).toInt();

    final ongoing = activities
        .where((a) => current >= a.start * 60 && current < a.end * 60)
        .toList();

    final upcoming = activities.where((a) => current < a.start * 60).toList();

    final DailyActivity? focus = ongoing.isNotEmpty
        ? ongoing.first
        : upcoming.isNotEmpty
        ? upcoming.first
        : null;

    final active = ongoing.isNotEmpty;
    final overlaps = scheduleOverlaps(activities);

    return Material(
      color: const Color(0xFFF0F6F1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFDCE8DF)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.wb_sunny_outlined, color: green),
                  SizedBox(width: 10),
                  Text(
                    'My Day',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w600,
                      color: green,
                    ),
                  ),
                  Spacer(),
                  Icon(Icons.arrow_outward, color: green),
                ],
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: metric(
                      'TIME SPENT',
                      shortTime(elapsed),
                      size: 28,
                      color: muted,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: metric('TIME LEFT', shortTime(left), size: 28),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 7,
                  color: green,
                  backgroundColor: const Color(0xFFD8E5DA),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${(progress * 100).toStringAsFixed(1)}% passed',
                    style: const TextStyle(fontSize: 11, color: muted),
                  ),
                  Text(
                    '${((1 - progress) * 100).toStringAsFixed(1)}% left',
                    style: const TextStyle(fontSize: 11, color: muted),
                  ),
                ],
              ),
              if (current < start || current >= end) ...[
                const SizedBox(height: 12),
                Text(
                  'Next day starts in '
                  '${countdown(current < start ? start - current : 86400 - current + start)}',
                  style: const TextStyle(fontSize: 12, color: green),
                ),
              ],
              const SizedBox(height: 12),
              const Divider(color: Color(0xFFD8E5DA)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: metric('Activities', '${activities.length}')),
                  const SizedBox(width: 8),
                  Expanded(child: metric('Planned', shortTime(planned))),
                  const SizedBox(width: 8),
                  Expanded(child: metric('Free time left', shortTime(free))),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      focus == null
                          ? 'TODAY'
                          : active
                          ? 'IN PROGRESS'
                          : 'UP NEXT',
                      style: const TextStyle(
                        fontSize: 11,
                        letterSpacing: 0.8,
                        color: muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (focus == null)
                      const Text('No remaining activities today')
                    else ...[
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0F6F1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(focus.icon, color: green),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  focus.name,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${clock(focus.start)} – ${clock(focus.end)}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Text(
                            active ? 'Ends in' : 'Starts in',
                            style: const TextStyle(fontSize: 12, color: muted),
                          ),
                          const SizedBox(width: 12),

                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Text(
                                countdown(
                                  (active ? focus.end : focus.start) * 60 -
                                      current,
                                ),
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: green,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (ongoing.length > 1)
                        Text(
                          '${ongoing.length} activities in progress',
                          style: const TextStyle(fontSize: 11, color: muted),
                        ),
                    ],
                  ],
                ),
              ),
              if (overlaps > 0) ...[
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      size: 17,
                      color: Color(0xFFA16A24),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '$overlaps schedule ${overlaps == 1 ? "overlap" : "overlaps"} today',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFFA16A24),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
