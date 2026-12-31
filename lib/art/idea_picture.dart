import 'package:flutter/widgets.dart';

import '../models/idea.dart';
import '../models/idea_category.dart';
import '../theme/colors.dart';
import 'kit.dart';
import 'scenes.dart';

/// Paints an idea's picture: its category color, then its scene, scaled to
/// fit while keeping the 360 x 260 shape.
/// Pictures 26 to 100 are drawn in calm night colors (Abdu, Dec 31).
bool usesNightColors(int ideaNumber) => ideaNumber > 25;

const Map<IdeaCategory, Color> _nightBackgrounds = {
  IdeaCategory.calmClassroom: Color(0xFF263A63),
  IdeaCategory.relationships: Color(0xFF3A3463),
  IdeaCategory.memory: Color(0xFF24485A),
  IdeaCategory.checkingAndFeedback: Color(0xFF433A5E),
  IdeaCategory.englishLearners: Color(0xFF2B4466),
  IdeaCategory.readingAndWriting: Color(0xFF36375F),
  IdeaCategory.historyAndThinking: Color(0xFF2F4A58),
  IdeaCategory.motivationAndGrowth: Color(0xFF2E3F6A),
};

/// The night sky behind a picture from 26 to 100.
Color nightBackground(IdeaCategory category) => _nightBackgrounds[category]!;

class IdeaPicturePainter extends CustomPainter {
  const IdeaPicturePainter(this.idea);

  final Idea idea;

  @override
  void paint(Canvas canvas, Size size) {
    final night = usesNightColors(idea.number);
    canvas.drawRect(
      Offset.zero & size,
      Kit.fill(
        night
            ? nightBackground(idea.category)
            : TeachHopeColors.pictureBackground(idea.category),
      ),
    );
    final scale = size.width / Kit.width;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(0, (size.height - Kit.height * scale) / 2);
    canvas.scale(scale);
    final before = Kit.p;
    Kit.p = night ? ArtPalette.night : ArtPalette.day;
    try {
      scenes[idea.number]?.call(canvas);
    } finally {
      Kit.p = before;
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(IdeaPicturePainter oldDelegate) =>
      oldDelegate.idea.number != idea.number;
}

/// An idea's picture with rounded corners and its spoken description.
class IdeaPicture extends StatelessWidget {
  const IdeaPicture({super.key, required this.idea, this.radius = 28});

  final Idea idea;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: idea.picture,
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: Kit.width / Kit.height,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: RepaintBoundary(
            child: CustomPaint(painter: IdeaPicturePainter(idea)),
          ),
        ),
      ),
    );
  }
}
