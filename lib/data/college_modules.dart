import '../models/assessment.dart';

const _databaseCoursework =
    'Case study design and implementation. 2,000 words plus a combination '
    'of 20 entities, relationships and queries.';
const _coursework1 =
    'Group coursework. 1,000 words plus diagrams or equivalent per student.';
const _coursework2 =
    'Individual coursework. 1,200 words plus diagrams or equivalent per student.';

final collegeModules = List<CollegeModule>.unmodifiable([
  CollegeModule(
    label: 'Database',
    name: 'Database',
    code: 'CC5051NT',
    credits: 15,
    term: 'Semester 1',
    assessments: [
      Assessment(
        title: 'Exam',
        startDate: DateTime.utc(2026, 12, 21),
        endDate: DateTime.utc(2026, 12, 28),
        week: 7,
        weight: 40,
        description:
            'MCQ covering the first six weeks, plus a written section '
            'on the relative merits of the relational environment '
            '(300 words minimum).',
      ),
      Assessment(
        title: 'Coursework milestone',
        startDate: DateTime.utc(2027, 1, 11),
        week: 10,
        description: _databaseCoursework,
      ),
      Assessment(
        title: 'Final coursework',
        startDate: DateTime.utc(2027, 1, 26),
        week: 13,
        weight: 60,
        weightIsOverall: true,
        description: _databaseCoursework,
      ),
    ],
  ),
  CollegeModule(
    label: 'Software Engineering',
    name: 'Software Engineering',
    code: 'CS5002NT',
    credits: 30,
    term: 'Full year',
    assessments: [
      Assessment(
        title: 'Coursework 1 first milestone',
        startDate: DateTime.utc(2026, 12, 30),
        week: 9,
        description: _coursework1,
      ),
      Assessment(
        title: 'Coursework 1 second milestone',
        startDate: DateTime.utc(2027, 1, 20),
        week: 12,
        description: _coursework1,
      ),
      Assessment(
        title: 'Coursework 1 final submission',
        startDate: DateTime.utc(2027, 2, 5),
        week: 14,
        weight: 20,
        weightIsOverall: true,
        description: _coursework1,
      ),
      Assessment(
        title: 'Coursework 2 milestone',
        startDate: DateTime.utc(2027, 4, 19),
        week: 23,
        description: _coursework2,
      ),
      Assessment(
        title: 'Coursework 2 final submission',
        startDate: DateTime.utc(2027, 5, 9),
        week: 26,
        weight: 35,
        weightIsOverall: true,
        description: _coursework2,
      ),
      Assessment(
        title: 'Unseen examination',
        startDate: DateTime.utc(2027, 5, 31),
        endDate: DateTime.utc(2027, 6, 7),
        week: 29,
        weight: 45,
        description: 'Seen case study. Duration: two hours.',
      ),
    ],
  ),
  CollegeModule(
    label: 'NOS',
    name: 'Network Operating Systems',
    code: 'CT5052NT',
    credits: 15,
    term: 'Semester 1',
    assessments: [
      Assessment(
        title: 'Practical test',
        startDate: DateTime.utc(2027, 1, 28),
        endDate: DateTime.utc(2027, 2, 4),
        week: 13,
        weight: 50,
        description: 'Duration: 1.5 hours.',
      ),
      Assessment(
        title: 'Unseen theory exam',
        startDate: DateTime.utc(2027, 2, 2),
        endDate: DateTime.utc(2027, 2, 9),
        week: 14,
        weight: 50,
        description: 'Duration: two hours.',
      ),
    ],
  ),
  CollegeModule(
    label: 'IoT',
    name: 'Cloud Computing and the Internet of Things',
    code: 'CS5053NT',
    credits: 15,
    term: 'Semester 1',
    assessments: [
      Assessment(
        title: 'Group coursework milestone',
        startDate: DateTime.utc(2027, 1, 18),
        week: 11,
        description: 'Milestone for the group coursework.',
      ),
      Assessment(
        title: 'Group coursework final submission',
        startDate: DateTime.utc(2027, 1, 31),
        week: 13,
        weight: 50,
        weightIsOverall: true,
        description: 'Final submission for the group coursework.',
      ),
      Assessment(
        title: 'Written exam',
        startDate: DateTime.utc(2027, 2, 4),
        endDate: DateTime.utc(2027, 2, 11),
        week: 14,
        weight: 50,
        description: '60% subjective and 40% objective.',
      ),
    ],
  ),
]);
