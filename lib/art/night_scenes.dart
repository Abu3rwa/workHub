import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'kit.dart';
import 'scenes.dart';

// Pictures 26 to 100, drawn in calm night colors. The painter sets
// [Kit.p] to [ArtPalette.night] before any of these run, so every color
// here comes from Kit.p. Each scene matches the idea's spoken description
// in lib/data/ideas.dart.

ArtPalette get _p => Kit.p;
Paint _f(Color c) => Kit.fill(c);
Paint _s(Color c, double w) => Kit.stroke(c, w);
RRect _rr(Rect r, double radius) =>
    RRect.fromRectAndRadius(r, Radius.circular(radius));

const Color _wood = Color(0xFF8A6448);
const Color _woodDark = Color(0xFF6B4C37);
const Color _lampGlow = Color(0xFFFFE3A3);

/// The night scenes, by idea number.
const Map<int, Scene> nightScenes = {
  26: _cardStack,
  27: _steppingStones,
  28: _marbleJar,
  29: _calendarCircles,
  30: _highlighter,
  31: _recipeCard,
  32: _pictureBook,
  33: _tidyDesk,
  34: _cardFan,
  35: _dartTarget,
  36: _wallCalendar,
  37: _overflowingCup,
  38: _whiteboardLedge,
  39: _signpost,
  40: _glowingRung,
  41: _twoKeys,
  42: _ticketBox,
  43: _gateHinge,
  44: _clipboardTicks,
  45: _twoNotebooks,
  46: _hourglass,
  47: _nameSticks,
  48: _marginNote,
  49: _modelBoat,
  50: _twoLinesAndStar,
  51: _stakedTree,
  52: _tallStep,
  53: _facingSpeech,
  54: _spotlightBlock,
  55: _eraser,
  56: _frameLines,
  57: _quilt,
  58: _lanes,
  59: _toolbox,
  60: _calmLake,
  61: _tornMap,
  62: _islandBridge,
  63: _gears,
  64: _bookOnStack,
  65: _roundTable,
  66: _trainingWheels,
  67: _keyRing,
  68: _stoneCircle,
  69: _plan,
  70: _threeBranches,
  71: _paperFan,
  72: _breezeWindow,
  73: _twoGlasses,
  74: _shelf,
  75: _pencilOnBook,
  76: _sealedLetter,
  77: _twoWindows,
  78: _blockPyramid,
  79: _hillLamp,
  80: _tiedPapers,
  81: _quillScroll,
  82: _sillLantern,
  83: _balance,
  84: _dominoes,
  85: _compassMap,
  86: _stool,
  87: _globe,
  88: _seedlingAndTree,
  89: _threeCups,
  90: _plantChart,
  91: _keyAndChest,
  92: _sprout,
  93: _planAndStopwatch,
  94: _stencil,
  95: _peakSunrise,
  96: _flameToFire,
  97: _litRing,
  98: _spade,
  99: _birdsOnWire,
  100: _logRings,
};

// ------------------------------------------------------------- helpers

/// A few soft stars. [seed] picks a different but fixed pattern.
void _stars(Canvas c, int seed, {int count = 9, double maxY = 120}) {
  final rnd = math.Random(seed);
  for (var i = 0; i < count; i++) {
    final at = Offset(
      14 + rnd.nextDouble() * 332,
      10 + rnd.nextDouble() * maxY,
    );
    final r = 1.2 + rnd.nextDouble() * 1.6;
    c.drawCircle(at, r, _f(_p.white.withValues(alpha: 0.75)));
  }
}

/// A crescent moon.
void _moon(Canvas c, Offset center, double r) {
  final full = Path()..addOval(Rect.fromCircle(center: center, radius: r));
  final cut = Path()
    ..addOval(
      Rect.fromCircle(center: center.translate(r * 0.45, -r * 0.2), radius: r),
    );
  c.drawPath(Path.combine(PathOperation.difference, full, cut), _f(_p.sun));
}

/// A soft round glow of warm light.
void _glow(Canvas c, Offset center, double r, {double strength = 0.35}) {
  for (var i = 4; i >= 1; i--) {
    c.drawCircle(
      center,
      r * i / 4,
      _f(_lampGlow.withValues(alpha: strength / 4)),
    );
  }
}

/// A table top running across the picture.
void _table(Canvas c, double top) {
  c.drawRect(Rect.fromLTWH(0, top, 360, 260 - top), _f(_wood));
  c.drawRect(Rect.fromLTWH(0, top, 360, 6), _f(Kit.pale(_wood, 0.2)));
}

/// A small card with lines.
void _card(Canvas c, Rect r, Color color, {int lines = 3}) {
  c.drawRRect(_rr(r, 6), _f(color));
  for (var i = 0; i < lines; i++) {
    final y = r.top + r.height * (0.3 + i * 0.2);
    c.drawLine(
      Offset(r.left + r.width * 0.14, y),
      Offset(r.right - r.width * (i == lines - 1 ? 0.4 : 0.14), y),
      _s(Kit.shade(color, 0.3), 3),
    );
  }
}

/// A tick mark.
void _tick(Canvas c, Offset at, double size, Color color) {
  c.drawPath(
    Path()
      ..moveTo(at.dx, at.dy)
      ..lineTo(at.dx + size * 0.35, at.dy + size * 0.35)
      ..lineTo(at.dx + size, at.dy - size * 0.45),
    _s(color, size * 0.18),
  );
}

/// A five-point star.
void _star(Canvas c, Offset center, double r, Color color) {
  final path = Path();
  for (var i = 0; i < 10; i++) {
    final rad = i.isEven ? r : r * 0.45;
    final a = -math.pi / 2 + i * math.pi / 5;
    final pt = center + Offset(math.cos(a) * rad, math.sin(a) * rad);
    i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
  }
  c.drawPath(path..close(), _f(color));
}

/// A key lying flat, pointing right.
void _key(Canvas c, Offset bow, double size, Color color, {int teeth = 2}) {
  c.drawCircle(bow, size * 0.34, _f(color));
  c.drawCircle(bow, size * 0.14, _f(Kit.shade(color, 0.45)));
  c.drawRRect(
    _rr(
      Rect.fromLTWH(
        bow.dx + size * 0.28,
        bow.dy - size * 0.07,
        size,
        size * 0.14,
      ),
      3,
    ),
    _f(color),
  );
  for (var i = 0; i < teeth; i++) {
    c.drawRect(
      Rect.fromLTWH(
        bow.dx + size * (0.95 + i * 0.16) + (i == 1 ? size * 0.02 : 0),
        bow.dy + size * 0.05,
        size * 0.1,
        size * (i.isEven ? 0.2 : 0.14),
      ),
      _f(color),
    );
  }
}

/// A plant pot with a few leaves, [height] tall.
void _sproutAt(Canvas c, Offset base, double height, Color leaf) {
  c.drawLine(base, base.translate(0, -height), _s(Kit.shade(leaf, 0.2), 4));
  final leaves = (height / 22).clamp(1, 4).round();
  for (var i = 0; i < leaves; i++) {
    final y = base.dy - height * (0.35 + i * 0.6 / leaves);
    final side = i.isEven ? 1 : -1;
    c.drawOval(
      Rect.fromCenter(
        center: Offset(base.dx + side * 11, y),
        width: 20,
        height: 10,
      ),
      _f(leaf),
    );
  }
}

// ------------------------------------------------------------- 26 to 50

// 26. A stack of five cards held by a paper clip.
void _cardStack(Canvas c) {
  _stars(c, 26);
  _table(c, 200);
  final colors = [_p.sky, _p.lavender, _p.coral, _p.leaf, _p.white];
  for (var i = 0; i < 5; i++) {
    _card(c, Rect.fromLTWH(112 + i * 6.0, 66 + i * 14.0, 140, 92), colors[i]);
  }
  final clip = RRect.fromRectAndRadius(
    const Rect.fromLTWH(196, 52, 22, 70),
    const Radius.circular(11),
  );
  c.drawRRect(clip, _s(_p.ring, 4));
  c.drawRRect(clip.deflate(7), _s(_p.ring, 3));
}

// 27. Stepping stones across a stream.
void _steppingStones(Canvas c) {
  _stars(c, 27, maxY: 70);
  _moon(c, const Offset(300, 40), 18);
  Kit.hills(c, [_p.plumDeep], base: 96);
  final water = Path()
    ..moveTo(0, 130)
    ..quadraticBezierTo(180, 112, 360, 136)
    ..lineTo(360, 260)
    ..lineTo(0, 260)
    ..close();
  c.drawPath(water, _f(_p.blue));
  for (final y in [158.0, 196.0, 232.0]) {
    c.drawLine(Offset(20, y), Offset(110, y + 4), _s(_p.sky, 3));
    c.drawLine(Offset(240, y + 8), Offset(330, y + 4), _s(_p.sky, 3));
  }
  final stones = [
    const Offset(56, 236),
    const Offset(122, 206),
    const Offset(190, 182),
    const Offset(252, 160),
    const Offset(308, 142),
  ];
  for (var i = 0; i < stones.length; i++) {
    final w = 54.0 - i * 6;
    final r = Rect.fromCenter(center: stones[i], width: w, height: w * 0.42);
    c.drawOval(r.shift(const Offset(0, 4)), _f(Kit.shade(_p.mist, 0.3)));
    c.drawOval(r, _f(_p.ring));
  }
}

// 28. A jar filling up with marbles.
void _marbleJar(Canvas c) {
  _stars(c, 28);
  _table(c, 214);
  const jar = Rect.fromLTWH(128, 58, 104, 156);
  Kit.jar(c, jar, level: 0);
  final colors = [_p.sky, _p.coral, _p.sun, _p.leaf, _p.lavender];
  var n = 0;
  for (var row = 0; row < 5; row++) {
    for (var col = 0; col < 5; col++) {
      final x = 142 + col * 19.0 + (row.isOdd ? 9 : 0);
      if (x > 220) continue;
      c.drawCircle(
        Offset(x, 202 - row * 17.0),
        8.5,
        _f(colors[n++ % colors.length]),
      );
    }
  }
  // One marble on its way in.
  c.drawCircle(const Offset(180, 30), 9, _f(_p.sun));
  c.drawLine(const Offset(180, 12), const Offset(180, 4), _s(_p.white, 2));
}

// 29. A calendar page with three days circled.
void _calendarCircles(Canvas c) {
  _stars(c, 29);
  const page = Rect.fromLTWH(92, 34, 176, 194);
  c.drawRRect(_rr(page, 10), _f(_p.white));
  c.drawRRect(
    _rr(Rect.fromLTWH(page.left, page.top, page.width, 36), 10),
    _f(_p.coral),
  );
  for (final x in [124.0, 236.0]) {
    c.drawRRect(_rr(Rect.fromLTWH(x - 4, 24, 8, 24), 4), _f(_p.ring));
  }
  const circled = {3, 10, 22};
  for (var i = 0; i < 28; i++) {
    final at = Offset(112 + (i % 7) * 23.0, 92 + (i ~/ 7) * 34.0);
    c.drawRRect(
      _rr(Rect.fromCenter(center: at, width: 12, height: 8), 2),
      _f(_p.mist),
    );
    if (circled.contains(i)) {
      c.drawCircle(at, 12, _s(_p.blue, 3));
    }
  }
}

// 30. A highlighter lying beside a closed notebook.
void _highlighter(Canvas c) {
  _stars(c, 30);
  _table(c, 190);
  Kit.book(c, const Rect.fromLTWH(70, 120, 150, 84), _p.lavender);
  c.save();
  c.translate(276, 176);
  c.rotate(-0.5);
  c.drawRRect(_rr(const Rect.fromLTWH(-60, -12, 100, 24), 8), _f(_p.sun));
  c.drawRRect(
    _rr(const Rect.fromLTWH(30, -12, 30, 24), 6),
    _f(Kit.shade(_p.sun, 0.2)),
  );
  c.drawRect(const Rect.fromLTWH(-70, -6, 12, 12), _f(_p.sunShade));
  c.restore();
}

// 31. A recipe card beside a mixing bowl.
void _recipeCard(Canvas c) {
  _stars(c, 31);
  _table(c, 196);
  c.save();
  c.translate(110, 142);
  c.rotate(-0.08);
  _card(c, const Rect.fromLTWH(-70, -60, 140, 100), _p.white, lines: 4);
  for (var i = 0; i < 3; i++) {
    c.drawCircle(Offset(-56, -30 + i * 20.0), 3, _f(_p.coral));
  }
  c.restore();
  final bowl = Path()
    ..moveTo(196, 150)
    ..lineTo(318, 150)
    ..quadraticBezierTo(312, 212, 257, 214)
    ..quadraticBezierTo(202, 212, 196, 150)
    ..close();
  c.drawPath(bowl, _f(_p.sky));
  c.drawOval(
    const Rect.fromLTWH(196, 140, 122, 22),
    _f(Kit.shade(_p.sky, 0.3)),
  );
  c.drawLine(const Offset(270, 146), const Offset(300, 96), _s(_wood, 7));
}

// 32. An open book with a big picture on one page.
void _pictureBook(Canvas c) {
  _stars(c, 32);
  _table(c, 210);
  final left = Path()
    ..moveTo(178, 72)
    ..quadraticBezierTo(120, 58, 58, 70)
    ..lineTo(58, 206)
    ..quadraticBezierTo(120, 196, 178, 210)
    ..close();
  final right = Path()
    ..moveTo(182, 72)
    ..quadraticBezierTo(240, 58, 302, 70)
    ..lineTo(302, 206)
    ..quadraticBezierTo(240, 196, 182, 210)
    ..close();
  c.drawPath(left, _f(_p.white));
  c.drawPath(right, _f(Kit.shade(_p.white, 0.06)));
  // The picture: hills and a moon.
  c.save();
  c.clipRect(const Rect.fromLTWH(74, 86, 90, 100));
  c.drawRect(const Rect.fromLTWH(74, 86, 90, 100), _f(_p.plum));
  c.drawCircle(const Offset(140, 108), 10, _f(_p.sun));
  c.drawOval(const Rect.fromLTWH(60, 150, 120, 70), _f(_p.leaf));
  c.restore();
  for (var i = 0; i < 6; i++) {
    c.drawLine(
      Offset(198, 96 + i * 16.0),
      Offset(i == 5 ? 250 : 286, 96 + i * 16.0),
      _s(_p.ring, 3),
    );
  }
}

// 33. A tidy desk with one book and one pencil.
void _tidyDesk(Canvas c) {
  _stars(c, 33);
  Kit.lamp(c, const Offset(290, 70), 60, color: _p.mist);
  _glow(c, const Offset(290, 84), 70);
  Kit.desk(c, const Offset(50, 150), 260, color: _wood);
  Kit.book(c, const Rect.fromLTWH(110, 122, 90, 28), _p.blue);
  Kit.pencil(c, const Offset(232, 146), const Offset(290, 140));
}

// 34. A fan of cards in mixed colors.
void _cardFan(Canvas c) {
  _stars(c, 34);
  final colors = [_p.sky, _p.coral, _p.leaf, _p.sun, _p.lavender];
  for (var i = 0; i < colors.length; i++) {
    c.save();
    c.translate(180, 220);
    c.rotate(-0.6 + i * 0.3);
    _card(c, const Rect.fromLTWH(-34, -170, 68, 104), colors[i]);
    c.restore();
  }
}

// 35. A target with most darts near the middle.
void _dartTarget(Canvas c) {
  _stars(c, 35);
  const center = Offset(180, 132);
  final rings = [_p.white, _p.blue, _p.white, _p.blue, _p.sun];
  for (var i = 0; i < rings.length; i++) {
    c.drawCircle(center, 96 - i * 19.0, _f(rings[i]));
  }
  final darts = [
    const Offset(6, -4),
    const Offset(-10, 8),
    const Offset(12, 12),
    const Offset(-4, -14),
    const Offset(58, -40),
  ];
  for (final d in darts) {
    final tip = center + d;
    c.drawLine(tip, tip.translate(30, -24), _s(_p.coral, 4));
    c.drawCircle(tip, 3, _f(_p.ink));
  }
}

// 36. A wall calendar with a sun on each Thursday.
void _wallCalendar(Canvas c) {
  const page = Rect.fromLTWH(70, 30, 220, 200);
  c.drawRRect(_rr(page, 10), _f(_p.white));
  c.drawRRect(
    _rr(Rect.fromLTWH(page.left, page.top, page.width, 34), 10),
    _f(_p.blue),
  );
  c.drawCircle(const Offset(180, 22), 6, _f(_p.ring));
  for (var row = 0; row < 4; row++) {
    for (var col = 0; col < 7; col++) {
      final at = Offset(92 + col * 29.0, 90 + row * 36.0);
      if (col == 4) {
        Kit.sun(c, at, 10);
      } else {
        c.drawRRect(
          _rr(Rect.fromCenter(center: at, width: 14, height: 9), 2),
          _f(_p.mist),
        );
      }
    }
  }
}

// 37. A small cup overflowing under a jug.
void _overflowingCup(Canvas c) {
  _stars(c, 37);
  _table(c, 214);
  // Jug, tipped to pour to the right.
  c.save();
  c.translate(140, 96);
  c.rotate(0.55);
  c.drawRRect(_rr(const Rect.fromLTWH(-40, -50, 80, 100), 14), _f(_p.sky));
  c.drawRect(const Rect.fromLTWH(-40, -50, 80, 12), _f(Kit.shade(_p.sky, 0.2)));
  c.drawPath(
    Path()
      ..moveTo(40, -50)
      ..lineTo(62, -60)
      ..lineTo(40, -34)
      ..close(),
    _f(_p.sky),
  );
  c.drawArc(
    const Rect.fromLTWH(-66, -30, 40, 56),
    1.6,
    3.1,
    false,
    _s(_p.sky, 9),
  );
  c.restore();
  // Pour.
  c.drawPath(
    Path()
      ..moveTo(198, 68)
      ..quadraticBezierTo(214, 90, 214, 170),
    _s(_p.paleSky, 7),
  );
  // Small cup, spilling over.
  c.drawOval(const Rect.fromLTWH(170, 204, 92, 14), _f(_p.paleSky));
  c.drawRRect(_rr(const Rect.fromLTWH(194, 168, 40, 44), 6), _f(_p.white));
  c.drawOval(const Rect.fromLTWH(194, 162, 40, 12), _f(_p.paleSky));
  c.drawLine(const Offset(196, 170), const Offset(188, 206), _s(_p.paleSky, 5));
  c.drawLine(const Offset(232, 170), const Offset(240, 206), _s(_p.paleSky, 5));
}

// 38. A row of small whiteboards on a ledge.
void _whiteboardLedge(Canvas c) {
  _stars(c, 38);
  c.drawRect(const Rect.fromLTWH(20, 186, 320, 12), _f(_wood));
  final marks = ['A', 'B', 'A', 'A', 'C'];
  for (var i = 0; i < 5; i++) {
    final r = Rect.fromLTWH(30 + i * 62.0, 112, 54, 74);
    c.drawRRect(_rr(r, 6), _f(_p.white));
    // A simple letter shape stands for each answer.
    final m = marks[i];
    final cx = r.center.dx, cy = r.center.dy;
    final pen = _s(i.isEven ? _p.blue : _p.coral, 4);
    if (m == 'A') {
      c.drawPath(
        Path()
          ..moveTo(cx - 12, cy + 16)
          ..lineTo(cx, cy - 16)
          ..lineTo(cx + 12, cy + 16)
          ..moveTo(cx - 7, cy + 4)
          ..lineTo(cx + 7, cy + 4),
        pen,
      );
    } else if (m == 'B') {
      c.drawLine(Offset(cx - 8, cy - 16), Offset(cx - 8, cy + 16), pen);
      c.drawArc(Rect.fromLTWH(cx - 14, cy - 16, 22, 16), -1.6, 3.2, false, pen);
      c.drawArc(Rect.fromLTWH(cx - 14, cy, 24, 16), -1.6, 3.2, false, pen);
    } else {
      c.drawArc(
        Rect.fromCenter(center: Offset(cx, cy), width: 26, height: 32),
        0.8,
        4.7,
        false,
        pen,
      );
    }
  }
}

// 39. A signpost with three arrows.
void _signpost(Canvas c) {
  _stars(c, 39);
  _moon(c, const Offset(60, 46), 16);
  Kit.hills(c, [_p.plumDeep, _p.plum], base: 170);
  c.drawRect(const Rect.fromLTWH(172, 60, 14, 170), _f(_wood));
  void arrow(double y, bool right, Color color) {
    final p = Path();
    if (right) {
      p
        ..moveTo(186, y)
        ..lineTo(276, y)
        ..lineTo(294, y + 14)
        ..lineTo(276, y + 28)
        ..lineTo(186, y + 28);
    } else {
      p
        ..moveTo(172, y)
        ..lineTo(82, y)
        ..lineTo(64, y + 14)
        ..lineTo(82, y + 28)
        ..lineTo(172, y + 28);
    }
    c.drawPath(p..close(), _f(color));
  }

  arrow(70, true, _p.sky);
  arrow(110, false, _p.coral);
  arrow(150, true, _p.leaf);
}

// 40. A ladder leaning on a wall with one rung glowing.
void _glowingRung(Canvas c) {
  c.drawRect(const Rect.fromLTWH(220, 0, 140, 230), _f(_p.mist));
  c.drawRect(const Rect.fromLTWH(0, 226, 360, 34), _f(_p.plumDeep));
  _stars(c, 40, count: 6, maxY: 100);
  final railA = [const Offset(110, 230), const Offset(220, 30)];
  final railB = [const Offset(150, 230), const Offset(254, 44)];
  for (var i = 1; i < 8; i++) {
    final t = i / 8;
    final a = Offset.lerp(railA[0], railA[1], t)!;
    final b = Offset.lerp(railB[0], railB[1], t)!;
    if (i == 4) {
      _glow(c, (a + b) / 2, 46, strength: 0.6);
      c.drawLine(a, b, _s(_p.sun, 7));
    } else {
      c.drawLine(a, b, _s(_woodDark, 6));
    }
  }
  c.drawLine(railA[0], railA[1], _s(_wood, 8));
  c.drawLine(railB[0], railB[1], _s(_wood, 8));
}

// 41. Two keys, one slightly different from the other.
void _twoKeys(Canvas c) {
  _stars(c, 41);
  _key(c, const Offset(100, 84), 130, _p.sun);
  _key(c, const Offset(100, 184), 130, _p.sun, teeth: 3);
}

// 42. A ticket sticking out of a small box.
void _ticketBox(Canvas c) {
  _stars(c, 42);
  _table(c, 206);
  c.save();
  c.translate(186, 110);
  c.rotate(-0.12);
  final t = _rr(const Rect.fromLTWH(-40, -50, 80, 70), 4);
  c.drawRRect(t, _f(_p.sun));
  c.drawCircle(const Offset(-40, -10), 8, _f(_p.plum));
  c.drawCircle(const Offset(40, -10), 8, _f(_p.plum));
  for (var i = 0; i < 3; i++) {
    c.drawLine(
      Offset(-22, -34 + i * 12.0),
      Offset(22, -34 + i * 12.0),
      _s(_p.sunShade, 3),
    );
  }
  c.restore();
  c.drawRRect(_rr(const Rect.fromLTWH(110, 128, 150, 80), 8), _f(_p.coral));
  c.drawRect(const Rect.fromLTWH(130, 128, 110, 10), _f(_p.coralShade));
}

// 43. A hinge on a half-open gate.
void _gateHinge(Canvas c) {
  _stars(c, 43);
  _moon(c, const Offset(300, 42), 16);
  c.drawRect(const Rect.fromLTWH(0, 214, 360, 46), _f(_p.plumDeep));
  c.drawRect(const Rect.fromLTWH(90, 70, 20, 150), _f(_woodDark));
  final gate = Path()
    ..moveTo(110, 90)
    ..lineTo(236, 110)
    ..lineTo(236, 204)
    ..lineTo(110, 214)
    ..close();
  c.drawPath(gate, _f(_wood));
  for (var i = 1; i < 4; i++) {
    final x = 110 + i * 31.5;
    c.drawLine(
      Offset(x, 94 + i * 5),
      Offset(x, 212 - i * 2.5),
      _s(_woodDark, 4),
    );
  }
  for (final y in [104.0, 186.0]) {
    c.drawRRect(_rr(Rect.fromLTWH(98, y, 34, 14), 4), _f(_p.ring));
    c.drawCircle(Offset(104, y + 7), 3, _f(_p.ink));
  }
}

// 44. A clipboard with a checklist and two ticks.
void _clipboardTicks(Canvas c) {
  _stars(c, 44);
  c.drawRRect(_rr(const Rect.fromLTWH(108, 30, 144, 206), 10), _f(_wood));
  c.drawRRect(_rr(const Rect.fromLTWH(120, 46, 120, 178), 4), _f(_p.white));
  c.drawRRect(_rr(const Rect.fromLTWH(150, 22, 60, 22), 6), _f(_p.ring));
  for (var i = 0; i < 4; i++) {
    final y = 78 + i * 36.0;
    c.drawRRect(
      _rr(Rect.fromLTWH(132, y - 9, 18, 18), 3),
      _s(_p.mutedInk, 2.5),
    );
    c.drawLine(Offset(160, y), Offset(226, y), _s(_p.ring, 3));
    if (i < 2) _tick(c, Offset(133, y - 1), 20, _p.leaf);
  }
}

// 45. Two notebooks side by side with sticky notes.
void _twoNotebooks(Canvas c) {
  _stars(c, 45);
  _table(c, 214);
  for (final x in [56.0, 192.0]) {
    c.drawRRect(_rr(Rect.fromLTWH(x, 78, 112, 136), 6), _f(_p.white));
    c.drawRect(Rect.fromLTWH(x, 78, 10, 136), _f(_p.blue));
    for (var i = 0; i < 6; i++) {
      c.drawLine(
        Offset(x + 22, 102 + i * 16.0),
        Offset(x + 98, 102 + i * 16.0),
        _s(_p.mist, 2.5),
      );
    }
  }
  c.drawRect(const Rect.fromLTWH(140, 120, 36, 36), _f(_p.sun));
  c.drawRect(const Rect.fromLTWH(274, 150, 36, 36), _f(_p.coral));
}

// 46. An hourglass with the sand halfway down.
void _hourglass(Canvas c) {
  _stars(c, 46);
  c.drawRRect(_rr(const Rect.fromLTWH(128, 34, 104, 14), 5), _f(_wood));
  c.drawRRect(_rr(const Rect.fromLTWH(128, 212, 104, 14), 5), _f(_wood));
  final glass = Path()
    ..moveTo(142, 48)
    ..lineTo(218, 48)
    ..quadraticBezierTo(218, 108, 186, 130)
    ..quadraticBezierTo(218, 152, 218, 212)
    ..lineTo(142, 212)
    ..quadraticBezierTo(142, 152, 174, 130)
    ..quadraticBezierTo(142, 108, 142, 48)
    ..close();
  c.drawPath(glass, _f(_p.white.withValues(alpha: 0.28)));
  c.save();
  c.clipPath(glass);
  c.drawRect(const Rect.fromLTWH(140, 90, 80, 40), _f(_p.sun));
  c.drawPath(
    Path()
      ..moveTo(142, 212)
      ..lineTo(180, 170)
      ..lineTo(218, 212)
      ..close(),
    _f(_p.sun),
  );
  c.restore();
  c.drawLine(const Offset(180, 130), const Offset(180, 172), _s(_p.sun, 2.5));
  c.drawLine(const Offset(132, 48), const Offset(132, 212), _s(_woodDark, 5));
  c.drawLine(const Offset(228, 48), const Offset(228, 212), _s(_woodDark, 5));
}

// 47. A cup of name sticks on a desk.
void _nameSticks(Canvas c) {
  _stars(c, 47);
  _table(c, 210);
  final colors = [_p.sun, _p.coral, _p.leaf, _p.sky, _p.lavender, _p.white];
  for (var i = 0; i < colors.length; i++) {
    final x = 150 + i * 12.0;
    final lean = (i - 2.5) * 6;
    c.drawLine(
      Offset(x, 200),
      Offset(x + lean, 64 + (i % 3) * 10.0),
      _s(colors[i], 8),
    );
  }
  c.drawRRect(_rr(const Rect.fromLTWH(132, 130, 96, 82), 10), _f(_p.blue));
  c.drawRect(
    const Rect.fromLTWH(132, 130, 96, 10),
    _f(Kit.shade(_p.blue, 0.2)),
  );
}

// 48. A page with a pencil note in the margin.
void _marginNote(Canvas c) {
  _stars(c, 48);
  c.drawRRect(_rr(const Rect.fromLTWH(70, 28, 220, 210), 6), _f(_p.white));
  c.drawLine(const Offset(220, 28), const Offset(220, 238), _s(_p.coral, 2));
  for (var i = 0; i < 9; i++) {
    c.drawLine(
      Offset(90, 54 + i * 20.0),
      Offset(i == 8 ? 160 : 206, 54 + i * 20.0),
      _s(_p.mist, 3),
    );
  }
  final note = Path()..moveTo(232, 94);
  for (var i = 0; i < 4; i++) {
    note.relativeQuadraticBezierTo(5, -8, 10, 0);
  }
  c.drawPath(note, _s(_p.mutedInk, 2.5));
  c.drawLine(
    const Offset(232, 112),
    const Offset(272, 112),
    _s(_p.mutedInk, 2.5),
  );
  Kit.pencil(c, const Offset(262, 150), const Offset(318, 210));
}

// 49. A finished model boat beside a box of parts.
void _modelBoat(Canvas c) {
  _stars(c, 49);
  _table(c, 206);
  final hull = Path()
    ..moveTo(52, 170)
    ..lineTo(186, 170)
    ..lineTo(166, 204)
    ..lineTo(72, 204)
    ..close();
  c.drawPath(hull, _f(_p.coral));
  c.drawLine(const Offset(118, 170), const Offset(118, 70), _s(_woodDark, 4));
  c.drawPath(
    Path()
      ..moveTo(122, 76)
      ..lineTo(172, 160)
      ..lineTo(122, 160)
      ..close(),
    _f(_p.white),
  );
  c.drawRRect(_rr(const Rect.fromLTWH(220, 150, 100, 56), 6), _f(_wood));
  c.drawRect(const Rect.fromLTWH(220, 150, 100, 8), _f(_woodDark));
  c.drawCircle(const Offset(246, 146), 7, _f(_p.sky));
  c.drawRect(const Rect.fromLTWH(262, 136, 30, 10), _f(_p.white));
  c.drawCircle(const Offset(304, 144), 6, _f(_p.sun));
}

// 50. A board with two short lines and a star.
void _twoLinesAndStar(Canvas c) {
  c.drawRRect(_rr(const Rect.fromLTWH(50, 40, 260, 160), 10), _f(_wood));
  c.drawRRect(_rr(const Rect.fromLTWH(62, 52, 236, 136), 6), _f(_p.plumDeep));
  _star(c, const Offset(100, 92), 16, _p.sun);
  _star(c, const Offset(100, 146), 16, _p.sky);
  c.drawLine(const Offset(130, 92), const Offset(260, 92), _s(_p.white, 5));
  c.drawLine(const Offset(130, 146), const Offset(230, 146), _s(_p.white, 5));
  c.drawRect(const Rect.fromLTWH(50, 200, 260, 10), _f(_woodDark));
}

// ------------------------------------------------------------- 51 to 75

// 51. A young tree tied to a support stake.
void _stakedTree(Canvas c) {
  _stars(c, 51, maxY: 90);
  _moon(c, const Offset(296, 44), 16);
  c.drawRect(const Rect.fromLTWH(0, 214, 360, 46), _f(_p.plumDeep));
  c.drawLine(const Offset(200, 214), const Offset(200, 74), _s(_wood, 7));
  final trunk = Path()
    ..moveTo(176, 214)
    ..quadraticBezierTo(170, 150, 184, 96);
  c.drawPath(trunk, _s(_woodDark, 8));
  for (final y in [120.0, 170.0]) {
    c.drawLine(Offset(178, y), Offset(200, y), _s(_p.sun, 3));
  }
  c.drawCircle(const Offset(184, 88), 34, _f(_p.leaf));
  c.drawCircle(const Offset(160, 104), 22, _f(Kit.shade(_p.leaf, 0.15)));
  c.drawCircle(const Offset(208, 104), 22, _f(Kit.shade(_p.leaf, 0.1)));
}

// 52. Stairs with one step a little taller.
void _tallStep(Canvas c) {
  _stars(c, 52);
  final heights = [30.0, 30.0, 30.0, 46.0, 30.0];
  var y = 230.0, x = 46.0;
  for (var i = 0; i < heights.length; i++) {
    y -= heights[i];
    final r = Rect.fromLTRB(x, y, 320, 230);
    c.drawRect(r, _f(i == 3 ? _p.sky : _p.mist));
    c.drawRect(
      Rect.fromLTWH(x, y, 320 - x, 5),
      _f(Kit.pale(i == 3 ? _p.sky : _p.mist, 0.25)),
    );
    x += 52;
  }
  c.drawRect(const Rect.fromLTWH(0, 230, 360, 30), _f(_p.plumDeep));
}

// 53. Two speech shapes facing each other.
void _facingSpeech(Canvas c) {
  _stars(c, 53);
  Kit.speech(
    c,
    const Rect.fromLTWH(40, 60, 140, 84),
    color: _p.sky,
    tailRight: false,
  );
  Kit.speech(
    c,
    const Rect.fromLTWH(186, 116, 140, 84),
    color: _p.lavender,
    tailRight: true,
  );
  for (var i = 0; i < 3; i++) {
    c.drawCircle(Offset(84 + i * 26.0, 102), 6, _f(_p.white));
    c.drawCircle(Offset(230 + i * 26.0, 158), 6, _f(_p.white));
  }
}

// 54. A spotlight on one block in a row of blocks.
void _spotlightBlock(Canvas c) {
  c.drawRect(const Rect.fromLTWH(0, 200, 360, 60), _f(_p.plumDeep));
  c.drawPath(
    Path()
      ..moveTo(170, 0)
      ..lineTo(192, 0)
      ..lineTo(232, 206)
      ..lineTo(132, 206)
      ..close(),
    _f(_lampGlow.withValues(alpha: 0.3)),
  );
  c.drawOval(
    const Rect.fromLTWH(124, 196, 116, 20),
    _f(_lampGlow.withValues(alpha: 0.4)),
  );
  for (var i = 0; i < 5; i++) {
    final lit = i == 2;
    final r = Rect.fromLTWH(34 + i * 62.0, 152, 48, 48);
    c.drawRRect(_rr(r, 6), _f(lit ? _p.sun : _p.mist));
    c.drawRect(
      Rect.fromLTWH(r.right - 10, r.top, 10, r.height),
      _f(Kit.shade(lit ? _p.sun : _p.mist, 0.15)),
    );
  }
}

// 55. A pencil eraser beside a corrected word.
void _eraser(Canvas c) {
  _stars(c, 55);
  c.drawRRect(_rr(const Rect.fromLTWH(46, 60, 220, 150), 6), _f(_p.white));
  c.drawLine(const Offset(70, 110), const Offset(160, 110), _s(_p.mutedInk, 4));
  c.drawLine(const Offset(70, 108), const Offset(160, 112), _s(_p.coral, 3));
  c.drawLine(const Offset(80, 150), const Offset(170, 150), _s(_p.blue, 4));
  _tick(c, const Offset(186, 148), 26, _p.leaf);
  c.save();
  c.translate(296, 178);
  c.rotate(-0.4);
  c.drawRRect(_rr(const Rect.fromLTWH(-34, -18, 68, 36), 8), _f(_p.salmon));
  c.drawRect(const Rect.fromLTWH(10, -18, 24, 36), _f(_p.sky));
  c.restore();
}

// 56. A picture frame with blank lines inside.
void _frameLines(Canvas c) {
  _stars(c, 56);
  c.drawRRect(_rr(const Rect.fromLTWH(70, 40, 220, 170), 6), _f(_wood));
  c.drawRect(const Rect.fromLTWH(90, 60, 180, 130), _f(_p.white));
  for (var i = 0; i < 3; i++) {
    final y = 96 + i * 34.0;
    c.drawLine(Offset(108, y), Offset(132, y), _s(_p.blue, 4));
    c.drawLine(Offset(140, y), Offset(196, y), _s(_p.mist, 3));
    c.drawLine(Offset(204, y), Offset(250, y), _s(_p.blue, 4));
  }
}

// 57. Four quilt squares in four colors.
void _quilt(Canvas c) {
  _stars(c, 57);
  final colors = [_p.sky, _p.coral, _p.leaf, _p.sun];
  for (var i = 0; i < 4; i++) {
    final r = Rect.fromLTWH(96 + (i % 2) * 86.0, 44 + (i ~/ 2) * 86.0, 82, 82);
    c.drawRRect(_rr(r, 4), _f(colors[i]));
    c.drawRRect(_rr(r.deflate(8), 3), _s(_p.white.withValues(alpha: 0.6), 2));
    c.drawCircle(r.center, 10, _f(Kit.shade(colors[i], 0.2)));
  }
}

// 58. Three running lanes, each shorter than the last.
void _lanes(Canvas c) {
  _stars(c, 58, maxY: 70);
  c.drawRect(const Rect.fromLTWH(0, 96, 360, 140), _f(_p.coralShade));
  final lengths = [300.0, 220.0, 140.0];
  for (var i = 0; i < 3; i++) {
    final y = 110 + i * 42.0;
    c.drawLine(
      Offset(30, y + 36),
      Offset(340, y + 36),
      _s(_p.white.withValues(alpha: 0.7), 2),
    );
    c.drawRRect(
      _rr(Rect.fromLTWH(30, y + 10, lengths[i], 16), 8),
      _f(_p.sun.withValues(alpha: 0.85)),
    );
    c.drawLine(
      Offset(30 + lengths[i], y + 4),
      Offset(30 + lengths[i], y + 32),
      _s(_p.white, 4),
    );
  }
}

// 59. An open toolbox beside a half-built birdhouse.
void _toolbox(Canvas c) {
  _stars(c, 59);
  _table(c, 206);
  c.drawRRect(_rr(const Rect.fromLTWH(40, 150, 130, 58), 6), _f(_p.coral));
  c.drawLine(const Offset(70, 150), const Offset(80, 122), _s(_p.ring, 5));
  c.drawLine(const Offset(140, 150), const Offset(130, 122), _s(_p.ring, 5));
  c.drawLine(const Offset(80, 122), const Offset(130, 122), _s(_p.ring, 5));
  c.drawLine(const Offset(70, 150), const Offset(120, 118), _s(_p.mutedInk, 6));
  c.drawRect(const Rect.fromLTWH(112, 108, 22, 14), _f(_p.mutedInk));
  // Birdhouse, roof half on.
  c.drawRect(const Rect.fromLTWH(220, 120, 90, 86), _f(_wood));
  c.drawCircle(const Offset(265, 154), 13, _f(_woodDark));
  c.drawPath(
    Path()
      ..moveTo(210, 124)
      ..lineTo(265, 80)
      ..lineTo(270, 86)
      ..lineTo(218, 130)
      ..close(),
    _f(_p.sky),
  );
}

// 60. A calm lake with a small boat.
void _calmLake(Canvas c) {
  _stars(c, 60, maxY: 80);
  _moon(c, const Offset(270, 52), 20);
  Kit.hills(c, [_p.plumDeep], base: 110);
  c.drawRect(const Rect.fromLTWH(0, 150, 360, 110), _f(_p.blue));
  c.drawRect(
    const Rect.fromLTWH(262, 160, 16, 70),
    _f(_p.sun.withValues(alpha: 0.3)),
  );
  for (final y in [176.0, 204.0, 232.0]) {
    c.drawLine(Offset(40, y), Offset(120, y), _s(_p.sky, 2));
  }
  final hull = Path()
    ..moveTo(118, 176)
    ..lineTo(196, 176)
    ..lineTo(182, 194)
    ..lineTo(132, 194)
    ..close();
  c.drawPath(hull, _f(_p.coral));
  c.drawLine(const Offset(156, 176), const Offset(156, 120), _s(_woodDark, 3));
  c.drawPath(
    Path()
      ..moveTo(159, 124)
      ..lineTo(190, 170)
      ..lineTo(159, 170)
      ..close(),
    _f(_p.white),
  );
}

// 61. A map torn into two halves.
void _tornMap(Canvas c) {
  _stars(c, 61);
  void half(double dx, bool left) {
    final p = Path();
    if (left) {
      p
        ..moveTo(40 + dx, 50)
        ..lineTo(176 + dx, 50)
        ..lineTo(168 + dx, 90)
        ..lineTo(180 + dx, 130)
        ..lineTo(166 + dx, 170)
        ..lineTo(178 + dx, 210)
        ..lineTo(40 + dx, 210);
    } else {
      p
        ..moveTo(184 + dx, 50)
        ..lineTo(320 + dx, 50)
        ..lineTo(320 + dx, 210)
        ..lineTo(186 + dx, 210)
        ..lineTo(174 + dx, 170)
        ..lineTo(188 + dx, 130)
        ..lineTo(176 + dx, 90);
    }
    c.drawPath(p..close(), _f(_p.peach));
  }

  half(-10, true);
  half(10, false);
  c.drawPath(
    Path()
      ..moveTo(60, 180)
      ..quadraticBezierTo(140, 120, 160, 150)
      ..moveTo(200, 150)
      ..quadraticBezierTo(260, 90, 300, 80),
    _s(_p.coralShade, 3),
  );
  c.drawCircle(const Offset(300, 80), 7, _f(_p.coral));
  c.drawOval(const Rect.fromLTWH(70, 70, 60, 34), _f(_p.leaf));
  c.drawOval(const Rect.fromLTWH(230, 160, 60, 30), _f(_p.leaf));
}

// 62. A bridge between two islands.
void _islandBridge(Canvas c) {
  _stars(c, 62, maxY: 80);
  _moon(c, const Offset(180, 40), 16);
  c.drawRect(const Rect.fromLTWH(0, 150, 360, 110), _f(_p.blue));
  c.drawOval(const Rect.fromLTWH(-20, 140, 140, 60), _f(_p.leaf));
  c.drawOval(const Rect.fromLTWH(240, 140, 140, 60), _f(_p.leaf));
  Kit.bridge(c, const Rect.fromLTWH(90, 112, 180, 46), _wood);
}

// 63. Two gears turning together.
void _gears(Canvas c) {
  _stars(c, 63);
  void gear(Offset at, double r, int teeth, Color color, double turn) {
    for (var i = 0; i < teeth; i++) {
      final a = turn + i * 2 * math.pi / teeth;
      c.save();
      c.translate(at.dx, at.dy);
      c.rotate(a);
      c.drawRRect(
        _rr(Rect.fromLTWH(-r * 0.14, -r * 1.2, r * 0.28, r * 0.4), 3),
        _f(color),
      );
      c.restore();
    }
    c.drawCircle(at, r, _f(color));
    c.drawCircle(at, r * 0.32, _f(Kit.shade(color, 0.4)));
  }

  gear(const Offset(140, 140), 58, 10, _p.sky, 0);
  gear(const Offset(246, 104), 36, 8, _p.sun, 0.2);
}

// 64. An open book resting on a stack of books.
void _bookOnStack(Canvas c) {
  _stars(c, 64);
  _table(c, 222);
  final colors = [_p.coral, _p.blue, _p.leaf];
  for (var i = 0; i < 3; i++) {
    Kit.book(
      c,
      Rect.fromLTWH(96 + i * 6.0, 196 - i * 26.0, 170 - i * 10.0, 26),
      colors[i],
    );
  }
  final open = Path()
    ..moveTo(110, 144)
    ..quadraticBezierTo(150, 120, 184, 134)
    ..quadraticBezierTo(218, 120, 258, 144)
    ..lineTo(258, 150)
    ..lineTo(110, 150)
    ..close();
  c.drawPath(open, _f(_p.white));
  c.drawLine(const Offset(184, 134), const Offset(184, 150), _s(_p.ring, 2));
}

// 65. Four chairs around a round table.
void _roundTable(Canvas c) {
  _stars(c, 65);
  Kit.lamp(c, const Offset(180, 40), 50, color: _p.mist);
  _glow(c, const Offset(180, 140), 110, strength: 0.25);
  for (final a in [0.0, math.pi / 2, math.pi, 3 * math.pi / 2]) {
    final at =
        const Offset(180, 150) + Offset(math.cos(a) * 92, math.sin(a) * 62);
    c.drawRRect(
      _rr(Rect.fromCenter(center: at, width: 44, height: 34), 8),
      _f(_p.coral),
    );
  }
  c.drawOval(const Rect.fromLTWH(108, 110, 144, 80), _f(_wood));
  c.drawOval(const Rect.fromLTWH(108, 104, 144, 80), _f(Kit.pale(_wood, 0.15)));
}

// 66. A bicycle with training wheels.
void _trainingWheels(Canvas c) {
  _stars(c, 66);
  c.drawRect(const Rect.fromLTWH(0, 214, 360, 46), _f(_p.plumDeep));
  final tire = _s(_p.ink, 8);
  c.drawCircle(const Offset(100, 176), 38, tire);
  c.drawCircle(const Offset(250, 176), 38, tire);
  c.drawCircle(const Offset(100, 176), 38, _s(_p.ring, 2));
  c.drawCircle(const Offset(250, 176), 38, _s(_p.ring, 2));
  final frame = _s(_p.coral, 7);
  c.drawPath(
    Path()
      ..moveTo(100, 176)
      ..lineTo(160, 176)
      ..lineTo(230, 124)
      ..lineTo(140, 124)
      ..close()
      ..moveTo(160, 176)
      ..lineTo(132, 108)
      ..moveTo(230, 124)
      ..lineTo(250, 176)
      ..moveTo(230, 124)
      ..lineTo(222, 96),
    frame,
  );
  c.drawRRect(_rr(const Rect.fromLTWH(116, 100, 34, 10), 5), _f(_p.ink));
  c.drawLine(const Offset(210, 96), const Offset(236, 96), _s(_p.ink, 6));
  // Training wheels.
  c.drawLine(const Offset(100, 176), const Offset(70, 200), _s(_p.ring, 4));
  c.drawCircle(const Offset(70, 200), 13, _f(_p.sun));
  c.drawCircle(const Offset(70, 200), 5, _f(_p.ink));
}

// 67. Five keys on a ring.
void _keyRing(Canvas c) {
  _stars(c, 67);
  const center = Offset(180, 80);
  c.drawCircle(center, 30, _s(_p.ring, 5));
  final colors = [_p.sun, _p.sky, _p.coral, _p.leaf, _p.lavender];
  for (var i = 0; i < 5; i++) {
    final a = math.pi / 2 + (i - 2) * 0.38;
    c.save();
    c.translate(center.dx + math.cos(a) * 30, center.dy + math.sin(a) * 30);
    c.rotate(a);
    _key(c, Offset.zero, 110, colors[i]);
    c.restore();
  }
}

// 68. A round path of three stones around a pencil.
void _stoneCircle(Canvas c) {
  _stars(c, 68);
  c.drawOval(const Rect.fromLTWH(70, 64, 220, 150), _s(_p.mist, 14));
  final stones = [
    const Offset(180, 66),
    const Offset(286, 168),
    const Offset(74, 168),
  ];
  final colors = [_p.sky, _p.coral, _p.leaf];
  for (var i = 0; i < 3; i++) {
    c.drawOval(
      Rect.fromCenter(center: stones[i], width: 56, height: 32),
      _f(colors[i]),
    );
  }
  for (final a in [0.6, 2.7, 4.8]) {
    final at =
        const Offset(180, 139) + Offset(math.cos(a) * 112, math.sin(a) * 77);
    c.drawCircle(at, 6, _f(_p.white));
  }
  Kit.pencil(c, const Offset(158, 164), const Offset(206, 110));
}

// 69. A ruler and pencil over a drawn plan.
void _plan(Canvas c) {
  _stars(c, 69);
  c.drawRRect(_rr(const Rect.fromLTWH(46, 40, 268, 186), 6), _f(_p.paleSky));
  final line = _s(_p.blue, 3);
  c.drawRect(const Rect.fromLTWH(80, 70, 120, 90), line);
  c.drawRect(const Rect.fromLTWH(200, 110, 70, 50), line);
  c.drawLine(const Offset(140, 70), const Offset(140, 160), line);
  c.save();
  c.translate(180, 196);
  c.rotate(-0.12);
  c.drawRRect(_rr(const Rect.fromLTWH(-130, -14, 260, 28), 4), _f(_p.sun));
  for (var i = 0; i < 16; i++) {
    c.drawLine(
      Offset(-120 + i * 16.0, -14),
      Offset(-120 + i * 16.0, i.isEven ? -2 : -7),
      _s(_p.sunShade, 2),
    );
  }
  c.restore();
  Kit.pencil(c, const Offset(270, 160), const Offset(320, 80));
}

// 70. Three branches growing from one stem.
void _threeBranches(Canvas c) {
  _stars(c, 70);
  c.drawRect(const Rect.fromLTWH(0, 222, 360, 38), _f(_p.plumDeep));
  final stem = _s(_woodDark, 9);
  c.drawLine(const Offset(180, 222), const Offset(180, 140), stem);
  final ends = [
    const Offset(100, 70),
    const Offset(180, 50),
    const Offset(262, 70),
  ];
  for (final e in ends) {
    c.drawLine(const Offset(180, 140), e, _s(_wood, 6));
    c.drawCircle(e, 24, _f(_p.leaf));
  }
  c.drawCircle(const Offset(100, 70), 8, _f(_p.sun));
  c.drawCircle(const Offset(180, 50), 8, _f(_p.coral));
  c.drawCircle(const Offset(262, 70), 8, _f(_p.sky));
}

// 71. Three sheets of paper fanned out, the last one blank.
void _paperFan(Canvas c) {
  _stars(c, 71);
  for (var i = 0; i < 3; i++) {
    c.save();
    c.translate(120 + i * 60.0, 140);
    c.rotate(-0.18 + i * 0.18);
    final r = const Rect.fromLTWH(-56, -80, 112, 150);
    c.drawRRect(_rr(r, 4), _f(_p.white));
    if (i < 2) {
      for (var l = 0; l < 6; l++) {
        c.drawLine(
          Offset(-40, -56 + l * 20.0),
          Offset(l == 5 ? 0 : 40, -56 + l * 20.0),
          _s(i == 0 ? _p.blue : _p.ring, 3),
        );
      }
    }
    c.restore();
  }
}

// 72. An open window with a breeze lifting a page.
void _breezeWindow(Canvas c) {
  c.drawRRect(_rr(const Rect.fromLTWH(40, 30, 150, 170), 6), _f(_p.white));
  c.drawRRect(_rr(const Rect.fromLTWH(52, 42, 126, 146), 3), _f(_p.plumDeep));
  c.save();
  c.clipRect(const Rect.fromLTWH(52, 42, 126, 146));
  _stars(c, 72, maxY: 140, count: 6);
  _moon(c, const Offset(140, 76), 14);
  c.restore();
  for (var i = 0; i < 3; i++) {
    final y = 90 + i * 28.0;
    c.drawPath(
      Path()
        ..moveTo(196, y)
        ..quadraticBezierTo(226, y - 12, 256, y),
      _s(_p.sky, 3),
    );
  }
  _table(c, 214);
  c.save();
  c.translate(290, 186);
  c.rotate(-0.5);
  c.drawRRect(_rr(const Rect.fromLTWH(-40, -50, 80, 100), 4), _f(_p.white));
  for (var l = 0; l < 4; l++) {
    c.drawLine(
      Offset(-26, -30 + l * 18.0),
      Offset(26, -30 + l * 18.0),
      _s(_p.ring, 3),
    );
  }
  c.restore();
}

// 73. Two pairs of glasses on an open book.
void _twoGlasses(Canvas c) {
  _stars(c, 73);
  _table(c, 214);
  final open = Path()
    ..moveTo(40, 120)
    ..quadraticBezierTo(110, 96, 180, 116)
    ..quadraticBezierTo(250, 96, 320, 120)
    ..lineTo(320, 214)
    ..lineTo(40, 214)
    ..close();
  c.drawPath(open, _f(_p.white));
  c.drawLine(const Offset(180, 116), const Offset(180, 214), _s(_p.ring, 2));
  void glasses(Offset at, Color color) {
    c.drawCircle(at, 20, _s(color, 5));
    c.drawCircle(at.translate(54, 0), 20, _s(color, 5));
    c.drawLine(at.translate(20, 0), at.translate(34, 0), _s(color, 4));
  }

  glasses(const Offset(86, 156), _p.coral);
  glasses(const Offset(222, 172), _p.blue);
}

// 74. A shelf with a pen, a ruler and a rolled map.
void _shelf(Canvas c) {
  _stars(c, 74);
  c.drawRect(const Rect.fromLTWH(30, 170, 300, 12), _f(_wood));
  c.drawRect(const Rect.fromLTWH(30, 182, 300, 6), _f(_woodDark));
  c.drawLine(const Offset(70, 168), const Offset(80, 96), _s(_p.blue, 9));
  c.drawRRect(_rr(const Rect.fromLTWH(118, 80, 24, 90), 3), _f(_p.sun));
  for (var i = 0; i < 8; i++) {
    c.drawLine(
      Offset(118, 88 + i * 10.0),
      Offset(i.isEven ? 130 : 126, 88 + i * 10.0),
      _s(_p.sunShade, 2),
    );
  }
  c.drawRRect(_rr(const Rect.fromLTWH(180, 140, 130, 30), 15), _f(_p.peach));
  c.drawCircle(const Offset(195, 155), 15, _f(Kit.shade(_p.peach, 0.2)));
  c.drawCircle(const Offset(195, 155), 6, _f(_p.peach));
}

// 75. A pencil resting on an open book.
void _pencilOnBook(Canvas c) {
  _stars(c, 75);
  Kit.lamp(c, const Offset(300, 50), 50, color: _p.mist);
  _glow(c, const Offset(250, 150), 120, strength: 0.25);
  _table(c, 214);
  final open = Path()
    ..moveTo(60, 120)
    ..quadraticBezierTo(120, 100, 180, 118)
    ..quadraticBezierTo(240, 100, 300, 120)
    ..lineTo(300, 214)
    ..lineTo(60, 214)
    ..close();
  c.drawPath(open, _f(_p.white));
  for (var i = 0; i < 4; i++) {
    c.drawLine(
      Offset(80, 140 + i * 16.0),
      Offset(162, 140 + i * 16.0),
      _s(_p.ring, 2.5),
    );
    c.drawLine(
      Offset(198, 140 + i * 16.0),
      Offset(280, 140 + i * 16.0),
      _s(_p.ring, 2.5),
    );
  }
  Kit.pencil(c, const Offset(110, 196), const Offset(260, 170));
}

// ------------------------------------------------------------- 76 to 100

// 76. An old letter with a wax seal.
void _sealedLetter(Canvas c) {
  _stars(c, 76);
  const r = Rect.fromLTWH(70, 60, 220, 140);
  c.drawRRect(_rr(r, 4), _f(_p.peach));
  c.drawPath(
    Path()
      ..moveTo(r.left, r.top)
      ..lineTo(r.center.dx, r.center.dy + 6)
      ..lineTo(r.right, r.top),
    _s(Kit.shade(_p.peach, 0.2), 3),
  );
  c.drawCircle(r.center.translate(0, 6), 20, _f(_p.coralShade));
  c.drawCircle(
    r.center.translate(0, 6),
    12,
    _s(Kit.shade(_p.coralShade, 0.25), 3),
  );
}

// 77. Two windows looking out at the same tree.
void _twoWindows(Canvas c) {
  c.drawRect(const Rect.fromLTWH(0, 0, 360, 260), _f(_p.mist));
  for (final x in [40.0, 200.0]) {
    final r = Rect.fromLTWH(x, 50, 120, 150);
    c.drawRRect(_rr(r, 6), _f(_p.white));
    final inner = r.deflate(10);
    c.drawRect(inner, _f(_p.plumDeep));
    c.save();
    c.clipRect(inner);
    c.drawCircle(Offset(180, 130), 4, _f(_p.white));
    c.drawLine(
      const Offset(180, 260),
      const Offset(180, 140),
      _s(_woodDark, 12),
    );
    c.drawCircle(const Offset(180, 120), 56, _f(_p.leaf));
    c.drawCircle(const Offset(150, 140), 30, _f(Kit.shade(_p.leaf, 0.15)));
    c.restore();
    c.drawLine(inner.topCenter, inner.bottomCenter, _s(_p.white, 5));
  }
}

// 78. Six building blocks stacked in a pyramid.
void _blockPyramid(Canvas c) {
  _stars(c, 78);
  c.drawRect(const Rect.fromLTWH(0, 216, 360, 44), _f(_p.plumDeep));
  final colors = [_p.sky, _p.coral, _p.leaf, _p.sun, _p.lavender, _p.peach];
  var n = 0;
  for (var row = 0; row < 3; row++) {
    final count = 3 - row;
    for (var i = 0; i < count; i++) {
      final x = 180 - count * 30 + i * 60.0 + 2;
      final r = Rect.fromLTWH(x, 160 - row * 58.0, 56, 56);
      c.drawRRect(_rr(r, 6), _f(colors[n]));
      c.drawRect(
        Rect.fromLTWH(r.right - 10, r.top, 10, r.height),
        _f(Kit.shade(colors[n], 0.15)),
      );
      n++;
    }
  }
}

// 79. A path leading up a hill to a lamp post.
void _hillLamp(Canvas c) {
  _stars(c, 79, maxY: 90);
  final hill = Path()
    ..moveTo(0, 230)
    ..quadraticBezierTo(180, 70, 360, 230)
    ..lineTo(360, 260)
    ..lineTo(0, 260)
    ..close();
  c.drawPath(hill, _f(_p.plum));
  Kit.path(
    c,
    Path()
      ..moveTo(120, 260)
      ..quadraticBezierTo(220, 200, 176, 150),
    color: _p.mist,
    width: 14,
  );
  _glow(c, const Offset(186, 70), 60, strength: 0.6);
  c.drawLine(const Offset(186, 150), const Offset(186, 78), _s(_p.ink, 5));
  c.drawRRect(_rr(const Rect.fromLTWH(174, 60, 24, 24), 4), _f(_p.sun));
  c.drawPath(
    Path()
      ..moveTo(170, 60)
      ..lineTo(186, 48)
      ..lineTo(202, 60)
      ..close(),
    _f(_p.ink),
  );
}

// 80. A stack of old papers tied with string.
void _tiedPapers(Canvas c) {
  _stars(c, 80);
  _table(c, 214);
  for (var i = 0; i < 6; i++) {
    c.drawRect(
      Rect.fromLTWH(86 + (i % 2) * 6.0, 190 - i * 14.0, 190, 14),
      _f(Kit.shade(_p.peach, i * 0.03)),
    );
  }
  c.drawLine(
    const Offset(184, 110),
    const Offset(184, 204),
    _s(_p.coralShade, 4),
  );
  c.drawLine(
    const Offset(86, 150),
    const Offset(282, 150),
    _s(_p.coralShade, 4),
  );
  c.drawOval(const Rect.fromLTWH(166, 98, 18, 14), _s(_p.coralShade, 3));
  c.drawOval(const Rect.fromLTWH(184, 98, 18, 14), _s(_p.coralShade, 3));
}

// 81. A quill pen beside a rolled scroll.
void _quillScroll(Canvas c) {
  _stars(c, 81);
  _table(c, 214);
  c.drawRRect(_rr(const Rect.fromLTWH(60, 160, 170, 44), 22), _f(_p.peach));
  c.drawCircle(const Offset(82, 182), 22, _f(Kit.shade(_p.peach, 0.15)));
  c.drawCircle(const Offset(82, 182), 9, _f(_p.peach));
  c.drawRect(const Rect.fromLTWH(140, 160, 10, 44), _f(_p.coral));
  final feather = Path()
    ..moveTo(260, 210)
    ..quadraticBezierTo(240, 120, 300, 50)
    ..quadraticBezierTo(320, 130, 260, 210)
    ..close();
  c.drawPath(feather, _f(_p.white));
  c.drawLine(const Offset(260, 214), const Offset(298, 60), _s(_p.ring, 2.5));
}

// 82. An old lantern on a sill at night.
void _sillLantern(Canvas c) {
  c.drawRect(const Rect.fromLTWH(0, 0, 360, 260), _f(_p.plum));
  c.drawRRect(_rr(const Rect.fromLTWH(60, 24, 240, 170), 6), _f(_p.plumDeep));
  c.save();
  c.clipRect(const Rect.fromLTWH(60, 24, 240, 170));
  _stars(c, 82, maxY: 160);
  _moon(c, const Offset(250, 70), 20);
  c.restore();
  c.drawLine(const Offset(180, 24), const Offset(180, 194), _s(_p.mist, 6));
  c.drawRect(const Rect.fromLTWH(40, 194, 280, 16), _f(_wood));
  _glow(c, const Offset(130, 160), 70, strength: 0.6);
  c.drawRRect(_rr(const Rect.fromLTWH(110, 140, 40, 54), 6), _f(_p.sun));
  c.drawRect(const Rect.fromLTWH(106, 134, 48, 8), _f(_p.ink));
  c.drawRect(const Rect.fromLTWH(106, 190, 48, 6), _f(_p.ink));
  c.drawArc(
    const Rect.fromLTWH(118, 118, 24, 24),
    math.pi,
    math.pi,
    false,
    _s(_p.ink, 3),
  );
}

// 83. A balance with two equal weights.
void _balance(Canvas c) {
  _stars(c, 83);
  c.drawLine(const Offset(180, 210), const Offset(180, 70), _s(_p.ring, 7));
  c.drawRRect(_rr(const Rect.fromLTWH(140, 204, 80, 14), 6), _f(_p.ring));
  c.drawLine(const Offset(80, 78), const Offset(280, 78), _s(_p.ring, 6));
  c.drawCircle(const Offset(180, 70), 8, _f(_p.sun));
  for (final x in [80.0, 280.0]) {
    c.drawLine(Offset(x, 78), Offset(x - 30, 140), _s(_p.mutedInk, 2));
    c.drawLine(Offset(x, 78), Offset(x + 30, 140), _s(_p.mutedInk, 2));
    c.drawArc(Rect.fromLTWH(x - 40, 120, 80, 40), 0, math.pi, true, _f(_p.sun));
    c.drawRRect(_rr(Rect.fromLTWH(x - 16, 112, 32, 26), 4), _f(_p.sky));
  }
}

// 84. A row of dominoes with one falling.
void _dominoes(Canvas c) {
  _stars(c, 84);
  c.drawRect(const Rect.fromLTWH(0, 200, 360, 60), _f(_p.plumDeep));
  for (var i = 0; i < 6; i++) {
    c.save();
    c.translate(60 + i * 46.0, 200);
    if (i == 0) c.rotate(0.6);
    c.drawRRect(_rr(const Rect.fromLTWH(-12, -78, 24, 78), 4), _f(_p.white));
    c.drawCircle(const Offset(0, -58), 4, _f(_p.ink));
    c.drawCircle(const Offset(0, -22), 4, _f(_p.ink));
    c.restore();
  }
}

// 85. A compass lying on a map.
void _compassMap(Canvas c) {
  _stars(c, 85);
  Kit.map(c, const Rect.fromLTWH(40, 40, 280, 190));
  c.drawCircle(const Offset(210, 140), 54, _f(_p.ring));
  c.drawCircle(const Offset(210, 140), 46, _f(_p.white));
  c.drawPath(
    Path()
      ..moveTo(210, 100)
      ..lineTo(220, 140)
      ..lineTo(200, 140)
      ..close(),
    _f(_p.coral),
  );
  c.drawPath(
    Path()
      ..moveTo(210, 180)
      ..lineTo(220, 140)
      ..lineTo(200, 140)
      ..close(),
    _f(_p.mutedInk),
  );
  c.drawCircle(const Offset(210, 140), 5, _f(_p.ink));
}

// 86. A three-legged stool.
void _stool(Canvas c) {
  _stars(c, 86);
  c.drawRect(const Rect.fromLTWH(0, 222, 360, 38), _f(_p.plumDeep));
  final leg = _s(_woodDark, 10);
  c.drawLine(const Offset(150, 120), const Offset(110, 222), leg);
  c.drawLine(const Offset(210, 120), const Offset(250, 222), leg);
  c.drawLine(const Offset(180, 124), const Offset(180, 228), _s(_wood, 10));
  c.drawLine(const Offset(130, 180), const Offset(230, 180), _s(_wood, 5));
  c.drawOval(const Rect.fromLTWH(110, 100, 140, 34), _f(_wood));
  c.drawOval(const Rect.fromLTWH(110, 94, 140, 34), _f(Kit.pale(_wood, 0.15)));
}

// 87. A globe on a stand beside a book.
void _globe(Canvas c) {
  _stars(c, 87);
  _table(c, 214);
  c.drawArc(
    const Rect.fromLTWH(98, 50, 140, 140),
    -2.2,
    3.6,
    false,
    _s(_p.ring, 5),
  );
  c.drawCircle(const Offset(168, 120), 60, _f(_p.blue));
  c.save();
  c.clipPath(
    Path()
      ..addOval(Rect.fromCircle(center: const Offset(168, 120), radius: 60)),
  );
  c.drawOval(const Rect.fromLTWH(120, 80, 50, 40), _f(_p.leaf));
  c.drawOval(const Rect.fromLTWH(170, 120, 60, 36), _f(_p.leaf));
  c.drawOval(const Rect.fromLTWH(140, 150, 30, 20), _f(_p.leaf));
  c.restore();
  c.drawLine(const Offset(168, 180), const Offset(168, 204), _s(_p.ring, 6));
  c.drawRRect(_rr(const Rect.fromLTWH(140, 202, 56, 12), 5), _f(_p.ring));
  Kit.book(c, const Rect.fromLTWH(232, 178, 92, 36), _p.coral);
}

// 88. A seedling beside a young tree.
void _seedlingAndTree(Canvas c) {
  _stars(c, 88, maxY: 80);
  _moon(c, const Offset(60, 44), 14);
  c.drawRect(const Rect.fromLTWH(0, 214, 360, 46), _f(_p.plumDeep));
  _sproutAt(c, const Offset(110, 214), 40, _p.leaf);
  c.drawLine(const Offset(240, 214), const Offset(240, 120), _s(_woodDark, 8));
  c.drawCircle(const Offset(240, 104), 44, _f(_p.leaf));
  c.drawCircle(const Offset(214, 124), 26, _f(Kit.shade(_p.leaf, 0.15)));
}

// 89. Three cups in three colors.
void _threeCups(Canvas c) {
  _stars(c, 89);
  _table(c, 196);
  final colors = [_p.sky, _p.coral, _p.sun];
  for (var i = 0; i < 3; i++) {
    final x = 60 + i * 90.0;
    final cup = Path()
      ..moveTo(x, 110)
      ..lineTo(x + 66, 110)
      ..lineTo(x + 58, 196)
      ..lineTo(x + 8, 196)
      ..close();
    c.drawPath(cup, _f(colors[i]));
    c.drawOval(Rect.fromLTWH(x, 104, 66, 14), _f(Kit.shade(colors[i], 0.25)));
    c.drawArc(
      Rect.fromLTWH(x + 56, 126, 26, 36),
      -1.4,
      2.8,
      false,
      _s(colors[i], 6),
    );
  }
}

// 90. A bar chart made of growing plants.
void _plantChart(Canvas c) {
  _stars(c, 90);
  c.drawLine(const Offset(50, 30), const Offset(50, 214), _s(_p.ring, 3));
  c.drawLine(const Offset(50, 214), const Offset(330, 214), _s(_p.ring, 3));
  for (var i = 0; i < 4; i++) {
    final x = 92 + i * 64.0;
    final h = 46.0 + i * 40;
    c.drawRRect(_rr(Rect.fromLTWH(x - 18, 196, 36, 18), 4), _f(_p.coral));
    _sproutAt(c, Offset(x, 196), h, _p.leaf);
  }
}

// 91. A key beside a small chest.
void _keyAndChest(Canvas c) {
  _stars(c, 91);
  _table(c, 210);
  c.drawRRect(_rr(const Rect.fromLTWH(70, 120, 150, 90), 8), _f(_wood));
  c.drawRRect(
    _rr(const Rect.fromLTWH(70, 100, 150, 40), 12),
    _f(Kit.pale(_wood, 0.12)),
  );
  c.drawRect(const Rect.fromLTWH(70, 134, 150, 8), _f(_woodDark));
  c.drawRRect(_rr(const Rect.fromLTWH(134, 128, 22, 28), 4), _f(_p.sun));
  c.drawCircle(const Offset(145, 140), 4, _f(_p.ink));
  _key(c, const Offset(250, 190), 70, _p.sun);
}

// 92. A sprout breaking through the soil.
void _sprout(Canvas c) {
  _stars(c, 92, maxY: 90);
  _moon(c, const Offset(290, 46), 16);
  c.drawRect(const Rect.fromLTWH(0, 170, 360, 90), _f(_woodDark));
  for (var i = 0; i < 14; i++) {
    c.drawCircle(Offset(20 + i * 25.0, 196 + (i % 3) * 18.0), 3, _f(_wood));
  }
  c.drawPath(
    Path()
      ..moveTo(160, 170)
      ..lineTo(172, 160)
      ..lineTo(188, 172)
      ..lineTo(200, 162)
      ..lineTo(206, 170),
    _s(_wood, 3),
  );
  c.drawLine(const Offset(182, 172), const Offset(182, 120), _s(_p.leaf, 6));
  c.drawOval(const Rect.fromLTWH(150, 108, 34, 18), _f(_p.leaf));
  c.drawOval(
    const Rect.fromLTWH(182, 100, 34, 18),
    _f(Kit.shade(_p.leaf, 0.1)),
  );
}

// 93. A clipboard with a plan and a stopwatch.
void _planAndStopwatch(Canvas c) {
  _stars(c, 93);
  c.drawRRect(_rr(const Rect.fromLTWH(60, 30, 140, 200), 10), _f(_wood));
  c.drawRRect(_rr(const Rect.fromLTWH(72, 46, 116, 172), 4), _f(_p.white));
  c.drawRRect(_rr(const Rect.fromLTWH(100, 22, 60, 22), 6), _f(_p.ring));
  for (var i = 0; i < 3; i++) {
    final y = 80 + i * 44.0;
    c.drawCircle(Offset(90, y), 8, _f(i == 0 ? _p.leaf : _p.mist));
    c.drawLine(Offset(106, y), Offset(172, y), _s(_p.ring, 3));
  }
  c.drawLine(const Offset(90, 88), const Offset(90, 116), _s(_p.mist, 2));
  c.drawLine(const Offset(90, 132), const Offset(90, 160), _s(_p.mist, 2));
  const at = Offset(268, 150);
  c.drawRRect(_rr(const Rect.fromLTWH(258, 82, 20, 14), 3), _f(_p.ring));
  c.drawCircle(at, 52, _f(_p.ring));
  c.drawCircle(at, 42, _f(_p.white));
  c.drawLine(at, at.translate(0, -32), _s(_p.coral, 4));
  c.drawArc(
    Rect.fromCircle(center: at, radius: 34),
    -math.pi / 2,
    1.5,
    false,
    _s(_p.coral.withValues(alpha: 0.4), 8),
  );
}

// 94. A stencil beside a finished drawing.
void _stencil(Canvas c) {
  _stars(c, 94);
  c.drawRRect(_rr(const Rect.fromLTWH(30, 60, 140, 140), 6), _f(_p.sky));
  _star(c, const Offset(100, 130), 46, Kit.shade(_p.sky, 0.6));
  c.drawRRect(_rr(const Rect.fromLTWH(190, 60, 140, 140), 6), _f(_p.white));
  _star(c, const Offset(260, 130), 46, _p.sun);
}

// 95. A mountain peak with the sun rising behind.
void _peakSunrise(Canvas c) {
  _stars(c, 95, maxY: 60, count: 5);
  c.drawRect(
    const Rect.fromLTWH(0, 110, 360, 150),
    _f(_p.lavender.withValues(alpha: 0.25)),
  );
  Kit.sun(c, const Offset(220, 130), 46);
  final back = Path()
    ..moveTo(0, 230)
    ..lineTo(110, 120)
    ..lineTo(190, 200)
    ..lineTo(0, 260)
    ..close();
  c.drawPath(back, _f(_p.mist));
  final peak = Path()
    ..moveTo(60, 260)
    ..lineTo(200, 76)
    ..lineTo(360, 240)
    ..lineTo(360, 260)
    ..close();
  c.drawPath(peak, _f(_p.plum));
  c.drawPath(
    Path()
      ..moveTo(200, 76)
      ..lineTo(226, 110)
      ..lineTo(210, 104)
      ..lineTo(196, 116)
      ..lineTo(180, 102)
      ..close(),
    _f(_p.white),
  );
}

// 96. A small flame growing into a campfire.
void _flameToFire(Canvas c) {
  _stars(c, 96);
  c.drawRect(const Rect.fromLTWH(0, 214, 360, 46), _f(_p.plumDeep));
  void flame(Offset base, double h, Color color) {
    final p = Path()
      ..moveTo(base.dx - h * 0.32, base.dy)
      ..quadraticBezierTo(
        base.dx - h * 0.4,
        base.dy - h * 0.6,
        base.dx,
        base.dy - h,
      )
      ..quadraticBezierTo(
        base.dx + h * 0.4,
        base.dy - h * 0.6,
        base.dx + h * 0.32,
        base.dy,
      )
      ..close();
    c.drawPath(p, _f(color));
  }

  flame(const Offset(70, 212), 30, _p.sun);
  flame(const Offset(140, 212), 56, _p.sun);
  _glow(c, const Offset(250, 170), 90, strength: 0.4);
  c.drawLine(const Offset(200, 214), const Offset(300, 196), _s(_wood, 12));
  c.drawLine(const Offset(200, 196), const Offset(300, 214), _s(_woodDark, 12));
  flame(const Offset(250, 204), 110, _p.coral);
  flame(const Offset(250, 204), 76, _p.sun);
}

// 97. A target board with one ring lit.
void _litRing(Canvas c) {
  _stars(c, 97);
  const center = Offset(180, 132);
  for (var i = 0; i < 5; i++) {
    final lit = i == 2;
    if (lit) _glow(c, center, 110, strength: 0.4);
    c.drawCircle(
      center,
      96 - i * 19.0,
      _f(lit ? _p.sun : (i.isEven ? _p.mist : _p.plum)),
    );
  }
}

// 98. A garden spade in a fresh furrow.
void _spade(Canvas c) {
  _stars(c, 98, maxY: 80);
  c.drawRect(const Rect.fromLTWH(0, 160, 360, 100), _f(_woodDark));
  for (var i = 0; i < 4; i++) {
    c.drawPath(
      Path()
        ..moveTo(0, 180 + i * 22.0)
        ..quadraticBezierTo(180, 170 + i * 22.0, 360, 180 + i * 22.0),
      _s(_wood, 4),
    );
  }
  c.save();
  c.translate(210, 150);
  c.rotate(0.25);
  c.drawLine(const Offset(0, -110), const Offset(0, 0), _s(_wood, 9));
  c.drawRRect(_rr(const Rect.fromLTWH(-20, -124, 40, 16), 6), _f(_wood));
  c.drawPath(
    Path()
      ..moveTo(-24, 0)
      ..lineTo(24, 0)
      ..lineTo(20, 50)
      ..quadraticBezierTo(0, 64, -20, 50)
      ..close(),
    _f(_p.ring),
  );
  c.restore();
}

// 99. Birds sitting together on a wire.
void _birdsOnWire(Canvas c) {
  _stars(c, 99, maxY: 90);
  _moon(c, const Offset(300, 50), 18);
  final wire = Path()
    ..moveTo(0, 150)
    ..quadraticBezierTo(180, 176, 360, 150);
  c.drawPath(wire, _s(_p.ring, 3));
  final colors = [_p.sky, _p.coral, _p.lavender, _p.sun, _p.leaf];
  for (var i = 0; i < 5; i++) {
    final x = 90 + i * 44.0;
    final t = x / 360;
    final y = 150 + 4 * 26 * t * (1 - t) - 2;
    c.drawOval(
      Rect.fromCenter(center: Offset(x, y - 16), width: 34, height: 28),
      _f(colors[i]),
    );
    c.drawCircle(Offset(x + 12, y - 30), 10, _f(colors[i]));
    c.drawPath(
      Path()
        ..moveTo(x + 20, y - 32)
        ..lineTo(x + 30, y - 29)
        ..lineTo(x + 20, y - 26)
        ..close(),
      _f(_p.sun),
    );
    c.drawCircle(Offset(x + 14, y - 32), 2, _f(_p.ink));
  }
}

// 100. A cut log showing its growth rings.
void _logRings(Canvas c) {
  _stars(c, 100);
  _moon(c, const Offset(60, 44), 14);
  c.drawRect(const Rect.fromLTWH(0, 214, 360, 46), _f(_p.plumDeep));
  c.drawRRect(_rr(const Rect.fromLTWH(170, 140, 150, 80), 10), _f(_woodDark));
  const center = Offset(170, 150);
  c.drawOval(
    Rect.fromCenter(center: center, width: 150, height: 140),
    _f(_p.peach),
  );
  for (var i = 1; i < 6; i++) {
    c.drawOval(
      Rect.fromCenter(
        center: center,
        width: 150 - i * 24.0,
        height: 140 - i * 22.0,
      ),
      _s(_wood, 2.5),
    );
  }
  c.drawCircle(center, 4, _f(_woodDark));
}
