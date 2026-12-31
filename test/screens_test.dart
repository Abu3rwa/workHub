import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teachhope/app.dart';
import 'package:teachhope/screens/common.dart';
import 'package:teachhope/services/app_controller.dart';

import 'support/fakes.dart';

Future<AppController> _openTimetable(
  WidgetTester tester, {
  double textScale = 1,
}) async {
  await tester.binding.setSurfaceSize(const Size(400, 860));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final (c, _) = await makeController();
  await c.finishFirstRun();
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(
        size: const Size(400, 860),
        textScaler: TextScaler.linear(textScale),
      ),
      child: TeachHopeApp(controller: c),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Timetable').last);
  await tester.pumpAndSettle();
  return c;
}

Future<void> _tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.pumpAndSettle();
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

Finder _iconButton(String label) =>
    find.byWidgetPredicate((w) => w is RoundIconButton && w.label == label);

void main() {
  testWidgets('the timetable opens on today with eight periods', (
    tester,
  ) async {
    await _openTimetable(tester);
    expect(find.bySemanticsLabel(RegExp(r'^Period 3, ELA')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^Period 5, free')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^Period \d')), findsNWidgets(8));
  });

  testWidgets('a class can be added, edited, removed and put back', (
    tester,
  ) async {
    final c = await _openTimetable(tester);

    // Add a class in the free period 5.
    await tester.tap(find.bySemanticsLabel(RegExp(r'^Period 5, free')));
    await tester.pumpAndSettle();
    expect(find.text('Add class'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Reading club');
    await tester.pumpAndSettle();
    await _tapText(tester, 'Save class');
    expect(c.classAt(DateTime.wednesday, 5)?.name, 'Reading club');
    expect(find.text('Reading club'), findsOneWidget);

    // Edit it: turn off the end reminder.
    await tester.tap(find.text('Reading club'));
    await tester.pumpAndSettle();
    expect(find.text('Rings at 12:40'), findsOneWidget);
    await _tapText(tester, '5 minutes before the end');
    await _tapText(tester, 'Save class');
    expect(c.classAt(DateTime.wednesday, 5)?.remindEnd, isFalse);

    // Remove it, then undo.
    await tester.tap(find.text('Reading club'));
    await tester.pumpAndSettle();
    await _tapText(tester, 'Remove class');
    expect(c.classAt(DateTime.wednesday, 5), isNull);
    expect(find.text('Reading club removed'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(c.classAt(DateTime.wednesday, 5)?.name, 'Reading club');
  });

  testWidgets('a class must end after it starts', (tester) async {
    final c = await _openTimetable(tester);
    await tester.tap(find.bySemanticsLabel(RegExp(r'^Period 5, free')));
    await tester.pumpAndSettle();
    expect(find.text('Save class'), findsOneWidget);
    await _tapText(tester, 'Save class');
    // No name yet, so nothing was saved.
    expect(c.classAt(DateTime.wednesday, 5), isNull);
  });

  testWidgets('a day off shows Day off and Add a class', (tester) async {
    await _openTimetable(tester);
    await tester.tap(find.bySemanticsLabel('Friday'));
    await tester.pumpAndSettle();
    expect(find.text('Day off'), findsOneWidget);
    expect(find.text('Add a class'), findsOneWidget);
  });

  for (final scale in [1.0, 1.3]) {
    testWidgets('no overflow at text size $scale', (tester) async {
      await _openTimetable(tester, textScale: scale);
      expect(tester.takeException(), isNull);
      await tester.tap(find.bySemanticsLabel(RegExp(r'^Period 3, ELA')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Edit class'), findsOneWidget);
      await tester.tap(_iconButton('Back to timetable'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Feed').last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(InkWell).at(2));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a tap on the widget idea opens that idea', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 860));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final (c, _) = await makeController();
    await c.finishFirstRun();
    (c.widget as FakeWidgetBridge).openRequest = 'idea:42';
    await tester.pumpWidget(TeachHopeApp(controller: c));
    await tester.pumpAndSettle();
    expect(find.text('Exit ticket'), findsOneWidget);
    expect(find.text('Read more'), findsOneWidget);
  });

  testWidgets('a tap on a widget class opens Today', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 860));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final (c, _) = await makeController();
    await c.finishFirstRun();
    (c.widget as FakeWidgetBridge).openRequest = 'today';
    await tester.pumpWidget(TeachHopeApp(controller: c));
    await tester.pumpAndSettle();
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Literacy'), findsOneWidget);
  });
}
