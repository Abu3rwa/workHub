import 'package:material_ui/material_ui.dart';

import 'colors.dart';

/// Shared sizes and motion values from the design.
abstract final class TeachHopeDesign {
  static const double sheetRadius = 28;
  static const double rowRadius = 20;
  static const double minTouchTarget = 48;
  static const Duration motion = Duration(milliseconds: 350);
  static const Curve motionCurve = Curves.easeOutCubic;

  static const double ideaTitleSize = 40;
  static const double bodySize = 19;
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
    final Color ink = isDark
        ? TeachHopeColors.nightText
        : TeachHopeColors.deepInk;
    final Color surface = isDark
        ? TeachHopeColors.night
        : TeachHopeColors.white;

    final ColorScheme scheme = ColorScheme(
      brightness: brightness,
      primary: TeachHopeColors.lagoon,
      onPrimary: TeachHopeColors.white,
      secondary: TeachHopeColors.pomelo,
      onSecondary: TeachHopeColors.deepInk,
      tertiary: TeachHopeColors.pistachio,
      onTertiary: TeachHopeColors.deepInk,
      error: TeachHopeColors.pomelo,
      onError: TeachHopeColors.deepInk,
      surface: surface,
      onSurface: ink,
    );

    final TextTheme text = TextTheme(
      displaySmall: TextStyle(
        fontFamily: TeachHopeFonts.heading,
        fontWeight: FontWeight.w800,
        fontSize: TeachHopeDesign.ideaTitleSize,
        height: 1.1,
        color: ink,
      ),
      headlineSmall: TextStyle(
        fontFamily: TeachHopeFonts.heading,
        fontWeight: FontWeight.w700,
        fontSize: 26,
        height: 1.2,
        color: ink,
      ),
      bodyLarge: TextStyle(
        fontFamily: TeachHopeFonts.body,
        fontWeight: FontWeight.w400,
        fontSize: TeachHopeDesign.bodySize,
        height: 1.4,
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
