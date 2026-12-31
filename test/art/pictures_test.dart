import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teachhope/art/idea_picture.dart';
import 'package:teachhope/art/scenes.dart';
import 'package:teachhope/data/ideas.dart';

/// How many pictures are drawn so far (Phase 3: ideas 1 to 25).
const int drawnSoFar = 25;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('ideas 1 to $drawnSoFar each have a scene', () {
    for (var n = 1; n <= drawnSoFar; n++) {
      expect(scenes.containsKey(n), isTrue, reason: 'idea $n');
    }
  });

  test('each picture has a spoken description', () {
    for (final idea in ideas.take(drawnSoFar)) {
      expect(idea.picture.trim(), isNotEmpty);
    }
  });

  test('each picture renders, and no two look the same', () async {
    final outDir = Platform.environment['TEACHHOPE_ART_DIR'];
    final seen = <String, int>{};
    for (final idea in ideas.take(drawnSoFar)) {
      const size = Size(360, 260);
      final recorder = ui.PictureRecorder();
      IdeaPicturePainter(idea).paint(Canvas(recorder), size);
      final image = await recorder.endRecording().toImage(720, 520);
      // Re-render at 2x for a sharp contact sheet.
      final recorder2 = ui.PictureRecorder();
      final canvas = Canvas(recorder2)..scale(2);
      IdeaPicturePainter(idea).paint(canvas, size);
      final sharp = await recorder2.endRecording().toImage(720, 520);
      final bytes = await sharp.toByteData(format: ui.ImageByteFormat.png);
      final raw = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      final fingerprint = raw!.buffer.asUint8List().fold<int>(
        0,
        (h, b) => (h * 31 + b) & 0x3fffffff,
      );
      expect(
        seen.containsKey('$fingerprint'),
        isFalse,
        reason: 'idea ${idea.number} looks like idea ${seen['$fingerprint']}',
      );
      seen['$fingerprint'] = idea.number;
      if (outDir != null) {
        final name = idea.number.toString().padLeft(3, '0');
        File('$outDir/idea-$name.png')
            .writeAsBytesSync(bytes!.buffer.asUint8List());
      }
    }
  });
}
