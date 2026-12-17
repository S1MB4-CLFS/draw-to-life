import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/rendering.dart' show CustomPainter;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const ink = Color(0xff24204a);
const grape = Color(0xff5836cd);
const sun = Color(0xffffda55);
const sky = Color(0xffe9f5ff);
const white = Color(0xffffffff);
const colours = [
  0xff000000,
  0xff803eff,
  0xff1264ec,
  0xff00b9c6,
  0xff26bd55,
  0xffffe224,
  0xffff8628,
  0xffef2943,
  0xffff76ba,
  0xff904a27,
  0xffffc498,
  0xffffffff,
];
const moves = [
  'Still',
  'Bounce',
  'Wiggle',
  'Spin',
  'Walk',
  'Jump',
  'Backflip',
  'Wave',
  'Dance',
  'My mix',
];
const expressions = [
  'Original',
  'Smile',
  'Giggle',
  'Wink',
  'Tongue',
  'Wow',
  'Puff',
  'Dizzy',
  'Shuffle',
];
const pivots = [
  Offset(240, 224),
  Offset(176, 253),
  Offset(304, 253),
  Offset(201, 337),
  Offset(279, 337),
  Offset(240, 294),
];
const io = MethodChannel('draw-to-life/navigation');
String hex(int c) => '#${(c & 0xffffff).toRadixString(16).padLeft(6, "0")}';
Color fromHex(String c) =>
    Color(0xff000000 | int.parse(c.substring(1), radix: 16));
Path makePath(List codes) {
  final p = Path();
  int i = 0;
  double take() => (codes[i++] as num).toDouble();
  while (i < codes.length) {
    switch (codes[i++]) {
      case 'M':
        p.moveTo(take(), take());
      case 'Q':
        p.quadraticBezierTo(take(), take(), take(), take());
      case 'L':
        p.lineTo(take(), take());
      case 'C':
        p.cubicTo(take(), take(), take(), take(), take(), take());
      case 'Z':
        p.close();
      default:
        throw const FormatException('Unknown shape');
    }
  }
  return p;
}

class Region {
  final int id, part;
  final Color? fill;
  final double width;
  final bool feature;
  final Path path;
  Region(List r)
    : id = r[0],
      part = r[1],
      fill = r[2] == null ? null : fromHex(r[2]),
      width = (r[3] as num).toDouble(),
      feature = r[4],
      path = makePath(r[5]);
}

class Sheet {
  final String name, type;
  final Map face;
  final List<Region> regions;
  Sheet(Map row)
    : name = row['name'],
      type = row['type'],
      face = row['face'],
      regions = [for (List r in row['rows']) Region(r)];
  int? hit(Offset p) {
    for (final r in regions.reversed) {
      if (r.fill != null && r.path.contains(p)) return r.id;
    }
    return null;
  }
}

List parseBook(Uint8List bytes) => jsonDecode(utf8.decode(gzip.decode(bytes)));
Future<List<Sheet>> loadPages() async {
  final data = await rootBundle.load('assets/colouring.gz');
  final rows = await compute(
    parseBook,
    data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
  );
  final pages = <Sheet>[];
  for (final row in rows) {
    pages.add(Sheet(row));
    if (pages.length % 4 == 0) await Future<void>.delayed(Duration.zero);
  }
  return pages;
}

class Stroke {
  final int color;
  final double width;
  final List<Offset> points;
  Stroke(this.color, this.width, this.points);
  void draw(Canvas c) {
    final brush = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = Color(color);
    if (points.length == 1) {
      c.drawCircle(points.first, width / 2, brush..style = PaintingStyle.fill);
      return;
    }
    c.drawPath(Path()..addPolygon(points, false), brush);
  }
}

class Drawing {
  int? model;
  final tints = <String, String>{};
  final strokes = <Stroke>[];
  int face = 0, move = 0;
  List<int> mix = [1, 1, 0, 0, 1];
  Image? background;
  Drawing({this.model});
  bool get blank => model == null && background == null && strokes.isEmpty;
}

class ArtPainter extends CustomPainter {
  final Sheet? page;
  final Drawing art;
  final double t;
  final bool playing;
  ArtPainter(this.page, this.art, {this.t = 0, this.playing = false});
  @override
  bool shouldRepaint(ArtPainter old) => true;
  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 480;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(k);
    canvas.drawColor(white, BlendMode.srcOver);
    final a = 2 * math.pi * t, s = math.sin(a), b = math.cos(a);
    final m = playing ? art.move : 0;
    final flight = ((t - .15) / .68).clamp(0.0, 1.0);
    final h = 4 * flight * (1 - flight);
    if (m != 0) {
      double x = 0, y = 0, turn = 0, fit = .82;
      switch (m) {
        case 1:
          y = 24 - 78 * 4 * t * (1 - t);
          fit = .74;
        case 2:
          turn = .18 * s;
          x = 14 * s;
        case 3:
          turn = a;
          fit = .69;
        case 4:
          y = 12 * math.cos(2 * a);
          turn = -.035 * s;
          x = 18 * s;
        case 5:
        case 6:
          fit = m == 5 ? 0.68 : .57;
          y = 50 - h * 132;
          if (m == 6) turn = -2 * math.pi * flight * flight * (3 - 2 * flight);
        case 7:
          turn = .04 * s;
        case 8:
          turn = .14 * s;
          x = 15 * s;
          y = 12 * b;
      }
      canvas.translate(240 + x, 240 + y);
      canvas.rotate(turn);
      canvas.scale(fit);
      canvas.translate(-240, -240);
    }
    if (art.background != null) {
      final img = art.background!;
      final src = Rect.fromLTWH(
        0,
        0,
        img.width.toDouble(),
        img.height.toDouble(),
      );
      final d = 480 / math.max(img.width, img.height);
      canvas.drawImageRect(
        img,
        src,
        Rect.fromCenter(
          center: const Offset(240, 240),
          width: img.width * d,
          height: img.height * d,
        ),
        Paint()..filterQuality = FilterQuality.medium,
      );
    }
    final expression = playing ? art.face : 0;
    if (page != null) {
      final edge = Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xff101010);
      final fill = Paint();
      for (final j in const [3, 4, 1, 2, 5, 0]) {
        final p = pivots[j];
        double angle = 0, dy = 0;
        final dir = j.isOdd ? 1.0 : -1.0;
        if (m == 4) {
          angle = j == 0
              ? 0.08 * s
              : j <= 2
              ? -dir * .55 * b
              : j <= 4
              ? dir * .50 * b
              : 0;
          if (j == 3 || j == 4) dy = -14 * math.max(0, dir * s);
        }
        if (m == 5 || m == 6) {
          if (j == 1 || j == 2) angle = dir * 1.34 * h;
          if (j == 3 || j == 4) angle = dir * .6 * h;
        }
        if (m == 7 && j == 2) angle = -1.5 + .45 * math.sin(2 * a);
        if (m == 8 && j < 5)
          angle = j == 0
              ? 0.23 * s
              : j <= 2
              ? 0.68 * s + dir * .62
              : dir * .42 * s;
        if (m == 9 && j < 5 && art.mix[j] != 0) {
          if (j == 0) {
            angle = (art.mix[j] == 1 ? .045 : .23) * s;
            dy = art.mix[j] == 1 ? 10 * math.sin(2 * a) : 0;
          } else if (j <= 2) {
            angle =
                dir *
                (art.mix[j] == 1 ? 1.18 + .55 * math.sin(a * 2) : .75 * s);
          } else {
            if (art.mix[j] == 1) {
              angle = dir * .99 * (.5 - .5 * b);
              dy = -6 * (1 - b);
            } else {
              angle = dir * .51 * s;
              dy = -13 * math.max(0, dir * b);
            }
          }
        }
        canvas.save();
        canvas.translate(p.dx, p.dy + dy);
        canvas.rotate(angle);
        canvas.translate(-p.dx, -p.dy);
        for (final r in page!.regions) {
          if (r.part != j || (expression != 0 && r.feature)) continue;
          final tint = art.tints[r.id.toString()];
          if (r.fill != null)
            canvas.drawPath(
              r.path,
              fill..color = tint == null ? r.fill! : fromHex(tint),
            );
          if (r.width > 0) canvas.drawPath(r.path, edge..strokeWidth = r.width);
        }
        if (j == 0 && expression > 0)
          drawFace(canvas, page!.face, expression, t);
        canvas.restore();
      }
    }
    for (final st in art.strokes) {
      st.draw(canvas);
    }
    if (page == null && expression > 0)
      drawFace(
        canvas,
        const {'dx': 48, 'y': 35, 'my': 98, 'w': 36, 'r': 13},
        expression,
        t,
      );
    canvas.restore();
  }

  void drawFace(Canvas c, Map layout, int choice, double t) {
    double field(String k) => (layout[k] as num?)?.toDouble() ?? 0;
    final m = choice == 8 ? 1 + (t * 5).floor() % 7 : choice;
    final w = field('w'),
        r = field('r'),
        y = field('y'),
        my = field('my'),
        move = math.sin(t * math.pi * 2);
    final line = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    final dark = Paint()..color = ink;
    c.save();
    c.translate(240 + field('x'), 145);
    for (final d in field('dx') == 0 ? [0] : [-1, 1]) {
      final x = d * field('dx');
      if (m == 2 || (m == 3 && d == 1) || t > .94) {
        c.drawPath(
          Path()
            ..moveTo(x - r, y)
            ..quadraticBezierTo(x, y - r * 1.4, x + r, y),
          line,
        );
      } else if (m == 7) {
        final path = Path();
        for (int i = 0; i < 42; i++) {
          final theta = i * .4 + move, radius = r * i / 42;
          path.lineTo(
            x + radius * math.cos(theta),
            y + radius * math.sin(theta),
          );
          if (i == 0) {
            path.reset();
            path.moveTo(x, y);
          }
        }
        c.drawPath(path, line..strokeWidth = 3);
        line.strokeWidth = 5;
      } else {
        c.drawCircle(Offset(x + move * 3, y), r, dark);
        c.drawCircle(
          Offset(x + move * 3 - r * .3, y - r * .35),
          r * .32,
          Paint()..color = white,
        );
      }
    }
    if (m == 5 || m == 6) {
      c.drawCircle(Offset(0, my + 5), m == 5 ? 12 + 4 * move : 7, dark);
    } else {
      final mouth = Path()
        ..moveTo(-w, my)
        ..quadraticBezierTo(0, my + w * .47, w, my)
        ..quadraticBezierTo(
          0,
          my + w * (m == 2 ? 1.4 + move * .3 : .90),
          -w,
          my,
        );
      c.drawPath(mouth, dark);
      if (m == 4 || m == 2)
        c.drawOval(
          Rect.fromCenter(
            center: Offset(0, my + w * .38),
            width: w * .85,
            height: m == 4 ? 30 + 8 * move : 12,
          ),
          Paint()..color = const Color(0xffff5488),
        );
    }
    c.restore();
  }
}
