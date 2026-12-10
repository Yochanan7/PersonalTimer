class CollegeClass {
  const CollegeClass(this.name, this.start, this.end, this.type, this.location);

  final String name;
  final int start;
  final int end;
  final String type;
  final String location;
}

class CollegeTimetable {
  // Times are minutes after midnight.
  static const weekly = <int, List<CollegeClass>>{
    DateTime.sunday: [
      CollegeClass(
        'Databases',
        480,
        570,
        'Workshop',
        'Tower 3 · TR-06 Bhojpur',
      ),
      CollegeClass(
        'Network Operating System',
        630,
        720,
        'Workshop',
        'Tower 3 · Lab-02 Dhankuta',
      ),
    ],
    DateTime.monday: [
      CollegeClass(
        'Software Engineering',
        750,
        840,
        'Workshop',
        'Tower 5 · TR-12 Annapurna',
      ),
      CollegeClass('IoT', 870, 960, 'Workshop', 'Tower 5 · Lab-04 Dhaulagiri'),
    ],
    DateTime.tuesday: [
      CollegeClass(
        'Software Engineering',
        750,
        840,
        'Lecture',
        'UK Block 2 · LT-01 Guildhall',
      ),
      CollegeClass('IoT', 870, 960, 'Lecture', 'UK Block 2 · LT-01 Guildhall'),
    ],
    DateTime.wednesday: [
      CollegeClass(
        'Databases',
        480,
        570,
        'Lecture',
        'UK Block 2 · LT-01 Guildhall',
      ),
      CollegeClass(
        'Network Operating System',
        630,
        720,
        'Lecture',
        'UK Block 2 · LT-01 Guildhall',
      ),
    ],
    DateTime.thursday: [
      CollegeClass(
        'Databases',
        480,
        570,
        'Tutorial',
        'Tower 2 · TR-04 Sunkoshi',
      ),
      CollegeClass(
        'Network Operating System',
        630,
        720,
        'Tutorial',
        'Tower 2 · TR-04 Sunkoshi',
      ),
    ],
    DateTime.friday: [
      CollegeClass(
        'Software Engineering',
        750,
        840,
        'Tutorial',
        'Tower 2 · TR-02 Barun',
      ),
      CollegeClass('IoT', 870, 960, 'Tutorial', 'Tower 2 · TR-02 Barun'),
    ],
  };

  // Automatically select today's classes.
  static List<CollegeClass> forDay(DateTime now) {
    return weekly[now.weekday] ?? const [];
  }
}
