// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/nepal_time.dart';
import '../utils/class_date_formatter.dart';

class ChurchCountdownCard extends StatelessWidget {
  const ChurchCountdownCard({
    required this.name,
    required this.date,
    required this.now,
    required this.seconds,
    required this.isOngoing,
    required this.timeLabel,
    required this.durationLabel,
    this.isSpecial = false,
    this.isCompleted = false,
    super.key,
  });

  final String name;
  final DateTime date;
  final DateTime now;
  final int seconds;
  final bool isOngoing;
  final String timeLabel;
  final String durationLabel;
  final bool isSpecial;
  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    const secondary = Color(0xFF737373);

    final color = isOngoing ? const Color(0xFF306646) : Colors.black;

    final today = nepalDate(now);

    final columns = [
      (seconds ~/ 86400, 'Days'),
      (seconds ~/ 3600 % 24, 'Hours'),
      (seconds ~/ 60 % 60, 'Min'),
      (seconds % 60, 'Sec'),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFDADADA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(
                isCompleted
                    ? Icons.check_circle_outline
                    : isSpecial
                    ? Icons.event_outlined
                    : Icons.repeat,
                size: 18,
                color: secondary,
              ),
            ],
          ),

          const SizedBox(height: 8),

          if (isCompleted)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'Completed',
                  style: TextStyle(
                    fontSize: 20,
                    color: secondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            )
          else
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
                            fontFeatures: const [FontFeature.tabularFigures()],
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
                      isCompleted
                          ? ClassDateFormatter.weekdays[date.weekday - 1]
                          : ClassDateFormatter.dayLabel(date, today),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      isSpecial
                          ? ClassDateFormatter.fullDate(date)
                          : ClassDateFormatter.dateLabel(date, today),
                      style: const TextStyle(fontSize: 12, color: secondary),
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
                      color: const Color(0xFFF2F2F2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.access_time,
                          size: 15,
                          color: secondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          timeLabel,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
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
                      color: isOngoing ? color : secondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
