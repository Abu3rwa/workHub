import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// TeachHope's own small icons, drawn in code (no icon font or pack).
enum THIcon { back, bookmark, bookmarkFilled, plus, pencil, more, check }

class THIconView extends StatelessWidget {
  const THIconView(this.icon, {super.key, this.size = 22, required this.color});

  final THIcon icon;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _IconPainter(icon, color)),
  );
}

class _IconPainter extends CustomPainter {
  const _IconPainter(this.icon, this.color);

  final THIcon icon;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 22;
    canvas.scale(s);
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = color;
    switch (icon) {
      case THIcon.back:
        canvas.drawPath(
          Path()
            ..moveTo(13.5, 4)
            ..lineTo(6.5, 11)
            ..lineTo(13.5, 18),
          line,
        );
      case THIcon.bookmark:
      case THIcon.bookmarkFilled:
        final mark = Path()
          ..moveTo(5.5, 3)
          ..lineTo(16.5, 3)
          ..lineTo(16.5, 19)
          ..lineTo(11, 15)
          ..lineTo(5.5, 19)
          ..close();
        canvas.drawPath(mark, icon == THIcon.bookmarkFilled ? fill : line);
        if (icon == THIcon.bookmarkFilled) canvas.drawPath(mark, line);
      case THIcon.plus:
        canvas.drawLine(const Offset(11, 4), const Offset(11, 18), line);
        canvas.drawLine(const Offset(4, 11), const Offset(18, 11), line);
      case THIcon.pencil:
        canvas.drawPath(
          Path()
            ..moveTo(4, 18)
            ..lineTo(5, 14.5)
            ..lineTo(14.5, 5)
            ..lineTo(17, 7.5)
            ..lineTo(7.5, 17)
            ..close(),
          line,
        );
      case THIcon.more:
        for (final x in [5.0, 11.0, 17.0]) {
          canvas.drawCircle(Offset(x, 11), 2.1, fill);
        }
      case THIcon.check:
        canvas.drawPath(
          Path()
            ..moveTo(4.5, 11.5)
            ..lineTo(9, 16)
            ..lineTo(17.5, 6),
          line,
        );
    }
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.icon != icon || old.color != color;
}

/// The book with a rising sun, used in headers.
class BookSunPainter extends CustomPainter {
  const BookSunPainter({required this.book, required this.sun, this.rise = 1});

  final Color book;
  final Color sun;

  /// 0 = sun hidden in the book, 1 = fully risen.
  final double rise;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final sunCenter = Offset(w * 0.5, h * (0.62 - 0.3 * rise));
    canvas.drawCircle(sunCenter, w * 0.16, Paint()..color = sun);
    final pages = Paint()..color = book;
    final left = Path()
      ..moveTo(w * 0.5, h * 0.6)
      ..quadraticBezierTo(w * 0.3, h * 0.5, w * 0.06, h * 0.56)
      ..lineTo(w * 0.06, h * 0.9)
      ..quadraticBezierTo(w * 0.3, h * 0.84, w * 0.5, h * 0.94)
      ..close();
    final right = Path()
      ..moveTo(w * 0.5, h * 0.6)
      ..quadraticBezierTo(w * 0.7, h * 0.5, w * 0.94, h * 0.56)
      ..lineTo(w * 0.94, h * 0.9)
      ..quadraticBezierTo(w * 0.7, h * 0.84, w * 0.5, h * 0.94)
      ..close();
    canvas.drawPath(left, pages);
    canvas.drawPath(
      right,
      Paint()..color = Color.lerp(book, const Color(0xFF000000), 0.18)!,
    );
    final rays = Paint()
      ..color = sun
      ..strokeWidth = w * 0.03
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 5; i++) {
      final a = math.pi + (i + 1) * math.pi / 6;
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(
        sunCenter + d * w * 0.22,
        sunCenter + d * w * 0.3,
        rays..color = sun.withValues(alpha: rise),
      );
    }
  }

  @override
  bool shouldRepaint(BookSunPainter old) =>
      old.rise != rise || old.book != book || old.sun != sun;
}
