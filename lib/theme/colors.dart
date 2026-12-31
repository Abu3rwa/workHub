import 'package:flutter/widgets.dart';

import '../models/idea_category.dart';

/// The Class Day palette (docs/DESIGN.md). Ink text sits on the light colors;
/// white text is only used on [plum] or [plumDeep].
abstract final class TeachHopeColors {
  static const Color sun = Color(0xFFFFC22E);
  static const Color sunShade = Color(0xFFEBA50F);
  static const Color plum = Color(0xFF2B1A66);
  static const Color plumDeep = Color(0xFF1C0F49);
  static const Color ink = Color(0xFF21143F);
  static const Color mutedInk = Color(0xFF5B5074);
  static const Color ring = Color(0xFF8A7FA6);
  static const Color line = Color(0xFFE9E5F2);
  static const Color lavender = Color(0xFFD9CFFF);
  static const Color mist = Color(0xFFE3DEEE);
  static const Color coral = Color(0xFFFF6B4A);
  static const Color coralShade = Color(0xFFD94A2C);
  static const Color salmon = Color(0xFFFF8E70);
  static const Color peach = Color(0xFFFFA48C);
  static const Color sky = Color(0xFFA9DBFA);
  static const Color paleSky = Color(0xFFD3EEFF);
  static const Color blue = Color(0xFF3FA7E8);
  static const Color leaf = Color(0xFF8BCB6B);
  static const Color danger = Color(0xFFB3301A);
  static const Color white = Color(0xFFFFFFFF);

  static const Map<IdeaCategory, Color> _pictureBackgrounds = {
    IdeaCategory.calmClassroom: sky,
    IdeaCategory.relationships: salmon,
    IdeaCategory.memory: Color(0xFFFFE08A),
    IdeaCategory.checkingAndFeedback: peach,
    IdeaCategory.englishLearners: paleSky,
    IdeaCategory.readingAndWriting: lavender,
    IdeaCategory.historyAndThinking: Color(0xFFFFD25C),
    IdeaCategory.motivationAndGrowth: sun,
  };

  /// The flat background behind an idea's picture.
  static Color pictureBackground(IdeaCategory category) =>
      _pictureBackgrounds[category]!;

  static const Map<String, Color> _subjectColors = {
    'ela': sun,
    'literacy': peach,
    'social studies': sky,
    'homeroom': lavender,
  };

  /// The row color for a class in the timetable. Meetings and any other
  /// name use [mist].
  static Color forSubject(String name) =>
      _subjectColors[name.trim().toLowerCase()] ?? mist;
}
