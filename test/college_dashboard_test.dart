// Use the SDK Material widgets to keep runtime dependencies SDK-only.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_timer/models/nepal_time.dart';
import 'package:personal_timer/screens/college_screen.dart';
import 'package:personal_timer/widgets/class_countdown_card.dart';

void main() {
  testWidgets(
    'Digits tick, change colour, and reorder at class boundaries and resume',
    (tester) async {
      var now = DateTime.utc(2026, 12, 10, 7, 59, 59).subtract(nepalOffset);
      await tester.pumpWidget(MaterialApp(home: CollegeScreen(now: () => now)));
      final database = find.widgetWithText(ClassCountdownCard, 'Database');

      Iterable<String> cardOrder() => tester
          .widgetList<ClassCountdownCard>(find.byType(ClassCountdownCard))
          .map((card) => card.moduleName);

      List<Text> databaseDigits() => tester
          .widgetList<Text>(
            find.descendant(of: database, matching: find.byType(Text)),
          )
          .where((text) => RegExp(r'^\d{2}$').hasMatch(text.data ?? ''))
          .toList();

      expect(cardOrder(), ['Database', 'NOS', 'Software Engineering', 'IoT']);
      expect(databaseDigits().map((text) => text.data), [
        '00',
        '00',
        '00',
        '01',
      ]);
      expect(
        databaseDigits().map((text) => text.style!.color),
        everyElement(Colors.black),
      );
      expect(
        find.descendant(
          of: find.widgetWithText(ClassCountdownCard, 'Database'),
          matching: find.text('1h 30m duration'),
        ),
        findsOneWidget,
      );
      now = now.add(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(databaseDigits().map((text) => text.data), [
        '00',
        '01',
        '30',
        '00',
      ]);
      expect(
        databaseDigits().map((text) => text.style!.color),
        everyElement(const Color(0xFF306646)),
      );
      expect(
        find.descendant(
          of: find.widgetWithText(ClassCountdownCard, 'Database'),
          matching: find.text('01:30:00 remaining'),
        ),
        findsOneWidget,
      );

      now = now.add(const Duration(hours: 1, minutes: 30));
      await tester.pump(const Duration(seconds: 1));
      expect(databaseDigits().map((text) => text.data), [
        '00',
        '22',
        '30',
        '00',
      ]);
      expect(
        databaseDigits().map((text) => text.style!.color),
        everyElement(Colors.black),
      );
      final databaseCard = find.widgetWithText(ClassCountdownCard, 'Database');

      expect(
        find.descendant(of: databaseCard, matching: find.text('Tomorrow')),
        findsOneWidget,
      );

      expect(
        find.descendant(
          of: databaseCard,
          matching: find.text('Friday, 11 Dec'),
        ),
        findsOneWidget,
      );

      expect(
        find.descendant(of: databaseCard, matching: find.text('08:00 – 09:30')),
        findsOneWidget,
      );
      expect(cardOrder(), ['NOS', 'Database', 'Software Engineering', 'IoT']);

      final changeState = tester.binding.handleAppLifecycleStateChanged;
      changeState(AppLifecycleState.inactive);
      changeState(AppLifecycleState.hidden);
      changeState(AppLifecycleState.paused);
      now = DateTime.utc(2026, 12, 14, 14, 40).subtract(nepalOffset);
      await tester.pump(const Duration(seconds: 2));
      expect(cardOrder().first, 'NOS');

      changeState(AppLifecycleState.hidden);
      changeState(AppLifecycleState.inactive);
      changeState(AppLifecycleState.resumed);
      await tester.pump();
      expect(cardOrder(), ['IoT', 'Software Engineering', 'Database', 'NOS']);

      final iotCard = find.widgetWithText(ClassCountdownCard, 'IoT');

      for (final label in [
        'Today',
        'Monday, 14 Dec',
        'Workshop',
        'Lab-04 Dhaulagiri',
        '01:20:00 remaining',
      ]) {
        expect(
          find.descendant(of: iotCard, matching: find.text(label)),
          findsOneWidget,
        );
      }

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
