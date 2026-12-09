import 'package:flutter_test/flutter_test.dart';
import 'package:personal_timer/data/college_modules.dart';
import 'package:personal_timer/models/assessment_countdown.dart';

void main() {
  final exam = collegeModules.first.assessments.first;
  final coursework = collegeModules.first.assessments[1];

  test('Nepal calendar date flips at 18:15 UTC across the year boundary', () {
    final before = DateTime.utc(2026, 12, 31, 18, 14, 59);
    final midnight = DateTime.utc(2026, 12, 31, 18, 15);
    expect(nepalDate(before), DateTime.utc(2026, 12, 31));
    expect(nepalDate(midnight), DateTime.utc(2027, 1, 1));
    expect(untilNextNepalDate(before), const Duration(seconds: 1));
    expect(untilNextNepalDate(midnight), const Duration(days: 1));
  });

  test(
    'Exam counts down to opening and stays active through the final day',
    () {
      final before = AssessmentCountdown(exam, DateTime.utc(2026, 12, 20));
      expect(before.daysRemaining, 1);
      expect(before.status, AssessmentStatus.upcoming);
      for (final day in [21, 25, 28]) {
        expect(
          AssessmentCountdown(exam, DateTime.utc(2026, 12, day)).status,
          AssessmentStatus.examWindowActive,
        );
      }
      expect(
        AssessmentCountdown(exam, DateTime.utc(2026, 12, 29)).status,
        AssessmentStatus.passed,
      );
    },
  );

  test(
    'Coursework counts calendar days across months and expires after due day',
    () {
      final before = AssessmentCountdown(
        coursework,
        DateTime.utc(2026, 12, 31),
      );
      expect(before.daysRemaining, 11);
      expect(before.status, AssessmentStatus.upcoming);
      expect(
        AssessmentCountdown(coursework, DateTime.utc(2027, 1, 11)).status,
        AssessmentStatus.dueToday,
      );
      expect(
        AssessmentCountdown(coursework, DateTime.utc(2027, 1, 12)).status,
        AssessmentStatus.passed,
      );
    },
  );
}
