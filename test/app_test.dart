import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teachhope/app.dart';
import 'package:teachhope/models/idea_category.dart';
import 'package:teachhope/theme/colors.dart';

void main() {
  testWidgets('shows the TeachHope name', (tester) async {
    await tester.pumpWidget(const TeachHopeApp());
    expect(find.text('TeachHope'), findsOneWidget);
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.title, 'TeachHope');
  });

  test('every category has a gradient in both themes', () {
    for (final category in IdeaCategory.values) {
      final light = TeachHopeColors.gradientFor(category, dark: false);
      final dark = TeachHopeColors.gradientFor(category, dark: true);
      expect(light.$1, isNot(dark.$1));
      expect(dark.$1, TeachHopeColors.toDark(light.$1));
    }
  });

  test('dark colors are mixed 70% toward Night', () {
    final mixed = TeachHopeColors.toDark(TeachHopeColors.white);
    // 0.3 * 255 + 0.7 * 0x0B = 84.2 -> 84
    expect((mixed.r * 255).round(), 84);
  });
}
