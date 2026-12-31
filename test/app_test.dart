import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teachhope/app.dart';
import 'package:teachhope/models/idea_category.dart';
import 'package:teachhope/theme/app_theme.dart';
import 'package:teachhope/theme/colors.dart';

import 'support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('first run asks about notifications, then shows the feed', (
    tester,
  ) async {
    final (controller, reminders) = await makeController();
    await tester.pumpWidget(TeachHopeApp(controller: controller));
    await tester.pumpAndSettle();
    expect(find.text('Class reminders'), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(reminders.permissionAsked, isFalse);
    expect(find.text('Today 0/4'), findsOneWidget);
    expect(find.text('Feed'), findsOneWidget);
    expect(find.text('Timetable'), findsOneWidget);
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.title, 'TeachHope');
  });

  test('the theme uses the Class Day colors', () {
    final light = TeachHopeTheme.light().colorScheme;
    expect(light.primary, TeachHopeColors.plum);
    expect(light.secondary, TeachHopeColors.sun);
    expect(light.onSurface, TeachHopeColors.ink);
    expect(TeachHopeTheme.dark().colorScheme.surface, TeachHopeColors.plumDeep);
  });

  test('every category has its own picture background', () {
    final colors = IdeaCategory.values
        .map(TeachHopeColors.pictureBackground)
        .toSet();
    expect(colors, hasLength(IdeaCategory.values.length));
  });

  test('timetable rows are colored by subject', () {
    expect(TeachHopeColors.forSubject('ELA'), TeachHopeColors.sun);
    expect(TeachHopeColors.forSubject('Literacy'), TeachHopeColors.peach);
    expect(TeachHopeColors.forSubject('Social Studies'), TeachHopeColors.sky);
    expect(TeachHopeColors.forSubject('Homeroom'), TeachHopeColors.lavender);
    expect(TeachHopeColors.forSubject('CT Meeting'), TeachHopeColors.mist);
  });
}
