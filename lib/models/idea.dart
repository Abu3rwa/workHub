import 'idea_category.dart';

/// One teaching idea in the feed.
class Idea {
  const Idea({
    required this.number,
    required this.category,
    required this.title,
    required this.tryLine,
    required this.why,
    required this.source,
    required this.picture,
  });

  /// 1 to 100, as numbered in the brief.
  final int number;
  final IdeaCategory category;
  final String title;

  /// The "Try" line on the feed page.
  final String tryLine;

  /// The finding shown in the "Why it works" sheet.
  final String why;

  /// Short source, such as "Cook et al., 2018".
  final String source;

  /// What the picture shows. Also its spoken description for screen readers.
  final String picture;
}
