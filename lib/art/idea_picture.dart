import 'package:flutter/widgets.dart';

import '../models/idea.dart';
import '../theme/colors.dart';
import 'kit.dart';
import 'scenes.dart';

/// Paints an idea's picture: its category color, then its scene, scaled to
/// fit while keeping the 360 x 260 shape.
class IdeaPicturePainter extends CustomPainter {
  const IdeaPicturePainter(this.idea);

  final Idea idea;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Kit.fill(TeachHopeColors.pictureBackground(idea.category)),
    );
    final scale = size.width / Kit.width;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(0, (size.height - Kit.height * scale) / 2);
    canvas.scale(scale);
    scenes[idea.number]?.call(canvas);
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
