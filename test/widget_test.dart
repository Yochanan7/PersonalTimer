// Use the SDK Material widgets to keep runtime dependencies SDK-only.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:personal_timer/data/college_modules.dart';
import 'package:personal_timer/main.dart';
import 'package:personal_timer/screens/church_screen.dart';
import 'package:personal_timer/screens/college_screen.dart';
import 'package:personal_timer/screens/module_screen.dart';
import 'package:personal_timer/screens/gym_screen.dart';
import 'package:personal_timer/widgets/category_card.dart';
import 'package:personal_timer/widgets/class_countdown_card.dart';

void main() {
  const modules = ['Database', 'Software Engineering', 'NOS', 'IoT'];

  for (final width in [390.0, 1200.0]) {
    testWidgets('Home centers four stacked cards at width $width', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(Size(width, 700));

      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const PersonalTimerApp());

      final cards = find.byType(CategoryCard);

      expect(cards, findsNWidgets(3));

      final labels = ['College', 'Gym', 'Church'];
      final first = tester.getRect(cards.first);
      var previousBottom = first.bottom;

      for (var index = 1; index < labels.length; index++) {
        final card = tester.getRect(cards.at(index));

        expect(
          find.descendant(
            of: cards.at(index),
            matching: find.text(labels[index]),
          ),
          findsOneWidget,
        );

        expect(card.center.dx, width / 2);
        expect(card.width, first.width);
        expect(card.top - previousBottom, 12);

        previousBottom = card.bottom;
      }
    });

    testWidgets(
      'College centers five consistently spaced cards at width $width',
      (tester) async {
        await tester.binding.setSurfaceSize(Size(width, 700));

        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(const PersonalTimerApp());

        final collegeButton = find.widgetWithText(OutlinedButton, 'College');

        await tester.ensureVisible(collegeButton);
        await tester.pumpAndSettle();

        expect(collegeButton.hitTestable(), findsOneWidget);

        await tester.tap(collegeButton);

        await tester.pumpAndSettle();

        final cards = find.byType(ClassCountdownCard);

        expect(cards, findsNWidgets(5));

        final first = tester.getRect(cards.first);

        expect(
          tester
              .widgetList<ClassCountdownCard>(cards)
              .map((card) => card.moduleName),
          unorderedEquals([...modules, 'SYP']),
        );

        var previousBottom = first.top - 8;

        for (var index = 0; index < modules.length + 1; index++) {
          final card = tester.getRect(cards.at(index));

          expect(card.width, first.width);
          expect(card.center.dx, width / 2);
          expect(card.top - previousBottom, 8);

          previousBottom = card.bottom;
        }

        await tester.ensureVisible(cards.last);
        await tester.pumpAndSettle();

        expect(cards.last.hitTestable(), findsOneWidget);
      },
    );
  }

  for (final (label, page) in [
    ('College', CollegeScreen),
    ('Gym', GymScreen),
    ('Church', ChurchScreen),
  ]) {
    testWidgets('$label opens and returns to the home screen', (tester) async {
      await tester.pumpWidget(const PersonalTimerApp());

      final button = find.widgetWithText(OutlinedButton, label);

      await tester.ensureVisible(button);
      await tester.pumpAndSettle();

      await tester.tap(button);
      await tester.pumpAndSettle();

      expect(find.byType(page), findsOneWidget);

      expect(find.widgetWithText(AppBar, label), findsOneWidget);

      if (page == GymScreen) {
        expect(find.byType(Scaffold), findsOneWidget);
      }

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.byType(page), findsNothing);
      expect(find.byType(CategoryCard), findsNWidgets(3));
    });
  }

  for (final module in modules) {
    testWidgets('$module opens and returns through College to home', (
      tester,
    ) async {
      await tester.pumpWidget(const PersonalTimerApp());

      final collegeButton = find.widgetWithText(OutlinedButton, 'College');

      await tester.ensureVisible(collegeButton);
      await tester.pumpAndSettle();

      expect(collegeButton.hitTestable(), findsOneWidget);

      await tester.tap(collegeButton);

      await tester.pumpAndSettle();

      final card = find.widgetWithText(ClassCountdownCard, module);

      expect(card, findsOneWidget);

      await tester.ensureVisible(card);
      await tester.pumpAndSettle();

      expect(card.hitTestable(), findsOneWidget);

      await tester.tap(card);
      await tester.pumpAndSettle();

      expect(find.byType(ModuleScreen), findsOneWidget);

      final details = collegeModules.singleWhere(
        (item) => item.label == module,
      );

      expect(find.text(details.name), findsOneWidget);

      expect(
        find.text('${details.code} · ${details.credits} credits'),
        findsOneWidget,
      );

      expect(find.text(details.assessments.first.title), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.byType(CollegeScreen), findsOneWidget);

      expect(card, findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      for (final label in ['College', 'Gym', 'Church']) {
        expect(find.widgetWithText(OutlinedButton, label), findsOneWidget);
      }
    });
  }
}
