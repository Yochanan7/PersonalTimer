class Assessment {
  const Assessment({
    required this.title,
    required this.startDate,
    required this.week,
    required this.description,
    this.endDate,
    this.weight,
    this.weightIsOverall = false,
  });

  final String title;
  // UTC midnight represents a Nepal calendar date, without a time of day.
  final DateTime startDate;
  final DateTime? endDate;
  final int week;
  final int? weight;
  final bool weightIsOverall;
  final String description;
}

class CollegeModule {
  const CollegeModule({
    required this.label,
    required this.name,
    required this.code,
    required this.credits,
    required this.term,
    required this.assessments,
  });

  final String label;
  final String name;
  final String code;
  final int credits;
  final String term;
  final List<Assessment> assessments;
}
