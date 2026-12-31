import 'package:material_ui/material_ui.dart';

import 'colors.dart';

/// Shared sizes and motion values from the design.
abstract final class TeachHopeDesign {
  static const double headerRadius = 36;
  static const double sheetRadius = 28;
  static const double rowRadius = 20;
  static const double fieldRadius = 16;
  static const double minTouchTarget = 48;
  static const Duration motion = Duration(milliseconds: 350);
  static const Curve motionCurve = Curves.easeOutCubic;

  static const double heroSize = 84;
  static const double screenTitleSize = 44;
  static const double ideaTitleSize = 28;
  static const double sectionTitleSize = 24;
  static const double bodySize = 17;
  static const double smallSize = 14;
}

/// Font families bundled in assets/fonts.
abstract final class TeachHopeFonts {
  static const String heading = 'Gabarito';
  static const String body = 'Figtree';
}

/// Light and dark themes for TeachHope.
abstract final class TeachHopeTheme {
  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    final Color ink = isDark ? TeachHopeColors.white : TeachHopeColors.ink;
    final Color surface = isDark
        ? TeachHopeColors.plumDeep
        : TeachHopeColors.white;

    final ColorScheme scheme = ColorScheme(
      brightness: brightness,
      primary: TeachHopeColors.plum,
      onPrimary: TeachHopeColors.white,
      secondary: TeachHopeColors.sun,
      onSecondary: TeachHopeColors.ink,
      tertiary: TeachHopeColors.sky,
      onTertiary: TeachHopeColors.ink,
      error: TeachHopeColors.danger,
      onError: TeachHopeColors.white,
      outline: TeachHopeColors.ring,
      outlineVariant: TeachHopeColors.line,
      surface: surface,
      onSurface: ink,
    );

    final TextTheme text = TextTheme(
      displayLarge: TextStyle(
        fontFamily: TeachHopeFonts.heading,
        fontWeight: FontWeight.w800,
        fontSize: TeachHopeDesign.heroSize,
        height: 0.9,
        letterSpacing: -2,
        color: ink,
      ),
      displaySmall: TextStyle(
        fontFamily: TeachHopeFonts.heading,
        fontWeight: FontWeight.w800,
        fontSize: TeachHopeDesign.screenTitleSize,
        height: 1,
        color: ink,
      ),
      headlineSmall: TextStyle(
        fontFamily: TeachHopeFonts.heading,
        fontWeight: FontWeight.w700,
        fontSize: TeachHopeDesign.ideaTitleSize,
        height: 1.1,
        color: ink,
      ),
      titleLarge: TextStyle(
        fontFamily: TeachHopeFonts.heading,
        fontWeight: FontWeight.w700,
        fontSize: TeachHopeDesign.sectionTitleSize,
        color: ink,
      ),
      bodyLarge: TextStyle(
        fontFamily: TeachHopeFonts.body,
        fontWeight: FontWeight.w400,
        fontSize: TeachHopeDesign.bodySize,
        height: 1.45,
        color: ink,
      ),
      labelLarge: TextStyle(
        fontFamily: TeachHopeFonts.body,
        fontWeight: FontWeight.w600,
        fontSize: 16,
        color: ink,
      ),
      bodySmall: TextStyle(
        fontFamily: TeachHopeFonts.body,
        fontWeight: FontWeight.w400,
        fontSize: TeachHopeDesign.smallSize,
        color: ink,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: TeachHopeFonts.body,
      textTheme: text,
      scaffoldBackgroundColor: surface,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      splashFactory: InkSparkle.splashFactory,
    );
  }
}
