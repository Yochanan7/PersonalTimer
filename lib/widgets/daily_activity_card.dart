import 'duration_pill.dart';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class DailyActivityCard extends StatelessWidget {
  // Information received from My Day.
  const DailyActivityCard({
    super.key,
    required this.name,
    required this.icon,
    required this.startHour,
    required this.endHour,
    required this.now,
  });

  final String name;
  final IconData icon;
  final int startHour;
  final int endHour;
  final DateTime now;

  static const green = Color(0xFF306646);

  // Convert remaining seconds into readable time.
  String formatDuration(Duration duration) {
    final total = (duration.inMilliseconds / 1000).ceil();
    final h = total ~/ 3600;
    final m = (total ~/ 60) % 60;
    final s = total % 60;

    return '${h.toString().padLeft(2, '0')}h '
        '${m.toString().padLeft(2, '0')}m '
        '${s.toString().padLeft(2, '0')}s';
  }

  String formatHour(int hour) {
    final display = hour % 12 == 0 ? 12 : hour % 12;
    return '${display.toString().padLeft(2, '0')}:00 '
        '${hour >= 12 ? 'PM' : 'AM'}';
  }

  @override
  Widget build(BuildContext context) {
    // Calculate today's activity schedule.
    final start = DateTime.utc(now.year, now.month, now.day, startHour);

    final end = DateTime.utc(now.year, now.month, now.day, endHour);

    // Determine the current activity status.
    final ongoing = !now.isBefore(start) && now.isBefore(end);

    final finished = !now.isBefore(end);

    final target = ongoing
        ? end
        : finished
        ? start.add(const Duration(days: 1))
        : start;

    final remaining = target.difference(now);

    final progress =
        (now.difference(start).inMilliseconds /
                end.difference(start).inMilliseconds)
            .clamp(0.0, 1.0)
            .toDouble();

    // Build the visual countdown card.
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: ongoing ? const Color(0xFFF0F8F2) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ongoing ? green : const Color(0xFFE5E5E5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                child: Icon(icon, color: ongoing ? green : Colors.black),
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
                          name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        DurationPill(minutes: (endHour - startHour) * 60),
                      ],
                    ),
                    Text(
                      finished
                          ? 'Tomorrow, ${formatHour(startHour)}'
                          : '${formatHour(startHour)} - '
                                '${formatHour(endHour)}',
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
              if (ongoing)
                const Text('Ongoing', style: TextStyle(color: green)),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            ongoing
                ? 'SESSION ENDS IN'
                : finished
                ? 'NEXT SESSION IN'
                : 'STARTS IN',
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              ongoing
                  ? formatDuration(remaining)
                  : formatDuration(remaining).substring(0, 7),
              style: TextStyle(
                fontSize: 32,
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

          // Show progress only during the activity.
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
                Text(
                  '${now.difference(start).inMinutes} min elapsed',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                Text(
                  '${(progress * 100).toStringAsFixed(1)}% complete',
                  style: const TextStyle(color: green, fontSize: 12),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
