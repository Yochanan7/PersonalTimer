// Use the SDK Material widgets to keep runtime dependencies SDK-only.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_timer/data/college_modules.dart';
import 'package:personal_timer/screens/module_screen.dart';
import 'package:personal_timer/widgets/assessment_card.dart';

void main() {
  final database = collegeModules.first;

  testWidgets('Exam description expands and collapses', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ModuleScreen(
          module: database,
          now: () => DateTime.utc(2026, 12, 9),
        ),
      ),
    );
    final exam = find.widgetWithText(AssessmentCard, 'Exam');
    final description = find.text(database.assessments.first.description);
    expect(find.text('3 upcoming assessments'), findsOneWidget);
    expect(find.text('12 days remaining'), findsOneWidget);
    expect(find.text('Dec 21, 2026 – Dec 28, 2026'), findsOneWidget);
    expect(find.text('40% weighting'), findsOneWidget);
    expect(description, findsNothing);

    await tester.tap(find.descendant(of: exam, matching: find.text('Exam')));
    await tester.pumpAndSettle();
    expect(description, findsOneWidget);

    await tester.tap(find.descendant(of: exam, matching: find.text('Exam')));
    await tester.pumpAndSettle();
    expect(description, findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Screen refreshes at Nepal midnight and on resume', (
    tester,
  ) async {
    var now = DateTime.utc(2026, 12, 20, 18, 14, 59);
    await tester.pumpWidget(
      MaterialApp(
        home: ModuleScreen(module: database, now: () => now),
      ),
    );
    expect(find.text('1 day remaining'), findsOneWidget);

    now = now.add(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Exam window active'), findsOneWidget);
    expect(find.text('2 upcoming assessments'), findsOneWidget);

    final changeState = tester.binding.handleAppLifecycleStateChanged;
    changeState(AppLifecycleState.inactive);
    changeState(AppLifecycleState.hidden);
    changeState(AppLifecycleState.paused);
    now = DateTime.utc(2027, 1, 11);
    changeState(AppLifecycleState.hidden);
    changeState(AppLifecycleState.inactive);
    changeState(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.text('Deadline passed'), findsOneWidget);
    expect(find.text('Due today'), findsOneWidget);
    expect(find.text('1 upcoming assessment'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
