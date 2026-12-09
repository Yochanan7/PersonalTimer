// Use the SDK Material widgets to keep runtime dependencies SDK-only.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/assessment.dart';
import '../models/assessment_countdown.dart';

class AssessmentCard extends StatelessWidget {
  const AssessmentCard({
    required this.assessment,
    required this.countdown,
    super.key,
  });

  final Assessment assessment;
  final AssessmentCountdown countdown;

  @override
  Widget build(BuildContext context) {
    final formatDate = MaterialLocalizations.of(context).formatShortDate;
    final start = formatDate(assessment.startDate);
    final end = assessment.endDate;
    final weight = assessment.weight;
    final (label, color) = _countdownDisplay();
    const border = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
      side: BorderSide(color: Color(0xFFDADADA)),
    );

    return ExpansionTile(
      shape: border,
      collapsedShape: border,
      tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      expandedAlignment: Alignment.centerLeft,
      title: Text(
        assessment.title,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 24,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(end == null ? start : '$start – ${formatDate(end)}'),
            Text('Week ${assessment.week}'),
            if (weight != null)
              Text(
                assessment.weightIsOverall
                    ? '$weight% overall coursework weighting'
                    : '$weight% weighting',
              ),
          ],
        ),
      ),
      children: [Text(assessment.description)],
    );
  }

  (String, Color) _countdownDisplay() {
    const red = Color(0xFFA52B2B);
    const amber = Color(0xFF865800);
    const green = Color(0xFF306646);
    const grey = Color(0xFF666666);
    final days = countdown.daysRemaining;

    return switch (countdown.status) {
      AssessmentStatus.upcoming => (
        days == 1 ? '1 day remaining' : '$days days remaining',
        days > 30 ? green : (days >= 15 ? amber : red),
      ),
      AssessmentStatus.dueToday => ('Due today', red),
      AssessmentStatus.examWindowActive => ('Exam window active', amber),
      AssessmentStatus.passed => ('Deadline passed', grey),
    };
  }
}
