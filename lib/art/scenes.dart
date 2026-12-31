import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/colors.dart';
import 'kit.dart';
import 'night_scenes.dart';

/// Draws one idea's scene on a 360 x 260 canvas whose background is already
/// filled with the idea's category color.
typedef Scene = void Function(Canvas c);

const Color _cream = Color(0xFFFFF4DA);
const Color _wood = Color(0xFFC98A55);
const Color _paleSun = Color(0xFFFFE08A);

Paint _f(Color c) => Kit.fill(c);
Paint _s(Color c, double w) => Kit.stroke(c, w);
RRect _rr(Rect r, double radius) =>
    RRect.fromRectAndRadius(r, Radius.circular(radius));

/// The scene for each idea number: 1 to 25 here in Class Day colors, and
/// 26 to 100 in night_scenes.dart.
const Map<int, Scene> scenes = {
  1: _openDoor,
  2: _lighthouse,
  3: _footprints,
  4: _speechShapes,
  5: _magnifier,
  6: _stones,
  7: _deskRows,
  8: _kites,
  9: _trainSwitch,
  10: _bells,
  11: _splitPath,
  12: _umbrella,
  13: _dottedPath,
  14: _twoChairs,
  15: _clockAndCups,
  16: _corkBoard,
  17: _fence,
  18: _wateringCan,
  19: _jarShelf,
  20: _puzzle,
  21: _bagHooks,
  22: _ropeKnot,
  23: _paperPlane,
  24: _balanceOfSuns,
  25: _lanternPath,
  ...nightScenes,
};

// 1. Open door with morning light on the floor.
void _openDoor(Canvas c) {
  Kit.floor(c, 206, TeachHopeColors.plum);
  Kit.clock(c, const Offset(300, 58), 22, hour: 8, minute: 25);
  Kit.door(c, const Rect.fromLTWH(96, 40, 104, 166), open: true);
  final light = Path()
    ..moveTo(96, 206)
    ..lineTo(200, 206)
    ..lineTo(262, 260)
    ..lineTo(36, 260)
    ..close();
  c.drawPath(light, _f(_paleSun.withValues(alpha: 0.9)));
  Kit.plant(c, const Offset(292, 176), 34);
}

// 2. Lighthouse beam over rows of desks.
void _lighthouse(Canvas c) {
  Kit.hills(c, [Kit.pale(TeachHopeColors.blue, 0.55)], base: 190);
  final beam = Path()
    ..moveTo(78, 70)
    ..lineTo(360, 24)
    ..lineTo(360, 168)
    ..close();
  c.drawPath(beam, _f(_paleSun.withValues(alpha: 0.55)));
  final tower = Path()
    ..moveTo(58, 210)
    ..lineTo(68, 78)
    ..lineTo(88, 78)
    ..lineTo(98, 210)
    ..close();
  c.drawPath(tower, _f(TeachHopeColors.white));
  for (final y in [110.0, 150.0, 190.0]) {
    c.drawRect(Rect.fromLTWH(60, y, 37, 12), _f(TeachHopeColors.coral));
  }
  c.drawRect(
    const Rect.fromLTWH(84, 78, 14, 132),
    _f(Kit.shade(TeachHopeColors.white, 0.08)),
  );
  c.drawRRect(
    _rr(const Rect.fromLTWH(62, 56, 32, 24), 4),
    _f(TeachHopeColors.sun),
  );
  c.drawPath(
    Path()
      ..moveTo(58, 58)
      ..lineTo(78, 40)
      ..lineTo(98, 58)
      ..close(),
    _f(TeachHopeColors.plum),
  );
  for (var row = 0; row < 3; row++) {
    for (var col = 0; col < 4; col++) {
      final w = 34.0 + row * 4;
      Kit.desk(
        c,
        Offset(150 + col * 52.0 + row * 6, 150 + row * 32.0),
        w,
        color: row == 0
            ? Kit.pale(TeachHopeColors.sunShade, 0.3)
            : TeachHopeColors.sunShade,
      );
    }
  }
}

// 3. Footprints on a looping path.
void _footprints(Canvas c) {
  c.drawRect(
    const Rect.fromLTWH(0, 0, 360, 260),
    _f(Kit.pale(TeachHopeColors.leaf, 0.35)),
  );
  final loop = Path()
    ..moveTo(40, 230)
    ..cubicTo(90, 150, 300, 230, 290, 130)
    ..cubicTo(280, 40, 140, 50, 150, 120)
    ..cubicTo(160, 190, 330, 180, 330, 40);
  Kit.path(c, loop, color: _cream, width: 34);
  final metric = loop.computeMetrics().first;
  var left = true;
  for (double d = 24; d < metric.length - 16; d += 34) {
    final t = metric.getTangentForOffset(d)!;
    final normal = Offset(-t.vector.dy, t.vector.dx);
    final at = t.position + normal * (left ? 7 : -7);
    c.save();
    c.translate(at.dx, at.dy);
    c.rotate(math.atan2(t.vector.dy, t.vector.dx) + math.pi / 2);
    // A shoe print: sole in front, heel behind.
    c.drawRRect(
      _rr(const Rect.fromLTWH(-5, -13, 10, 14), 5),
      _f(TeachHopeColors.plum),
    );
    c.drawRRect(
      _rr(const Rect.fromLTWH(-4.5, 3, 9, 8), 4),
      _f(TeachHopeColors.plum),
    );
    c.restore();
    left = !left;
  }
}

// 4. Small speech shape beside a big empty one.
void _speechShapes(Canvas c) {
  Kit.speech(c, const Rect.fromLTWH(40, 34, 200, 126));
  Kit.speech(
    c,
    const Rect.fromLTWH(250, 150, 78, 46),
    color: TeachHopeColors.sun,
    tailRight: true,
  );
  for (var i = 0; i < 3; i++) {
    c.drawCircle(Offset(272 + i * 17.0, 173), 4.5, _f(TeachHopeColors.plum));
  }
}

// 5. Magnifying glass over a shining page.
void _magnifier(Canvas c) {
  Kit.paper(c, const Rect.fromLTWH(70, 30, 170, 206), lines: 7, tilt: -0.06);
  final lens = const Offset(196, 116);
  for (var i = 0; i < 8; i++) {
    final a = i * math.pi / 4;
    c.drawLine(
      lens + Offset(math.cos(a), math.sin(a)) * 64,
      lens + Offset(math.cos(a), math.sin(a)) * 80,
      _s(TeachHopeColors.sun, 6),
    );
  }
  c.drawCircle(lens, 50, _f(_paleSun.withValues(alpha: 0.75)));
  c.drawCircle(lens, 50, _s(TeachHopeColors.plum, 12));
  final star = Path();
  for (var i = 0; i < 10; i++) {
    final r = i.isEven ? 22.0 : 9.0;
    final a = -math.pi / 2 + i * math.pi / 5;
    final p = lens + Offset(math.cos(a), math.sin(a)) * r;
    i == 0 ? star.moveTo(p.dx, p.dy) : star.lineTo(p.dx, p.dy);
  }
  c.drawPath(star..close(), _f(TeachHopeColors.coral));
  c.drawLine(
    const Offset(232, 152),
    const Offset(290, 214),
    _s(TeachHopeColors.plum, 18),
  );
  c.drawLine(
    const Offset(240, 160),
    const Offset(290, 214),
    _s(TeachHopeColors.plumDeep, 8),
  );
}

// 6. Four smooth stones in a row.
void _stones(Canvas c) {
  c.drawRect(const Rect.fromLTWH(0, 170, 360, 90), _f(const Color(0xFFF2DDB8)));
  final sizes = [52.0, 44.0, 38.0, 32.0];
  final colors = [
    TeachHopeColors.plum,
    TeachHopeColors.ring,
    TeachHopeColors.lavender,
    TeachHopeColors.mutedInk,
  ];
  var x = 56.0;
  for (var i = 0; i < 4; i++) {
    final w = sizes[i] * 1.5, h = sizes[i];
    final r = Rect.fromLTWH(x, 184 - h, w, h);
    c.drawOval(
      Rect.fromLTWH(x + 6, 180, w, 12),
      _f(Kit.shade(const Color(0xFFF2DDB8), 0.15)),
    );
    c.drawOval(r, _f(colors[i]));
    c.save();
    c.clipPath(Path()..addOval(r));
    c.drawOval(r.translate(-w * 0.2, -h * 0.25), _f(Kit.pale(colors[i], 0.25)));
    c.restore();
    x += w + 12;
  }
}

// 7. Desks in neat rows from above.
void _deskRows(Canvas c) {
  c.drawRRect(
    _rr(const Rect.fromLTWH(120, 14, 120, 26), 6),
    _f(TeachHopeColors.plum),
  );
  for (var row = 0; row < 3; row++) {
    for (var col = 0; col < 4; col++) {
      Kit.deskFromAbove(c, Offset(66 + col * 76.0, 78 + row * 62.0), 46);
    }
  }
}

// 8. Two kites held by one hand.
void _kites(Canvas c) {
  Kit.cloud(c, const Offset(30, 30), 90);
  Kit.cloud(c, const Offset(250, 70), 80);
  void kite(Offset top, Color color, double size) {
    final k = Path()
      ..moveTo(top.dx, top.dy)
      ..lineTo(top.dx + size * 0.55, top.dy + size * 0.6)
      ..lineTo(top.dx, top.dy + size * 1.4)
      ..lineTo(top.dx - size * 0.55, top.dy + size * 0.6)
      ..close();
    c.drawPath(k, _f(color));
    c.drawPath(
      Path()
        ..moveTo(top.dx, top.dy)
        ..lineTo(top.dx + size * 0.55, top.dy + size * 0.6)
        ..lineTo(top.dx, top.dy + size * 1.4)
        ..close(),
      _f(Kit.shade(color)),
    );
    final tail = Path()..moveTo(top.dx, top.dy + size * 1.4);
    tail.cubicTo(
      top.dx - 14,
      top.dy + size * 1.7,
      top.dx + 14,
      top.dy + size * 1.9,
      top.dx - 4,
      top.dy + size * 2.2,
    );
    c.drawPath(tail, _s(color, 3));
  }

  c.drawLine(
    const Offset(176, 214),
    const Offset(110, 92),
    _s(TeachHopeColors.ink, 2),
  );
  c.drawLine(
    const Offset(184, 214),
    const Offset(258, 66),
    _s(TeachHopeColors.ink, 2),
  );
  kite(const Offset(110, 24), TeachHopeColors.coral, 50);
  kite(const Offset(258, 8), TeachHopeColors.sun, 42);
  Kit.hand(c, const Offset(180, 222), 34);
}

// 9. Train switching tracks.
void _trainSwitch(Canvas c) {
  Kit.hills(c, [Kit.pale(TeachHopeColors.leaf, 0.5)], base: 120);
  void track(Path p) {
    c.drawPath(p, _s(_wood, 22));
    c.drawPath(p, _s(TeachHopeColors.mutedInk, 3));
  }

  final straight = Path()
    ..moveTo(0, 220)
    ..lineTo(360, 220);
  final branch = Path()
    ..moveTo(150, 220)
    ..quadraticBezierTo(240, 218, 360, 168);
  track(straight);
  track(branch);
  // Switch lever.
  c.drawLine(
    const Offset(150, 238),
    const Offset(170, 206),
    _s(TeachHopeColors.plum, 5),
  );
  c.drawCircle(const Offset(170, 206), 6, _f(TeachHopeColors.coral));
  // Train on the branch.
  c.save();
  c.translate(268, 178);
  c.rotate(-0.36);
  c.drawRRect(
    _rr(const Rect.fromLTWH(-40, -46, 84, 48), 12),
    _f(TeachHopeColors.coral),
  );
  c.drawRRect(
    _rr(const Rect.fromLTWH(12, -46, 32, 48), 10),
    _f(TeachHopeColors.coralShade),
  );
  c.drawRRect(
    _rr(const Rect.fromLTWH(-30, -38, 30, 18), 5),
    _f(TeachHopeColors.paleSky),
  );
  c.drawCircle(const Offset(-22, 4), 9, _f(TeachHopeColors.plum));
  c.drawCircle(const Offset(22, 4), 9, _f(TeachHopeColors.plum));
  c.restore();
}

// 10. Many small bells on a line.
void _bells(Canvas c) {
  final line = Path()
    ..moveTo(0, 60)
    ..quadraticBezierTo(180, 110, 360, 60);
  c.drawPath(line, _s(TeachHopeColors.plum, 4));
  final metric = line.computeMetrics().first;
  final colors = [
    TeachHopeColors.sun,
    TeachHopeColors.coral,
    TeachHopeColors.white,
    TeachHopeColors.plum,
  ];
  for (var i = 0; i < 7; i++) {
    final t = metric.getTangentForOffset(metric.length * (i + 1) / 8)!;
    final top = t.position;
    final drop = 30.0 + (i % 3) * 22;
    c.drawLine(top, top.translate(0, drop), _s(TeachHopeColors.plum, 2));
    final b = top.translate(0, drop);
    final bell = Path()
      ..moveTo(b.dx - 6, b.dy)
      ..quadraticBezierTo(b.dx - 16, b.dy + 6, b.dx - 18, b.dy + 30)
      ..lineTo(b.dx + 18, b.dy + 30)
      ..quadraticBezierTo(b.dx + 16, b.dy + 6, b.dx + 6, b.dy)
      ..close();
    final color = colors[i % colors.length];
    c.drawPath(bell, _f(color));
    c.drawRect(
      Rect.fromLTWH(b.dx + 6, b.dy + 4, 12, 26),
      _f(Kit.shade(color, 0.15)),
    );
    c.drawCircle(b.translate(0, 34), 5, _f(TeachHopeColors.ink));
  }
}

// 11. Path that splits toward two sunny hills.
void _splitPath(Canvas c) {
  Kit.sun(c, const Offset(96, 70), 26);
  Kit.sun(c, const Offset(272, 62), 22);
  final hill1 = Path()
    ..moveTo(0, 150)
    ..quadraticBezierTo(96, 60, 200, 160)
    ..lineTo(0, 160)
    ..close();
  final hill2 = Path()
    ..moveTo(160, 160)
    ..quadraticBezierTo(272, 52, 360, 140)
    ..lineTo(360, 160)
    ..close();
  c.drawPath(hill1, _f(TeachHopeColors.leaf));
  c.drawPath(hill2, _f(Kit.shade(TeachHopeColors.leaf, 0.1)));
  c.drawRect(
    const Rect.fromLTWH(0, 156, 360, 104),
    _f(Kit.pale(TeachHopeColors.leaf, 0.3)),
  );
  final left = Path()
    ..moveTo(180, 260)
    ..quadraticBezierTo(176, 200, 110, 150);
  final right = Path()
    ..moveTo(180, 260)
    ..quadraticBezierTo(184, 200, 262, 148);
  Kit.path(c, left, color: _cream, width: 22);
  Kit.path(c, right, color: _cream, width: 22);
}

// 12. Umbrella held over a small plant.
void _umbrella(Canvas c) {
  final rain = _s(TeachHopeColors.white.withValues(alpha: 0.8), 3);
  for (var i = 0; i < 14; i++) {
    final x = 14.0 + i * 25;
    c.drawLine(
      Offset(x, 10 + (i % 3) * 14),
      Offset(x - 6, 34 + (i % 3) * 14),
      rain,
    );
  }
  Kit.floor(c, 222, Kit.shade(TeachHopeColors.sky, 0.15));
  Kit.plant(c, const Offset(150, 186), 40);
  final canopy = Path()
    ..moveTo(60, 112)
    ..quadraticBezierTo(170, 0, 280, 112)
    ..quadraticBezierTo(253, 100, 225, 112)
    ..quadraticBezierTo(197, 100, 170, 112)
    ..quadraticBezierTo(142, 100, 115, 112)
    ..quadraticBezierTo(87, 100, 60, 112)
    ..close();
  c.drawPath(canopy, _f(TeachHopeColors.coral));
  c.save();
  c.clipPath(canopy);
  c.drawRect(
    const Rect.fromLTWH(170, 0, 120, 120),
    _f(TeachHopeColors.coralShade),
  );
  c.restore();
  c.drawLine(
    const Offset(170, 40),
    const Offset(220, 196),
    _s(TeachHopeColors.plum, 5),
  );
  Kit.hand(c, const Offset(224, 214), 26, angle: -0.3);
}

// 13. Dotted path winding between desks.
void _dottedPath(Canvas c) {
  const spots = [
    Offset(70, 60),
    Offset(200, 50),
    Offset(300, 110),
    Offset(110, 150),
    Offset(240, 200),
    Offset(60, 220),
  ];
  for (final s in spots) {
    Kit.deskFromAbove(c, s, 44, color: TeachHopeColors.white);
  }
  final route = Path()
    ..moveTo(20, 20)
    ..cubicTo(160, 10, 120, 110, 200, 110)
    ..cubicTo(300, 110, 330, 180, 250, 150)
    ..cubicTo(170, 130, 160, 240, 340, 240);
  Kit.path(c, route, color: TeachHopeColors.coral, width: 9, dotted: true);
}

// 14. Two chairs facing each other by a window.
void _twoChairs(Canvas c) {
  c.drawRect(
    const Rect.fromLTWH(0, 0, 360, 200),
    _f(Kit.pale(TeachHopeColors.salmon, 0.35)),
  );
  Kit.floor(c, 200, _wood);
  Kit.window(c, const Rect.fromLTWH(124, 24, 112, 96));
  Kit.chair(c, const Offset(66, 170), 66);
  Kit.chair(
    c,
    const Offset(228, 170),
    66,
    facingRight: false,
    color: TeachHopeColors.plum,
  );
  c.drawRRect(
    _rr(const Rect.fromLTWH(152, 156, 56, 10), 4),
    _f(TeachHopeColors.sunShade),
  );
  c.drawRect(
    const Rect.fromLTWH(176, 166, 8, 46),
    _f(Kit.shade(TeachHopeColors.sunShade, 0.3)),
  );
}

// 15. A small clock beside two cups on a table.
void _clockAndCups(Canvas c) {
  c.drawRRect(_rr(const Rect.fromLTWH(20, 170, 320, 22), 8), _f(_wood));
  c.drawRect(const Rect.fromLTWH(20, 184, 320, 8), _f(Kit.shade(_wood, 0.2)));
  Kit.clock(c, const Offset(110, 124), 44, hour: 10, minute: 10);
  c.drawRRect(
    _rr(const Rect.fromLTWH(80, 162, 60, 10), 4),
    _f(TeachHopeColors.plum),
  );
  void cup(double x, Color color) {
    c.drawRRect(_rr(Rect.fromLTWH(x, 128, 44, 42), 10), _f(color));
    c.drawRect(Rect.fromLTWH(x + 28, 128, 16, 42), _f(Kit.shade(color)));
    c.drawCircle(Offset(x + 50, 146), 10, _s(color, 6));
    final steam = Path()
      ..moveTo(x + 22, 120)
      ..cubicTo(x + 10, 104, x + 32, 96, x + 20, 80);
    c.drawPath(steam, _s(TeachHopeColors.white, 4));
  }

  cup(196, TeachHopeColors.white);
  cup(264, TeachHopeColors.sun);
}

// 16. Name cards pinned to a cork board.
void _corkBoard(Canvas c) {
  c.drawRRect(_rr(const Rect.fromLTWH(30, 24, 300, 200), 10), _f(_wood));
  c.drawRRect(
    _rr(const Rect.fromLTWH(42, 36, 276, 176), 6),
    _f(const Color(0xFFDDAA77)),
  );
  final colors = [
    TeachHopeColors.white,
    TeachHopeColors.sun,
    TeachHopeColors.paleSky,
    TeachHopeColors.lavender,
    TeachHopeColors.peach,
    TeachHopeColors.white,
  ];
  for (var i = 0; i < 6; i++) {
    final col = i % 3, row = i ~/ 3;
    final r = Rect.fromLTWH(60 + col * 86.0, 52 + row * 80.0, 70, 50);
    c.save();
    c.translate(r.center.dx, r.center.dy);
    c.rotate((i.isEven ? -1 : 1) * 0.05);
    final local = Rect.fromCenter(
      center: Offset.zero,
      width: r.width,
      height: r.height,
    );
    c.drawRRect(
      _rr(local.translate(3, 4), 4),
      _f(Kit.shade(const Color(0xFFDDAA77), 0.2)),
    );
    c.drawRRect(_rr(local, 4), _f(colors[i]));
    c.drawLine(
      const Offset(-22, 4),
      const Offset(20, 4),
      _s(TeachHopeColors.ink, 4),
    );
    c.drawCircle(const Offset(0, -18), 5, _f(TeachHopeColors.coral));
    c.restore();
  }
}

// 17. A sturdy fence with flowers growing along it.
void _fence(Canvas c) {
  Kit.sun(c, const Offset(300, 50), 24);
  c.drawRect(const Rect.fromLTWH(0, 196, 360, 64), _f(TeachHopeColors.leaf));
  c.drawRect(const Rect.fromLTWH(0, 120, 360, 14), _f(TeachHopeColors.white));
  c.drawRect(const Rect.fromLTWH(0, 162, 360, 14), _f(TeachHopeColors.white));
  for (var i = 0; i < 8; i++) {
    final x = 14.0 + i * 46;
    final post = Path()
      ..moveTo(x, 96)
      ..lineTo(x + 14, 84)
      ..lineTo(x + 28, 96)
      ..lineTo(x + 28, 206)
      ..lineTo(x, 206)
      ..close();
    c.drawPath(post, _f(TeachHopeColors.white));
    c.drawRect(
      Rect.fromLTWH(x + 20, 96, 8, 110),
      _f(Kit.shade(TeachHopeColors.white, 0.1)),
    );
  }
  final flowerColors = [
    TeachHopeColors.coral,
    TeachHopeColors.sun,
    TeachHopeColors.lavender,
  ];
  for (var i = 0; i < 9; i++) {
    final x = 30.0 + i * 38, top = 170.0 - (i % 3) * 12;
    c.drawLine(
      Offset(x, 210),
      Offset(x, top),
      _s(Kit.shade(TeachHopeColors.leaf, 0.25), 4),
    );
    final color = flowerColors[i % 3];
    for (var p = 0; p < 5; p++) {
      final a = p * 2 * math.pi / 5;
      c.drawCircle(
        Offset(x, top) + Offset(math.cos(a), math.sin(a)) * 7,
        6,
        _f(color),
      );
    }
    c.drawCircle(Offset(x, top), 4, _f(TeachHopeColors.sun));
  }
}

// 18. A watering can over a dry seedling.
void _wateringCan(Canvas c) {
  c.drawRect(const Rect.fromLTWH(0, 200, 360, 60), _f(const Color(0xFFD9B48A)));
  for (var i = 0; i < 4; i++) {
    c.drawLine(
      Offset(100.0 + i * 50, 214),
      Offset(120.0 + i * 50, 222),
      _s(Kit.shade(const Color(0xFFD9B48A), 0.2), 3),
    );
  }
  // Seedling.
  c.drawLine(
    const Offset(236, 204),
    const Offset(236, 172),
    _s(TeachHopeColors.leaf, 5),
  );
  c.drawOval(const Rect.fromLTWH(212, 160, 24, 14), _f(TeachHopeColors.leaf));
  c.drawOval(
    const Rect.fromLTWH(236, 164, 22, 12),
    _f(Kit.shade(TeachHopeColors.leaf, 0.15)),
  );
  // Water drops.
  for (var i = 0; i < 5; i++) {
    final at = Offset(214.0 + i * 9, 112.0 + i * 10);
    c.drawOval(
      Rect.fromCenter(center: at, width: 7, height: 11),
      _f(TeachHopeColors.blue),
    );
  }
  // Can, tilted.
  c.save();
  c.translate(130, 92);
  c.rotate(0.35);
  c.drawRRect(
    _rr(const Rect.fromLTWH(-50, -30, 92, 70), 14),
    _f(TeachHopeColors.blue),
  );
  c.drawRRect(
    _rr(const Rect.fromLTWH(14, -30, 28, 70), 12),
    _f(Kit.shade(TeachHopeColors.blue)),
  );
  c.drawLine(
    const Offset(42, 18),
    const Offset(96, -8),
    _s(TeachHopeColors.blue, 12),
  );
  c.drawRRect(
    _rr(const Rect.fromLTWH(90, -20, 18, 22), 5),
    _f(Kit.shade(TeachHopeColors.blue)),
  );
  final handle = Path()
    ..moveTo(-40, -30)
    ..quadraticBezierTo(-4, -78, 30, -30);
  c.drawPath(handle, _s(TeachHopeColors.plum, 9));
  c.restore();
}

// 19. A shelf of jars, each a different color.
void _jarShelf(Canvas c) {
  for (final y in [116.0, 220.0]) {
    c.drawRRect(_rr(Rect.fromLTWH(24, y, 312, 14), 4), _f(_wood));
    c.drawRect(Rect.fromLTWH(24, y + 10, 312, 4), _f(Kit.shade(_wood, 0.2)));
  }
  final contents = [
    TeachHopeColors.sun,
    TeachHopeColors.coral,
    TeachHopeColors.leaf,
    TeachHopeColors.blue,
    TeachHopeColors.plum,
    TeachHopeColors.peach,
    TeachHopeColors.lavender,
    TeachHopeColors.sunShade,
  ];
  for (var i = 0; i < 8; i++) {
    final row = i ~/ 4, col = i % 4;
    final h = 64.0 - (col % 2) * 12;
    final bottom = row == 0 ? 116.0 : 220.0;
    Kit.jar(
      c,
      Rect.fromLTWH(44 + col * 74.0, bottom - h, 50, h),
      level: 0.45 + (i % 3) * 0.18,
      content: contents[i],
    );
  }
}

// 20. Puzzle pieces fitting together on a desk.
void _puzzle(Canvas c) {
  c.drawRect(const Rect.fromLTWH(0, 150, 360, 110), _f(_wood));
  c.drawRect(const Rect.fromLTWH(0, 150, 360, 8), _f(Kit.pale(_wood, 0.25)));
  Path piece(
    Offset o,
    double s, {
    bool knobRight = true,
    bool knobDown = false,
  }) {
    final p = Path()..addRRect(_rr(Rect.fromLTWH(o.dx, o.dy, s, s), 6));
    if (knobRight) {
      p.addOval(
        Rect.fromCircle(
          center: Offset(o.dx + s, o.dy + s / 2),
          radius: s * 0.18,
        ),
      );
    }
    if (knobDown) {
      p.addOval(
        Rect.fromCircle(
          center: Offset(o.dx + s / 2, o.dy + s),
          radius: s * 0.18,
        ),
      );
    }
    return p;
  }

  final pieces = [
    (const Offset(96, 70), TeachHopeColors.sun, true, true),
    (const Offset(166, 70), TeachHopeColors.coral, false, true),
    (const Offset(96, 140), TeachHopeColors.blue, true, false),
    (const Offset(186, 156), TeachHopeColors.lavender, false, false),
  ];
  for (final (o, color, right, down) in pieces) {
    final p = piece(o, 70, knobRight: right, knobDown: down);
    c.drawPath(p.shift(const Offset(4, 5)), _f(Kit.shade(color, 0.3)));
    c.drawPath(p, _f(color));
  }
}

// 21. A row of hooks with school bags by a door.
void _bagHooks(Canvas c) {
  Kit.floor(c, 214, TeachHopeColors.plum);
  Kit.door(
    c,
    const Rect.fromLTWH(272, 50, 70, 164),
    leaf: TeachHopeColors.blue,
  );
  c.drawRRect(_rr(const Rect.fromLTWH(20, 70, 230, 14), 5), _f(_wood));
  final bags = [
    TeachHopeColors.coral,
    TeachHopeColors.sun,
    TeachHopeColors.leaf,
    TeachHopeColors.lavender,
  ];
  for (var i = 0; i < 4; i++) {
    final x = 46.0 + i * 54;
    c.drawCircle(Offset(x, 90), 5, _f(TeachHopeColors.ink));
    final strap = Path()
      ..moveTo(x - 12, 118)
      ..quadraticBezierTo(x, 80, x + 12, 118);
    c.drawPath(strap, _s(Kit.shade(bags[i], 0.3), 5));
    final bag = Rect.fromLTWH(x - 22, 114, 44, 58 + (i % 2) * 10);
    c.drawRRect(_rr(bag, 12), _f(bags[i]));
    c.drawRRect(
      _rr(Rect.fromLTWH(bag.left + 6, bag.bottom - 26, bag.width - 12, 18), 6),
      _f(Kit.shade(bags[i])),
    );
  }
}

// 22. Two ends of a rope tied in a knot.
void _ropeKnot(Canvas c) {
  final rope = _s(_wood, 16);
  final left = Path()
    ..moveTo(0, 170)
    ..cubicTo(80, 200, 120, 100, 170, 130);
  final right = Path()
    ..moveTo(360, 90)
    ..cubicTo(280, 60, 240, 170, 190, 130);
  c.drawPath(left, rope);
  c.drawPath(right, rope);
  final knot = Rect.fromCenter(
    center: const Offset(180, 130),
    width: 52,
    height: 40,
  );
  c.drawOval(knot, _f(Kit.shade(_wood, 0.1)));
  c.drawArc(knot.deflate(8), -0.6, 2.6, false, _s(Kit.pale(_wood, 0.3), 6));
  c.drawLine(const Offset(200, 146), const Offset(222, 186), _s(_wood, 12));
  c.drawLine(const Offset(162, 112), const Offset(144, 74), _s(_wood, 12));
  final grain = _s(Kit.shade(_wood, 0.25), 2);
  for (final p in [left, right]) {
    for (final m in p.computeMetrics()) {
      for (double d = 8; d < m.length; d += 14) {
        final t = m.getTangentForOffset(d)!;
        final n = Offset(-t.vector.dy, t.vector.dx) * 7;
        c.drawLine(t.position - n, t.position + n * 0.2, grain);
      }
    }
  }
}

// 23. A paper plane flying toward a house with a lit window.
void _paperPlane(Canvas c) {
  Kit.hills(c, [
    Kit.pale(TeachHopeColors.leaf, 0.45),
    TeachHopeColors.leaf,
  ], base: 170);
  // House.
  c.drawRect(const Rect.fromLTWH(232, 120, 96, 80), _f(TeachHopeColors.white));
  c.drawRect(
    const Rect.fromLTWH(300, 120, 28, 80),
    _f(Kit.shade(TeachHopeColors.white, 0.08)),
  );
  c.drawPath(
    Path()
      ..moveTo(222, 124)
      ..lineTo(280, 78)
      ..lineTo(338, 124)
      ..close(),
    _f(TeachHopeColors.coral),
  );
  c.drawRRect(
    _rr(const Rect.fromLTWH(248, 140, 30, 26), 3),
    _f(TeachHopeColors.sun),
  );
  c.drawRect(const Rect.fromLTWH(292, 160, 20, 40), _f(TeachHopeColors.plum));
  // Flight path and plane.
  final trail = Path()
    ..moveTo(20, 150)
    ..cubicTo(70, 60, 120, 130, 160, 80);
  Kit.path(c, trail, color: TeachHopeColors.white, width: 5, dotted: true);
  final plane = Path()
    ..moveTo(206, 60)
    ..lineTo(150, 74)
    ..lineTo(172, 82)
    ..close();
  c.drawPath(plane, _f(TeachHopeColors.white));
  c.drawPath(
    Path()
      ..moveTo(206, 60)
      ..lineTo(172, 82)
      ..lineTo(178, 98)
      ..close(),
    _f(Kit.shade(TeachHopeColors.white, 0.15)),
  );
}

// 24. A balance tipping toward a pile of small suns.
void _balanceOfSuns(Canvas c) {
  c.drawRRect(
    _rr(const Rect.fromLTWH(150, 216, 60, 14), 6),
    _f(TeachHopeColors.plum),
  );
  c.drawRect(const Rect.fromLTWH(174, 90, 12, 128), _f(TeachHopeColors.plum));
  c.save();
  c.translate(180, 92);
  c.rotate(-0.2);
  c.drawRRect(
    _rr(const Rect.fromLTWH(-120, -5, 240, 10), 5),
    _f(TeachHopeColors.plum),
  );
  c.restore();
  final leftEnd = const Offset(180 - 117, 92 + 24);
  final rightEnd = const Offset(180 + 117, 92 - 24);
  void pan(Offset hang, double drop) {
    c.drawLine(hang, hang.translate(-24, drop), _s(TeachHopeColors.ink, 2));
    c.drawLine(hang, hang.translate(24, drop), _s(TeachHopeColors.ink, 2));
    c.drawArc(
      Rect.fromCenter(center: hang.translate(0, drop), width: 70, height: 30),
      0,
      math.pi,
      true,
      _f(TeachHopeColors.white),
    );
  }

  pan(leftEnd, 60);
  pan(rightEnd, 60);
  // Many suns on the lower (left) side.
  for (final o in [
    const Offset(-16, 48),
    const Offset(4, 46),
    const Offset(22, 49),
    const Offset(-6, 34),
    const Offset(12, 34),
    const Offset(2, 20),
  ]) {
    Kit.sun(c, leftEnd + o, 9);
  }
  // One small cloud on the higher side.
  Kit.cloud(c, rightEnd.translate(-20, 36), 40, color: TeachHopeColors.ring);
}

// 25. A lantern held up on a steep path.
void _lanternPath(Canvas c) {
  c.drawRect(
    const Rect.fromLTWH(0, 0, 360, 260),
    _f(Kit.shade(TeachHopeColors.salmon, 0.45)),
  );
  for (final s in const [
    Offset(40, 30),
    Offset(110, 20),
    Offset(300, 40),
    Offset(330, 90),
    Offset(70, 80),
  ]) {
    c.drawCircle(s, 2.5, _f(TeachHopeColors.white));
  }
  final slope = Path()
    ..moveTo(0, 260)
    ..lineTo(0, 230)
    ..quadraticBezierTo(180, 200, 360, 90)
    ..lineTo(360, 260)
    ..close();
  c.drawPath(slope, _f(TeachHopeColors.plum));
  final path = Path()
    ..moveTo(10, 250)
    ..quadraticBezierTo(190, 222, 350, 112);
  Kit.path(c, path, color: Kit.pale(TeachHopeColors.plum, 0.35), width: 14);
  final lamp = const Offset(196, 110);
  c.drawCircle(lamp, 60, _f(_paleSun.withValues(alpha: 0.25)));
  c.drawCircle(lamp, 34, _f(_paleSun.withValues(alpha: 0.4)));
  c.drawRRect(
    _rr(Rect.fromCenter(center: lamp, width: 30, height: 40), 8),
    _f(TeachHopeColors.sun),
  );
  c.drawRRect(
    _rr(
      Rect.fromCenter(center: lamp.translate(0, -24), width: 20, height: 8),
      3,
    ),
    _f(TeachHopeColors.ink),
  );
  c.drawArc(
    Rect.fromCenter(center: lamp.translate(0, -30), width: 18, height: 18),
    math.pi,
    math.pi,
    false,
    _s(TeachHopeColors.ink, 3),
  );
  c.drawLine(
    lamp.translate(0, -38),
    lamp.translate(0, -44),
    _s(TeachHopeColors.ink, 3),
  );
  Kit.hand(
    c,
    lamp.translate(0, -36),
    16,
    angle: math.pi,
    sleeve: TeachHopeColors.blue,
  );
}
