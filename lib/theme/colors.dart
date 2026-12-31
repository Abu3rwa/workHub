import 'package:flutter/widgets.dart';

import '../models/idea_category.dart';

/// The TeachHope palette. Dark ink always sits on the light colors; white
/// text is only used on [lagoon] or [night].
abstract final class TeachHopeColors {
  static const Color lagoon = Color(0xFF0E5E6F);
  static const Color deepInk = Color(0xFF12313A);
  static const Color pomelo = Color(0xFFFF7F7A);
  static const Color apricot = Color(0xFFFFB38A);
  static const Color pistachio = Color(0xFFC9E7A3);
  static const Color milkSky = Color(0xFFBFE6F2);
  static const Color white = Color(0xFFFFFFFF);
  static const Color night = Color(0xFF0B2730);

  /// Text color on the dark theme's gradients.
  static const Color nightText = Color(0xFFEAF6F5);

  /// How far each gradient color moves toward [night] in the dark theme.
  static const double darkMix = 0.7;

  static const Map<IdeaCategory, (Color, Color)> _gradients = {
    IdeaCategory.calmClassroom: (Color(0xFFBFE6F2), Color(0xFFA8E0D1)),
    IdeaCategory.relationships: (Color(0xFFFFD0B5), Color(0xFFFFB0A8)),
    IdeaCategory.memory: (Color(0xFFDDEFB8), Color(0xFFA9DFC3)),
    IdeaCategory.checkingAndFeedback: (Color(0xFFFFE3A6), Color(0xFFFFC49A)),
    IdeaCategory.englishLearners: (Color(0xFFB9E8E0), Color(0xFFB5D5F5)),
    IdeaCategory.readingAndWriting: (Color(0xFFFFD6D0), Color(0xFFF6C6E0)),
    IdeaCategory.historyAndThinking: (Color(0xFFF3E2B3), Color(0xFFC9E0B0)),
    IdeaCategory.motivationAndGrowth: (Color(0xFFFFDDA1), Color(0xFFFFABA0)),
  };

  /// The two gradient colors for [category], from top left to bottom right.
  /// In the dark theme each color is mixed 70% toward [night].
  static (Color, Color) gradientFor(
    IdeaCategory category, {
    required bool dark,
  }) {
    final (from, to) = _gradients[category]!;
    if (!dark) return (from, to);
    return (toDark(from), toDark(to));
  }

  /// Mixes [color] 70% toward [night], keeping its hue.
  static Color toDark(Color color) => Color.lerp(color, night, darkMix)!;
}
