import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teachhope/theme/colors.dart';
import 'package:teachhope/theme/icons.dart';

/// Renders the launcher icon for older Android versions (before adaptive
/// icons). Run with TEACHHOPE_WRITE_ICONS=1 to write the PNGs into
/// android/app/src/main/res/mipmap-*/ic_launcher.png.
Future<ui.Image> renderIcon(int px) async {
  final recorder = ui.PictureRecorder();
  final c = Canvas(recorder);
  final s = px.toDouble();
  c.drawRRect(
    RRect.fromRectAndRadius(
      Offset.zero & Size(s, s),
      Radius.circular(s * 0.22),
    ),
    Paint()..color = TeachHopeColors.sun,
  );
  c.save();
  // The same artwork as the adaptive icon's foreground.
  const pad = 0.16;
  c.translate(s * pad, s * (pad - 0.03));
  const BookSunPainter(
    book: TeachHopeColors.plum,
    sun: TeachHopeColors.coral,
  ).paint(c, Size(s * (1 - 2 * pad), s * (1 - 2 * pad)));
  c.restore();
  return recorder.endRecording().toImage(px, px);
}

void main() {
  test('launcher icons render at every density', () async {
    const sizes = {
      'mdpi': 48,
      'hdpi': 72,
      'xhdpi': 96,
      'xxhdpi': 144,
      'xxxhdpi': 192,
    };
    final write = Platform.environment['TEACHHOPE_WRITE_ICONS'] == '1';
    for (final entry in sizes.entries) {
      final image = await renderIcon(entry.value);
      expect(image.width, entry.value);
      if (write) {
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        File('android/app/src/main/res/mipmap-${entry.key}/ic_launcher.png')
            .writeAsBytesSync(bytes!.buffer.asUint8List());
      }
    }
  });
}
