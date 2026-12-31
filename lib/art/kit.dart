import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/colors.dart';

/// The colors one set of pictures is drawn in.
class ArtPalette {
  const ArtPalette({
    required this.sun,
    required this.sunShade,
    required this.plum,
    required this.plumDeep,
    required this.ink,
    required this.mutedInk,
    required this.ring,
    required this.line,
    required this.lavender,
    required this.mist,
    required this.coral,
    required this.coralShade,
    required this.salmon,
    required this.peach,
    required this.sky,
    required this.paleSky,
    required this.blue,
    required this.leaf,
    required this.white,
    required this.skin,
  });

  final Color sun, sunShade, plum, plumDeep, ink, mutedInk, ring, line;
  final Color lavender, mist, coral, coralShade, salmon, peach, sky;
  final Color paleSky, blue, leaf, white, skin;

  /// The Class Day colors (pictures 1 to 25).
  static const ArtPalette day = ArtPalette(
    sun: TeachHopeColors.sun,
    sunShade: TeachHopeColors.sunShade,
    plum: TeachHopeColors.plum,
    plumDeep: TeachHopeColors.plumDeep,
    ink: TeachHopeColors.ink,
    mutedInk: TeachHopeColors.mutedInk,
    ring: TeachHopeColors.ring,
    line: TeachHopeColors.line,
    lavender: TeachHopeColors.lavender,
    mist: TeachHopeColors.mist,
    coral: TeachHopeColors.coral,
    coralShade: TeachHopeColors.coralShade,
    salmon: TeachHopeColors.salmon,
    peach: TeachHopeColors.peach,
    sky: TeachHopeColors.sky,
    paleSky: TeachHopeColors.paleSky,
    blue: TeachHopeColors.blue,
    leaf: TeachHopeColors.leaf,
    white: TeachHopeColors.white,
    skin: Color(0xFFB9764A),
  );

  /// Calm night colors (pictures 26 to 100): deep blue, moonlight and
  /// soft teal, with warm lamp light.
  static const ArtPalette night = ArtPalette(
    sun: Color(0xFFF2D58A),
    sunShade: Color(0xFFD4B466),
    plum: Color(0xFF15213F),
    plumDeep: Color(0xFF0E1630),
    ink: Color(0xFF0B1226),
    mutedInk: Color(0xFF7D88A8),
    ring: Color(0xFF8E9AB8),
    line: Color(0xFF2A3658),
    lavender: Color(0xFF8E8CC9),
    mist: Color(0xFF3A4668),
    coral: Color(0xFFE0937D),
    coralShade: Color(0xFFB87563),
    salmon: Color(0xFFD9A392),
    peach: Color(0xFFCFAE9C),
    sky: Color(0xFF6FA6C9),
    paleSky: Color(0xFF9CC3DB),
    blue: Color(0xFF5E93C7),
    leaf: Color(0xFF6FB3A0),
    white: Color(0xFFE9EDF6),
    skin: Color(0xFFA9724F),
  );
}

/// The shared parts every TeachHope picture is built from.
///
/// All parts draw on a 360 x 260 canvas (the picture's design size). Light
/// comes from the top left, so each object has one darker side on the right
/// or bottom. Shapes are flat and rounded, with no outlines.
abstract final class Kit {
  static const double width = 360;
  static const double height = 260;

  /// The colors the parts are drawn in. The picture painter sets this
  /// before drawing a scene: [ArtPalette.day] for pictures 1 to 25 and
  /// [ArtPalette.night] for 26 to 100.
  static ArtPalette p = ArtPalette.day;

  static Paint fill(Color color) => Paint()
    ..color = color
    ..isAntiAlias = true;

  static Paint stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..isAntiAlias = true;

  /// A paler copy of [color], for far layers.
  static Color pale(Color color, [double amount = 0.45]) =>
      Color.lerp(color, p.white, amount)!;

  /// A darker copy of [color], for the shadow side.
  static Color shade(Color color, [double amount = 0.18]) =>
      Color.lerp(color, p.ink, amount)!;

  static RRect _rr(Rect r, double radius) =>
      RRect.fromRectAndRadius(r, Radius.circular(radius));

  // ---------------------------------------------------------------- ground

  /// A floor band from [top] to the bottom.
  static void floor(Canvas c, double top, Color color) {
    c.drawRect(Rect.fromLTRB(0, top, width, height), fill(color));
  }

  /// Rolling hills. [layers] go from far (first) to near (last).
  static void hills(Canvas c, List<Color> layers, {double base = 150}) {
    for (var i = 0; i < layers.length; i++) {
      final y = base + i * 32.0;
      final p = Path()
        ..moveTo(0, y + 20)
        ..quadraticBezierTo(width * 0.28, y - 34 + i * 6, width * 0.56, y + 6)
        ..quadraticBezierTo(width * 0.8, y + 34, width, y - 6)
        ..lineTo(width, height)
        ..lineTo(0, height)
        ..close();
      c.drawPath(p, fill(layers[i]));
    }
  }

  // ---------------------------------------------------------------- sky

  /// The sun, with its lower right in shade.
  static void sun(Canvas c, Offset center, double r, {Color? color}) {
    final base = color ?? p.sun;
    c.drawCircle(center, r, fill(base));
    final shadow = Path()
      ..addOval(Rect.fromCircle(center: center, radius: r))
      ..fillType = PathFillType.evenOdd;
    final cut = Path()
      ..addOval(
        Rect.fromCircle(
          center: center.translate(-r * 0.28, -r * 0.28),
          radius: r,
        ),
      );
    c.drawPath(
      Path.combine(PathOperation.difference, shadow, cut),
      fill(shade(base, 0.12)),
    );
  }

  /// A soft cloud made of three round parts.
  static void cloud(Canvas c, Offset at, double w, {Color? color}) {
    final paint = fill(color ?? p.white);
    final h = w * 0.36;
    c.drawRRect(
      _rr(Rect.fromLTWH(at.dx, at.dy + h * 0.4, w, h * 0.6), h * 0.3),
      paint,
    );
    c.drawCircle(at.translate(w * 0.32, h * 0.45), h * 0.42, paint);
    c.drawCircle(at.translate(w * 0.62, h * 0.38), h * 0.5, paint);
  }

  // ---------------------------------------------------------------- room

  /// A window with four panes. [view] is what shows through it.
  static void window(Canvas c, Rect r, {Color? view}) {
    view ??= p.paleSky;
    c.drawRRect(_rr(r, 6), fill(p.white));
    final inner = r.deflate(r.width * 0.07);
    c.drawRRect(_rr(inner, 3), fill(view));
    // A sun low in the corner of the view.
    c.save();
    c.clipRRect(_rr(inner, 3));
    sun(
      c,
      inner.bottomLeft.translate(inner.width * 0.3, -inner.height * 0.12),
      inner.width * 0.18,
    );
    c.restore();
    final bar = fill(p.white);
    c.drawRect(
      Rect.fromCenter(
        center: inner.center,
        width: r.width * 0.06,
        height: inner.height,
      ),
      bar,
    );
    c.drawRect(
      Rect.fromCenter(
        center: inner.center,
        width: inner.width,
        height: r.width * 0.06,
      ),
      bar,
    );
    // Sill.
    c.drawRRect(
      _rr(Rect.fromLTWH(r.left - 6, r.bottom - 2, r.width + 12, 8), 4),
      fill(shade(p.white, 0.08)),
    );
  }

  /// A door seen from the front. When [open], the door leaf swings in on
  /// the right and the view outside shows through.
  static void door(Canvas c, Rect r, {bool open = false, Color? leaf}) {
    leaf ??= p.coral;
    c.drawRect(r.inflate(8), fill(p.white));
    if (!open) {
      c.drawRect(r, fill(leaf));
      c.drawRect(
        Rect.fromLTRB(r.right - r.width * 0.16, r.top, r.right, r.bottom),
        fill(shade(leaf)),
      );
      c.drawCircle(
        Offset(r.right - r.width * 0.24, r.center.dy),
        5,
        fill(p.sun),
      );
      return;
    }
    // The view outside: sky, a hill and the low sun.
    c.save();
    c.clipRect(r);
    c.drawRect(r, fill(const Color(0xFFFFE08A)));
    sun(
      c,
      Offset(r.left + r.width * 0.36, r.top + r.height * 0.42),
      r.width * 0.2,
    );
    final hill = Path()
      ..moveTo(r.left, r.bottom - r.height * 0.22)
      ..quadraticBezierTo(
        r.center.dx,
        r.bottom - r.height * 0.42,
        r.right,
        r.bottom - r.height * 0.26,
      )
      ..lineTo(r.right, r.bottom)
      ..lineTo(r.left, r.bottom)
      ..close();
    c.drawPath(hill, fill(p.leaf));
    c.restore();
    // The open leaf, seen edge-on, on the right.
    final leafPath = Path()
      ..moveTo(r.right, r.top)
      ..lineTo(r.right + r.width * 0.36, r.top + 14)
      ..lineTo(r.right + r.width * 0.36, r.bottom + 12)
      ..lineTo(r.right, r.bottom)
      ..close();
    c.drawPath(leafPath, fill(shade(leaf, 0.12)));
    c.drawCircle(
      Offset(r.right + r.width * 0.3, r.center.dy + 6),
      4.5,
      fill(p.sun),
    );
  }

  /// A desk from the side: a top and two legs.
  static void desk(Canvas c, Offset topLeft, double w, {Color? color}) {
    color ??= p.sunShade;
    final h = w * 0.55;
    final leg = fill(shade(color, 0.3));
    c.drawRRect(
      _rr(Rect.fromLTWH(topLeft.dx + w * 0.08, topLeft.dy, w * 0.09, h), 3),
      leg,
    );
    c.drawRRect(
      _rr(Rect.fromLTWH(topLeft.dx + w * 0.83, topLeft.dy, w * 0.09, h), 3),
      leg,
    );
    c.drawRRect(
      _rr(Rect.fromLTWH(topLeft.dx, topLeft.dy - w * 0.1, w, w * 0.14), 4),
      fill(color),
    );
    c.drawRect(
      Rect.fromLTWH(topLeft.dx, topLeft.dy - w * 0.01, w, w * 0.05),
      fill(shade(color)),
    );
  }

  /// A desk and chair seen from above.
  static void deskFromAbove(Canvas c, Offset center, double w, {Color? color}) {
    color ??= p.sun;
    final top = Rect.fromCenter(center: center, width: w, height: w * 0.62);
    c.drawRRect(_rr(top.translate(3, 4), 6), fill(shade(color, 0.25)));
    c.drawRRect(_rr(top, 6), fill(color));
    final seat = Rect.fromCenter(
      center: center.translate(0, w * 0.55),
      width: w * 0.5,
      height: w * 0.3,
    );
    c.drawRRect(_rr(seat, 6), fill(p.plum));
    c.drawRRect(
      _rr(Rect.fromLTWH(seat.left, seat.bottom - 4, seat.width, 4), 2),
      fill(p.plumDeep),
    );
  }

  /// A chair from the side, facing right when [facingRight].
  static void chair(
    Canvas c,
    Offset seatLeft,
    double w, {
    bool facingRight = true,
    Color? color,
  }) {
    color ??= p.coral;
    c.save();
    if (!facingRight) {
      c.translate(seatLeft.dx * 2 + w, 0);
      c.scale(-1, 1);
    }
    final dark = fill(shade(color, 0.22));
    final x = seatLeft.dx, y = seatLeft.dy;
    c.drawRRect(
      _rr(Rect.fromLTWH(x, y - w * 0.95, w * 0.16, w * 1.05), 5),
      dark,
    ); // back
    c.drawRRect(
      _rr(Rect.fromLTWH(x + w * 0.04, y + w * 0.08, w * 0.1, w * 0.62), 3),
      dark,
    ); // back leg
    c.drawRRect(
      _rr(Rect.fromLTWH(x + w * 0.84, y + w * 0.08, w * 0.1, w * 0.62), 3),
      dark,
    ); // front leg
    c.drawRRect(
      _rr(Rect.fromLTWH(x, y - w * 0.02, w, w * 0.16), 5),
      fill(color),
    ); // seat
    c.restore();
  }

  /// A teacher's board with a few chalk lines.
  static void board(Canvas c, Rect r) {
    c.drawRRect(_rr(r.inflate(6), 6), fill(p.sunShade));
    c.drawRRect(_rr(r, 3), fill(p.plum));
    final chalk = stroke(p.white.withValues(alpha: 0.85), 4);
    for (var i = 0; i < 3; i++) {
      final y = r.top + r.height * (0.28 + i * 0.22);
      c.drawLine(
        Offset(r.left + 14, y),
        Offset(r.left + r.width * (0.7 - i * 0.12), y),
        chalk,
      );
    }
  }

  /// A wall clock showing [hour]:[minute].
  static void clock(
    Canvas c,
    Offset center,
    double r, {
    int hour = 8,
    int minute = 30,
  }) {
    c.drawCircle(center.translate(2, 3), r, fill(shade(p.white, 0.12)));
    c.drawCircle(center, r, fill(p.white));
    final hand = stroke(p.plum, r * 0.13);
    final m = (minute / 60) * 2 * math.pi - math.pi / 2;
    final h = ((hour % 12) + minute / 60) / 12 * 2 * math.pi - math.pi / 2;
    c.drawLine(
      center,
      center + Offset(math.cos(h), math.sin(h)) * r * 0.5,
      hand,
    );
    c.drawLine(
      center,
      center + Offset(math.cos(m), math.sin(m)) * r * 0.75,
      hand,
    );
    c.drawCircle(center, r * 0.1, fill(p.coral));
  }

  /// A lamp hanging from the top edge.
  static void lamp(Canvas c, Offset bulb, double w, {Color? color}) {
    color ??= p.plum;
    c.drawLine(
      Offset(bulb.dx, 0),
      bulb.translate(0, -w * 0.4),
      stroke(shade(color, 0.3), 3),
    );
    final shadeShape = Path()
      ..moveTo(bulb.dx - w * 0.18, bulb.dy - w * 0.42)
      ..lineTo(bulb.dx + w * 0.18, bulb.dy - w * 0.42)
      ..lineTo(bulb.dx + w * 0.5, bulb.dy)
      ..lineTo(bulb.dx - w * 0.5, bulb.dy)
      ..close();
    c.drawPath(shadeShape, fill(color));
    c.drawCircle(bulb.translate(0, w * 0.04), w * 0.14, fill(p.sun));
  }

  // ---------------------------------------------------------------- things

  /// A closed book standing up.
  static void book(Canvas c, Rect r, Color color) {
    c.drawRRect(_rr(r, 3), fill(color));
    c.drawRect(
      Rect.fromLTWH(r.left, r.top, r.width * 0.22, r.height),
      fill(shade(color)),
    );
    c.drawRect(
      Rect.fromLTWH(
        r.left + r.width * 0.4,
        r.top + r.height * 0.2,
        r.width * 0.4,
        r.height * 0.08,
      ),
      fill(p.white.withValues(alpha: 0.8)),
    );
  }

  /// A sheet of paper with writing lines.
  static void paper(
    Canvas c,
    Rect r, {
    int lines = 5,
    Color? ink,
    double tilt = 0,
  }) {
    ink ??= p.ring;
    c.save();
    c.translate(r.center.dx, r.center.dy);
    c.rotate(tilt);
    final local = Rect.fromCenter(
      center: Offset.zero,
      width: r.width,
      height: r.height,
    );
    c.drawRRect(_rr(local.translate(4, 5), 4), fill(shade(p.white, 0.15)));
    c.drawRRect(_rr(local, 4), fill(p.white));
    final line = stroke(ink, 3.5);
    for (var i = 0; i < lines; i++) {
      final y =
          local.top + local.height * (0.2 + i * 0.6 / math.max(1, lines - 1));
      final end = i == lines - 1 ? 0.55 : 0.82;
      c.drawLine(
        Offset(local.left + local.width * 0.14, y),
        Offset(local.left + local.width * end, y),
        line,
      );
    }
    c.restore();
  }

  /// A pencil from [tip] toward [end].
  static void pencil(Canvas c, Offset tip, Offset end) {
    final dir = end - tip;
    final len = dir.distance;
    c.save();
    c.translate(tip.dx, tip.dy);
    c.rotate(math.atan2(dir.dy, dir.dx));
    final w = len * 0.13;
    final point = Path()
      ..moveTo(0, 0)
      ..lineTo(len * 0.16, -w / 2)
      ..lineTo(len * 0.16, w / 2)
      ..close();
    c.drawPath(point, fill(const Color(0xFFF6D2A8)));
    c.drawCircle(Offset(len * 0.03, 0), w * 0.18, fill(p.ink));
    c.drawRect(Rect.fromLTWH(len * 0.16, -w / 2, len * 0.72, w), fill(p.sun));
    c.drawRect(
      Rect.fromLTWH(len * 0.16, 0, len * 0.72, w / 2),
      fill(p.sunShade),
    );
    c.drawRRect(
      _rr(Rect.fromLTWH(len * 0.88, -w / 2, len * 0.12, w), 3),
      fill(p.coral),
    );
    c.restore();
  }

  /// A speech shape with its tail at the bottom left (or right).
  static void speech(Canvas c, Rect r, {Color? color, bool tailRight = false}) {
    color ??= p.white;
    final tailX = tailRight
        ? r.right - r.width * 0.28
        : r.left + r.width * 0.28;
    final dir = tailRight ? 1.0 : -1.0;
    final tail = Path()
      ..moveTo(tailX - r.width * 0.08, r.bottom - 6)
      ..lineTo(tailX + dir * r.width * 0.12, r.bottom + r.height * 0.3)
      ..lineTo(tailX + r.width * 0.08, r.bottom - 6)
      ..close();
    final body = Path()
      ..addRRect(_rr(r, r.height * 0.36))
      ..addPath(tail, Offset.zero);
    c.drawPath(body.shift(const Offset(4, 5)), fill(shade(color, 0.2)));
    c.drawPath(body, fill(color));
  }

  /// A path drawn as a soft band, or as dots when [dotted].
  static void path(
    Canvas c,
    Path route, {
    Color? color,
    double width = 18,
    bool dotted = false,
  }) {
    color ??= p.white;
    if (!dotted) {
      c.drawPath(route, stroke(color, width));
      return;
    }
    final dot = fill(color);
    for (final metric in route.computeMetrics()) {
      for (double d = 0; d < metric.length; d += width * 1.9) {
        final t = metric.getTangentForOffset(d);
        if (t != null) c.drawCircle(t.position, width / 2, dot);
      }
    }
  }

  /// Steps rising to the right.
  static void stairs(Canvas c, Rect r, int steps, Color color) {
    final sw = r.width / steps, sh = r.height / steps;
    for (var i = 0; i < steps; i++) {
      final step = Rect.fromLTWH(
        r.left + i * sw,
        r.bottom - (i + 1) * sh,
        r.width - i * sw,
        sh,
      );
      c.drawRect(step, fill(i.isEven ? color : shade(color, 0.08)));
      c.drawRect(
        Rect.fromLTWH(step.left, step.top, step.width, 4),
        fill(pale(color, 0.4)),
      );
    }
  }

  /// A small arched bridge.
  static void bridge(Canvas c, Rect r, Color color) {
    final p = Path()
      ..moveTo(r.left, r.bottom)
      ..quadraticBezierTo(
        r.center.dx,
        r.top - r.height * 0.4,
        r.right,
        r.bottom,
      )
      ..lineTo(r.right - r.width * 0.12, r.bottom)
      ..quadraticBezierTo(
        r.center.dx,
        r.top + r.height * 0.4,
        r.left + r.width * 0.12,
        r.bottom,
      )
      ..close();
    c.drawPath(p, fill(color));
  }

  /// A glass jar, filled to [level] (0 to 1) with [content].
  static void jar(Canvas c, Rect r, {double level = 0.6, Color? content}) {
    content ??= p.sun;
    final body = _rr(
      Rect.fromLTRB(r.left, r.top + r.height * 0.14, r.right, r.bottom),
      r.width * 0.2,
    );
    c.drawRRect(body, fill(p.white.withValues(alpha: 0.75)));
    c.save();
    c.clipRRect(body);
    c.drawRect(
      Rect.fromLTRB(
        r.left,
        r.bottom - r.height * 0.86 * level,
        r.right,
        r.bottom,
      ),
      fill(content),
    );
    c.restore();
    c.drawRRect(
      _rr(
        Rect.fromLTWH(
          r.left + r.width * 0.12,
          r.top,
          r.width * 0.76,
          r.height * 0.16,
        ),
        4,
      ),
      fill(p.plum),
    );
  }

  /// A folded map with a route on it.
  static void map(Canvas c, Rect r) {
    final w = r.width / 3;
    final colors = [p.paleSky, const Color(0xFFDCEFD2), p.paleSky];
    for (var i = 0; i < 3; i++) {
      final dy = i.isOdd ? 8.0 : 0.0;
      final panel = Path()
        ..moveTo(r.left + i * w, r.top + dy)
        ..lineTo(r.left + (i + 1) * w, r.top + 8 - dy)
        ..lineTo(r.left + (i + 1) * w, r.bottom - dy)
        ..lineTo(r.left + i * w, r.bottom - 8 + dy)
        ..close();
      c.drawPath(panel, fill(i.isOdd ? shade(colors[i], 0.06) : colors[i]));
    }
    final route = Path()
      ..moveTo(r.left + w * 0.3, r.bottom - 24)
      ..cubicTo(
        r.left + w,
        r.top + 20,
        r.left + w * 2,
        r.bottom - 20,
        r.right - w * 0.3,
        r.top + 30,
      );
    path(c, route, color: p.coral, width: 6, dotted: true);
  }

  /// A simple hand (mitten shape) with a sleeve, reaching up from [wrist].
  static void hand(
    Canvas c,
    Offset wrist,
    double size, {
    double angle = 0,
    Color? sleeve,
  }) {
    sleeve ??= p.plum;
    c.save();
    c.translate(wrist.dx, wrist.dy);
    c.rotate(angle);
    c.drawRRect(
      _rr(Rect.fromLTWH(-size * 0.32, 0, size * 0.64, size * 1.6), size * 0.2),
      fill(sleeve),
    );
    c.drawRRect(
      _rr(Rect.fromLTWH(size * 0.08, 0, size * 0.24, size * 1.6), size * 0.12),
      fill(shade(sleeve)),
    );
    const skin = Color(0xFFB9764A);
    c.drawRRect(
      _rr(
        Rect.fromLTWH(-size * 0.3, -size * 0.75, size * 0.6, size * 0.85),
        size * 0.28,
      ),
      fill(skin),
    );
    c.drawRRect(
      _rr(
        Rect.fromLTWH(-size * 0.46, -size * 0.42, size * 0.22, size * 0.42),
        size * 0.11,
      ),
      fill(skin),
    );
    c.restore();
  }

  /// A simple man or boy, with no face, standing on [feet]. [height] is the
  /// full height. Only male figures exist in this kit.
  static void figure(
    Canvas c,
    Offset feet,
    double height, {
    bool boy = false,
    Color? shirt,
    Color skin = const Color(0xFFB9764A),
  }) {
    shirt ??= p.blue;
    final h = height;
    final w = h * (boy ? 0.34 : 0.3);
    final trousers = fill(p.ink);
    c.drawRRect(
      _rr(
        Rect.fromLTWH(
          feet.dx - w * 0.36,
          feet.dy - h * 0.42,
          w * 0.3,
          h * 0.42,
        ),
        5,
      ),
      trousers,
    );
    c.drawRRect(
      _rr(
        Rect.fromLTWH(
          feet.dx + w * 0.06,
          feet.dy - h * 0.42,
          w * 0.3,
          h * 0.42,
        ),
        5,
      ),
      trousers,
    );
    final body = _rr(
      Rect.fromLTWH(feet.dx - w / 2, feet.dy - h * 0.78, w, h * 0.42),
      w * 0.3,
    );
    c.drawRRect(body, fill(shirt));
    c.drawRRect(
      _rr(
        Rect.fromLTWH(
          feet.dx + w * 0.12,
          feet.dy - h * 0.78,
          w * 0.38,
          h * 0.42,
        ),
        w * 0.2,
      ),
      fill(shade(shirt)),
    );
    final head = Offset(feet.dx, feet.dy - h * 0.88);
    c.drawCircle(head, h * 0.1, fill(skin));
    // Short hair: a cap on top of the head.
    final hair = Path()
      ..addArc(
        Rect.fromCircle(center: head, radius: h * 0.105),
        math.pi * 1.05,
        math.pi * 0.9,
      )
      ..close();
    c.drawPath(hair, fill(p.ink));
  }

  /// A small potted plant.
  static void plant(Canvas c, Offset potTop, double w, {Color? pot}) {
    pot ??= p.coral;
    final leaf = fill(p.leaf);
    final dark = fill(shade(p.leaf, 0.2));
    void leafAt(double angle, double len, Paint p) {
      c.save();
      c.translate(potTop.dx, potTop.dy);
      c.rotate(angle);
      c.drawOval(
        Rect.fromCenter(
          center: Offset(0, -len / 2),
          width: len * 0.42,
          height: len,
        ),
        p,
      );
      c.restore();
    }

    leafAt(-0.6, w * 0.9, leaf);
    leafAt(0.55, w * 0.85, dark);
    leafAt(0.0, w * 1.05, leaf);
    final potPath = Path()
      ..moveTo(potTop.dx - w * 0.42, potTop.dy)
      ..lineTo(potTop.dx + w * 0.42, potTop.dy)
      ..lineTo(potTop.dx + w * 0.3, potTop.dy + w * 0.6)
      ..lineTo(potTop.dx - w * 0.3, potTop.dy + w * 0.6)
      ..close();
    c.drawPath(potPath, fill(pot));
    c.drawRect(
      Rect.fromLTWH(potTop.dx + w * 0.08, potTop.dy, w * 0.3, w * 0.6),
      fill(shade(pot)),
    );
    c.drawRRect(
      _rr(Rect.fromLTWH(potTop.dx - w * 0.48, potTop.dy - 4, w * 0.96, 10), 4),
      fill(shade(pot, 0.1)),
    );
  }
}
