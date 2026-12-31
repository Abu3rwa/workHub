import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teachhope/app.dart';
import 'package:teachhope/models/idea_category.dart';
import 'package:teachhope/theme/app_theme.dart';
import 'package:teachhope/theme/colors.dart';

void main() {
  testWidgets('shows the TeachHope name', (tester) async {
    await tester.pumpWidget(const TeachHopeApp());
    expect(find.text('TeachHope'), findsOneWidget);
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
