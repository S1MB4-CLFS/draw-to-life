import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:draw_to_life/page.dart';

Future<ui.Image> frame(ArtPainter painter) async {
  final r = ui.PictureRecorder();
  painter.paint(Canvas(r), const Size.square(480));
  final p = r.endRecording();
  final im = await p.toImage(480, 480);
  p.dispose();
  return im;
}

Future<void> snapshot(
  ui.PictureRecorder r,
  int width,
  int height,
  String name,
) async {
  final pic = r.endRecording();
  final dest = Platform.environment['DTL_SCREEN_DIR'];
  if (dest != null) {
    final image = await pic.toImage(width, height);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    await File('$dest/$name.png').writeAsBytes(data!.buffer.asUint8List());
    image.dispose();
  }
  pic.dispose();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Rendered pixels of a raised hand move independently of the head and legs',
    () async {
      final art = Drawing()..move = 9;
      expect(art.mix, [0, 0, 0, 0, 0]);
      art.pins = const [
        Offset(240, 140),
        Offset(134, 154),
        Offset(390, 249),
        Offset(177, 420),
        Offset(311, 420),
      ];
      art.strokes.add(
        Stroke(0xff151520, 6, [
          for (int i = 0; i <= 64; i++)
            art.pins![0] + Offset.fromDirection(i * 6.28318530718 / 64, 70),
        ]),
      );
      for (final line in const [
        [
          Offset(134, 154),
          Offset(135, 230),
          Offset(240, 244),
          Offset(390, 249),
        ],
        [Offset(240, 210), Offset(240, 336), Offset(177, 420)],
        [Offset(240, 336), Offset(311, 420)],
        [Offset(205, 118), Offset(206, 119)],
        [Offset(275, 118), Offset(276, 119)],
        [Offset(215, 160), Offset(240, 170), Offset(265, 160)],
      ]) {
        art.strokes.add(Stroke(0xff151520, 6, line));
      }
      final rig = await Puppet.capture(null, art);
      addTearDown(rig.dispose);
      rig.rig(null, art);
      final region = enclosedHead(rig.pixels, art.pins!.first, rig.bounds);
      expect(region, isNotNull);
      final rec = ui.PictureRecorder(), c = Canvas(rec);
      final sc = 480 * .82 * .89 / rig.bounds.longestSide;
      final center =
          const Offset(240, 240) + (art.pins!.first - rig.bounds.center) * sc;
      int peak = 0, changedHead = 0, changedFeet = 0;
      List<int>? first;
      for (int i = 0; i < 8; i++) {
        art.mix[1] = i == 0 ? 0 : 1;
        final im = await frame(
          ArtPainter(null, art, playing: true, puppet: rig, t: i / 8),
        );
        final raw = (await im.toByteData())!.buffer.asUint8List();
        first ??= raw;
        var hand = 0, head = 0, feet = 0;
        for (int y = 0; y < 480; y++) {
          for (int x = 0; x < 480; x++) {
            final j = (y * 480 + x) * 4;
            if ((raw[j] - first[j]).abs() < 60) continue;
            final d = (Offset(x.toDouble(), y.toDouble()) - center).distance;
            if (d < sc * 76) head++;
            if (x < center.dx - 76 * sc) hand++;
            if (y > 350) feet++;
          }
        }
        if (head > changedHead) changedHead = head;
        if (feet > changedFeet) changedFeet = feet;
        if (hand > peak) peak = hand;
        c.drawImageRect(
          im,
          const Rect.fromLTWH(0, 0, 480, 480),
          Rect.fromLTWH(256.0 * (i % 4), 256.0 * (i ~/ 4), 256, 256),
          Paint()..filterQuality = FilterQuality.medium,
        );
        im.dispose();
      }
      await snapshot(rec, 1024, 512, 'arm-frames');
      print(
        'Largest pixel changes per frame at threshold 60: hand $peak head $changedHead feet $changedFeet',
      );
      expect(peak, greaterThan(250));
      expect(changedHead, lessThan(15));
      expect(changedFeet, lessThan(15));
    },
  );

  test(
    'Every eye and mouth combination renders uniquely on a colouring page',
    () async {
      final rows = parseBook(await File('assets/colouring.gz').readAsBytes());
      final page = Sheet(rows.first);
      final art = Drawing(model: 0)..face = 1;
      art.tints['11'] = '#73df7f';
      final rec = ui.PictureRecorder(), c = Canvas(rec);
      final signatures = <int>{};
      for (int eye = 1; eye <= eyeTypes.length; eye++) {
        for (int mouth = 1; mouth <= mouthTypes.length; mouth++) {
          art.eyes = eye;
          art.mouth = mouth;
          final im = await frame(ArtPainter(page, art, playing: true, t: .25));
          final data = (await im.toByteData())!.buffer.asUint8List();
          int signature = 17;
          for (int i = 0; i < data.length; i += 8)
            signature = (signature * 31 + data[i]) & 0x7fffffff;
          signatures.add(signature);
          c.drawImageRect(
            im,
            const Rect.fromLTWH(100, 27, 280, 224),
            Rect.fromLTWH(160.0 * (mouth - 1), 128.0 * (eye - 1), 160, 128),
            Paint()..filterQuality = FilterQuality.medium,
          );
          im.dispose();
        }
      }
      await snapshot(rec, 960, 768, 'face-grid');
      expect(signatures, hasLength(36));
    },
  );

  test(
    'The tongue protrudes below the smile and animates at its tip',
    () async {
      Future<int> bottom(double t) async {
        final rec = ui.PictureRecorder(), c = Canvas(rec);
        c.translate(50, 30);
        paintMouth(c, 3, t);
        final p = rec.endRecording(), im = await p.toImage(100, 100);
        final pixels = (await im.toByteData())!.buffer.asUint8List();
        im.dispose();
        p.dispose();
        int n = 0, last = 0;
        for (int i = 0; i < pixels.length; i += 4) {
          if (pixels[i] > 210 &&
              pixels[i + 1] < 145 &&
              pixels[i + 2] > 85 &&
              pixels[i + 3] > 230) {
            n++;
            last = i ~/ 400;
          }
        }
        expect(n, greaterThan(310));
        return last;
      }

      final out = await bottom(.25);
      expect(out, greaterThan(65));
      expect(out - await bottom(.75), greaterThan(8));
    },
  );
}
