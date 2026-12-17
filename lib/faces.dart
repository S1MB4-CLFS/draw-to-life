part of 'page.dart';

// The palette and the stage use exactly the same paths. Styles in saved
// drawings are one-based, with zero reserved for following a preset.
const eyeTypes = ['Round', 'Happy', 'Wink', 'Hearts', 'Stars', 'Dizzy'];
const mouthTypes = ['Smile', 'Grin', 'Tongue', 'Wow', 'Puff', 'Fangs'];
int eyeOf(int preset) => switch (preset) {
  2 => 2,
  3 => 3,
  7 => 6,
  _ => 1,
};
int mouthOf(int preset) => switch (preset) {
  2 => 2,
  4 => 3,
  5 => 4,
  6 => 5,
  _ => 1,
};
const berry = Color(0xffff5285), blush = Color(0xffffaec7);
Paint _fill(Color color) => Paint()..color = color;
Paint _line(double width, [Color color = ink]) => Paint()
  ..color = color
  ..strokeWidth = width
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

void paintEye(Canvas c, int kind, int side, double t, {bool frame = false}) {
  final phase = math.sin(2 * math.pi * t);
  final closed =
      kind == 2 ||
      (kind == 3 && side >= 0) ||
      (t > .935 && t < .995 && kind != 6);
  if (frame && !closed) {
    c.drawCircle(Offset.zero, 17.6, _fill(white));
    c.drawCircle(Offset.zero, 17.6, _line(2.5));
  }
  if (closed) {
    c.drawPath(
      Path()
        ..moveTo(-11, 3)
        ..quadraticBezierTo(0, -12, 11, 3),
      _line(4.7),
    );
    return;
  }
  switch (kind) {
    case 4:
      c.save();
      c.scale(.96 + .09 * phase);
      final heart = Path()
        ..moveTo(0, 12.8)
        ..cubicTo(-25, -4, -8, -18, 0, -7)
        ..cubicTo(8, -18, 25, -4, 0, 12.8)
        ..close();
      c.drawPath(heart, _fill(berry));
      c.drawPath(heart, _line(2.3));
      c.drawCircle(const Offset(-6, -5), 2.3, _fill(white));
      c.restore();
    case 5:
      c.save();
      c.rotate(phase * .18);
      final star = Path()
        ..addPolygon([
          for (var j = 0; j < 10; j++)
            Offset.fromDirection(
              math.pi * j / 5 - math.pi * .5,
              j.isEven ? 14 : 7.5,
            ),
        ], true);
      c.drawPath(star, _fill(sun));
      c.drawPath(star, _line(2.5));
      c.drawCircle(const Offset(-2.5, -2.4), 2.6, _fill(white));
      c.restore();
    case 6:
      c.drawPath(
        Path()..addPolygon([
          for (int i = 0; i < 60; i++)
            Offset.fromDirection(i * .194 + 2 * math.pi * t, i * .222),
        ], false),
        _line(3.25),
      );
    default:
      c.save();
      c.translate(phase * 2.6, 0);
      c.drawOval(const Rect.fromLTWH(-10.7, -12.3, 21.4, 24.6), _fill(ink));
      c.drawCircle(const Offset(-3.2, -4.8), 3.9, _fill(white));
      c.drawCircle(const Offset(4.1, 4.2), 1.7, _fill(white));
      c.restore();
  }
}

void paintMouth(Canvas c, int kind, double t) {
  final phase = math.sin(t * 2 * math.pi);
  final dark = _fill(ink);
  if (kind == 4 || kind == 5) {
    if (kind == 5) {
      for (final sign in [-1, 1]) {
        c.drawCircle(Offset(sign * 37, 4), 12 + 3.5 * phase, _fill(blush));
      }
    }
    final height = kind == 4 ? 16.0 + 4 * phase : 7.5;
    c.drawOval(
      Rect.fromCenter(
        center: const Offset(0, 4),
        width: kind == 4 ? 23 : 14,
        height: 2 * height,
      ),
      dark,
    );
    c.drawOval(
      Rect.fromCenter(
        center: Offset(0, 4 + height * .48),
        width: kind == 4 ? 13 : 7,
        height: height * .5,
      ),
      _fill(berry),
    );
    return;
  }
  if (kind == 1) {
    c.drawPath(
      Path()
        ..moveTo(-29, -4)
        ..cubicTo(-16, 13 + phase * 3, 16, 13 + phase * 3, 29, -4),
      _line(5.1),
    );
    return;
  }
  final lower = kind == 2 ? 22 + 5 * phase : 20.0;
  final opening = Path()
    ..moveTo(-30, -7)
    ..quadraticBezierTo(0, 1, 30, -7)
    ..cubicTo(28, lower + 5, -28, lower + 5, -30, -7)
    ..close();
  c.drawPath(opening, dark);
  c.save();
  c.clipPath(opening);
  if (kind == 6) {
    for (final side in [-1, 1]) {
      c.drawPath(
        Path()
          ..moveTo(side * 8, -5)
          ..lineTo(side * 15, 10)
          ..lineTo(side * 21, -6)
          ..close(),
        _fill(white),
      );
    }
  } else {
    c.drawPath(
      Path()
        ..moveTo(-24, -9)
        ..quadraticBezierTo(0, 14, 24, -9)
        ..close(),
      _fill(white),
    );
  }
  if (kind != 3) {
    c.drawOval(
      Rect.fromCenter(center: Offset(0, lower), width: 34, height: 22),
      _fill(berry),
    );
  }
  c.restore();
  c.drawPath(opening, _line(3.4));
  if (kind == 3) {
    // An actual protruding tongue: the rounded tip extends well below the
    // opening, with a root, fold and highlights that travel together.
    final tip = 34.0 + 6 * phase, lean = 3.5 * math.cos(2 * math.pi * t);
    final tongue = Path()
      ..moveTo(-15, 10)
      ..quadraticBezierTo(-1, 4, 15, 10)
      ..cubicTo(17, 19, lean + 17, tip, lean, tip)
      ..cubicTo(lean - 17, tip, -17, 19, -15, 10)
      ..close();
    c.drawPath(tongue, _fill(berry));
    c.drawPath(tongue, _line(3.1));
    c.drawPath(
      Path()
        ..moveTo(0, 8)
        ..quadraticBezierTo(lean * .7, 13, lean * .55, tip * .57),
      _line(2.4, const Color(0xffb82259)),
    );
    c.drawPath(
      Path()
        ..moveTo(-10, 16)
        ..quadraticBezierTo(-10, tip * .70, lean - 6, tip - 6),
      _line(3, blush),
    );
  }
}
