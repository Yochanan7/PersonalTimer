// Use SDK Material widgets to keep dependencies SDK-only.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/class_countdown.dart';
import '../models/nepal_time.dart';
import '../utils/class_date_formatter.dart';

class ClassCountdownCard extends StatelessWidget {
  const ClassCountdownCard({
    required this.moduleName,
    required this.countdown,
    required this.onTap,
    this.now,
    super.key,
  });

  final String moduleName;
  final ClassCountdown countdown;
  final VoidCallback? onTap;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final session = countdown.session;
    final seconds = countdown.secondsRemaining;
    final duration = session.end - session.start;

    final durationLabel = countdown.isOngoing
        ? '${_remainingTime(seconds)} remaining'
        : '${_formatDuration(duration)} duration';

    final today = nepalDate(now ?? DateTime.now());

    final classDate = countdown.occurrenceDate;

    final dayLabel = classDate == null
        ? ClassDateFormatter.weekdays[session.weekday - 1]
        : ClassDateFormatter.dayLabel(classDate, today);

    final dateLabel = classDate == null
        ? ''
        : ClassDateFormatter.dateLabel(classDate, today);

    final color = countdown.isOngoing ? const Color(0xFF306646) : Colors.black;

    const secondary = Color(0xFF737373);

    final columns = [
      (seconds ~/ 86400, 'Days'),
      (seconds ~/ 3600 % 24, 'Hours'),
      (seconds ~/ 60 % 60, 'Min'),
      (seconds % 60, 'Sec'),
    ];

    final shape = RoundedRectangleBorder(
      borderRadius: const BorderRadius.all(Radius.circular(14)),
      side: BorderSide(
        color: countdown.isOngoing
            ? const Color(0xFF306646)
            : const Color(0xFFDADADA),
        width: countdown.isOngoing ? 2 : 1,
      ),
    );

    return Material(
      color: countdown.isOngoing ? const Color(0xFFF0F8F2) : Colors.white,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        splashFactory: NoSplash.splashFactory,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Module heading
              Row(
                children: [
                  Expanded(
                    child: Text(
                      moduleName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (countdown.isOngoing) ...[
                    const Icon(Icons.circle, size: 8, color: Color(0xFF306646)),
                    const SizedBox(width: 5),
                    const Text(
                      'ONGOING',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF306646),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  if (onTap != null) const Icon(Icons.chevron_right, size: 18),
                ],
              ),

              const SizedBox(height: 3),

              // Countdown
              Row(
                children: [
                  for (final (value, label) in columns)
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            value.toString().padLeft(2, '0'),
                            style: TextStyle(
                              color: color,
                              fontSize: 26,
                              fontWeight: FontWeight.w600,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          Text(label, style: const TextStyle(fontSize: 11)),
                        ],
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 8),
              const Divider(color: Color(0xFFE5E5E5)),
              const SizedBox(height: 4),

              // Day, date and class time
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 18,
                    color: secondary,
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dayLabel,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        if (dateLabel.isNotEmpty)
                          Text(
                            dateLabel,
                            style: const TextStyle(
                              fontSize: 12,
                              color: secondary,
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 8),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: countdown.isOngoing
                              ? const Color(0xFFDCEEE0)
                              : const Color(0xFFF2F2F2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.access_time,
                              size: 15,
                              color: Color(0xFF525252),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${_time(session.start)} – '
                              '${_time(session.end)}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        durationLabel,
                        style: TextStyle(
                          fontSize: 12,
                          color: countdown.isOngoing
                              ? const Color(0xFF306646)
                              : const Color(0xFF737373),
                          fontWeight: countdown.isOngoing
                              ? FontWeight.w600
                              : FontWeight.normal,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // Session type
              Row(
                children: [
                  const Icon(Icons.school_outlined, size: 16, color: secondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      session.type,
                      style: const TextStyle(fontSize: 13, color: secondary),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // Classroom
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: secondary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      session.room,
                      style: const TextStyle(fontSize: 13, color: secondary),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;

    if (hours == 0) return '${minutes}m';
    if (minutes == 0) return '${hours}h';

    return '${hours}h ${minutes}m';
  }

  String _remainingTime(int seconds) {
    final hours = (seconds ~/ 3600).toString().padLeft(2, '0');

    final minutes = (seconds ~/ 60 % 60).toString().padLeft(2, '0');

    final remainingSeconds = (seconds % 60).toString().padLeft(2, '0');

    return '$hours:$minutes:$remainingSeconds';
  }

  String _time(Duration time) {
    final hour = time.inHours.toString().padLeft(2, '0');

    final minute = (time.inMinutes % 60).toString().padLeft(2, '0');

    return '$hour:$minute';
  }
}
