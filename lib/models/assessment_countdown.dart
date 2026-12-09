import 'assessment.dart';

export 'nepal_time.dart';

enum AssessmentStatus { upcoming, dueToday, examWindowActive, passed }

class AssessmentCountdown {
  AssessmentCountdown(Assessment assessment, DateTime today)
    : daysRemaining = assessment.startDate.difference(today).inDays,
      status = _status(assessment, today);

  final int daysRemaining;
  final AssessmentStatus status;

  static AssessmentStatus _status(Assessment assessment, DateTime today) {
    if (today.isBefore(assessment.startDate)) return AssessmentStatus.upcoming;

    final endDate = assessment.endDate;
    if (endDate != null && !today.isAfter(endDate)) {
      return AssessmentStatus.examWindowActive;
    }
    if (today == assessment.startDate) return AssessmentStatus.dueToday;

    return AssessmentStatus.passed;
  }
}
