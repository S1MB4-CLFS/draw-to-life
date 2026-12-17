part of 'page.dart';

// Storage coordinates are shared with the desktop studio, regardless of zoom.
List<Offset>? readDots(dynamic value, int count) {
  if (value == null) return null;
  if (value is! List || value.length != count) throw const FormatException();
  return value.map((v) {
    if (v is! List ||
        v.length != 2 ||
        v.any((n) => n is! num || !n.isFinite || n < 0 || n > 480))
      throw const FormatException();
    return Offset((v[0] as num).toDouble(), (v[1] as num).toDouble());
  }).toList();
}

List<List<double>>? writeDots(List<Offset>? dots) =>
    dots?.map((p) => [p.dx, p.dy]).toList();

class FaceFit {
  List<Offset> points;
  double size;
  bool cover;
  FaceFit(this.points, {this.size = 100, this.cover = true});
  FaceFit copy() => FaceFit(List.of(points), size: size, cover: cover);
  static FaceFit? read(dynamic value) {
    if (value == null) return null;
    if (value is! Map || value['size'] is! num || value['cover'] is! bool)
      throw const FormatException();
    final size = (value['size'] as num).toDouble();
    final points = readDots(value['points'], 3);
    if (points == null || !size.isFinite || size < 50 || size > 180)
      throw const FormatException();
    return FaceFit(points, size: size, cover: value['cover']);
  }

  Map<String, dynamic> toJson() => {
    'points': writeDots(points),
    'size': size,
    'cover': cover,
  };
  Offset get across => points[1] - points[0];
  Size radii(int i) {
    final span = math.max(10.0, across.distance) * size / 100;
    return Size(span * (i == 2 ? .47 : .253), span * (i == 2 ? .23 : .29));
  }
}

const pageDots = [
  Offset(240, 144),
  Offset(91, 302),
  Offset(389, 302),
  Offset(173, 413),
  Offset(307, 413),
];
List<Offset> autoDots(Rect rect, bool template) {
  if (template) return List.of(pageDots);
  return [
    for (final p in const [
      Offset(.5, .21),
      Offset(.12, .53),
      Offset(.88, .53),
      Offset(.32, .88),
      Offset(.68, .88),
    ])
      Offset(rect.left + p.dx * rect.width, rect.top + p.dy * rect.height),
  ];
}

FaceFit autoFace(Rect rect, List<Offset>? pins) {
  final head = (pins ?? autoDots(rect, false)).first;
  final span = math
      .min(60.0, math.min(.146 * rect.width, .154 * rect.height))
      .clamp(12.0, 60.0);
  final cx = head.dx.clamp(span + 3, 477 - span),
      cy = head.dy.clamp(span * .38, 480 - span * .66);
  return FaceFit([
    Offset(cx - span, cy - .38 * span),
    Offset(cx + span, cy - .38 * span),
    Offset(cx, cy + .66 * span),
  ]);
}

bool _inkAt(Uint8List bytes, int x, int y) {
  final k = (y * 960 + x) * 4;
  return bytes[k] < 250 || bytes[k + 1] < 250 || bytes[k + 2] < 250;
}

// Snap the four suggested extremities to ink. Use the outside edge in the
// arm band and the lowest ink on each side in the leg band. Leave uncertain
// suggestions alone, and never rewrite an edited pin.
List<Offset> locateInk(Uint8List pixels, Rect r) {
  final result = autoDots(r, false);
  final best = List.filled(5, 0.0);
  for (
    int y = math.max(0, (r.top * 2).floor());
    y < math.min(960, r.bottom * 2);
    y += 2
  ) {
    final v = (y / 2 - r.top) / r.height;
    if (v < .26 || (v > .67 && v < .75)) continue;
    for (
      int x = math.max(0, (r.left * 2).floor());
      x < math.min(960, r.right * 2);
      x += 2
    ) {
      if (!_inkAt(pixels, x, y)) continue;
      final u = (x / 2 - r.left) / r.width;
      final hand = v <= .67;
      final i = (hand ? 1 : 3) + (u > .5 ? 1 : 0);
      final score = hand
          ? (u - .5).abs() - .30 * (v - .49).abs() - .25
          : v - .32 * ((u - .5).abs() - .22).abs() - .79;
      if (score > best[i]) {
        best[i] = score;
        result[i] = Offset(x / 2, y / 2);
      }
    }
  }
  final outline = enclosedHead(pixels, result.first, r);
  if (outline != null) result[0] = outline.center;
  return result;
}

Rect? enclosedHead(Uint8List pixels, Offset head, Rect bounds) {
  const n = 240;
  final sx = (head.dx / 2).floor().clamp(0, n - 1),
      sy = (head.dy / 2).floor().clamp(0, n - 1);
  final visited = Uint8List(n * n);
  final queue = <int>[sy * n + sx];
  visited[queue.first] = 1;
  int left = sx, right = sx, top = sy, bottom = sy, area = 0;
  for (int k = 0; k < queue.length; k++) {
    final index = queue[k], x = index % n, y = index ~/ n;
    if (_inkAt(pixels, 4 * x + 2, 4 * y + 2)) continue;
    if (x == 0 || x == n - 1 || y == 0 || y == n - 1) return null;
    area++;
    left = math.min(left, x);
    right = math.max(right, x);
    top = math.min(top, y);
    bottom = math.max(bottom, y);
    if ((bottom - top) * 2 > bounds.height * .56 ||
        (right - left) * 2 > bounds.width * .94)
      return null;
    for (final next in [index - 1, index + 1, index - n, index + n]) {
      if (visited[next] == 0) {
        visited[next] = 1;
        queue.add(next);
      }
    }
  }
  if (area < 18 ||
      (right - left) * 2 < bounds.width * .11 ||
      (bottom - top) * 2 < bounds.height * .065)
    return null;
  return Rect.fromLTRB(
    left * 2.0,
    top * 2.0,
    right * 2.0 + 2,
    bottom * 2.0 + 2,
  ).inflate(4);
}

// A texture is built only when entering the theatre or changing the rig.
// The drawing, including the original face, stays untouched in the editor.
class Puppet {
  final Rect bounds;
  final Image original;
  final Uint8List pixels;
  Mesh? mesh;
  // Estimate pins once per snapshot. Manual placement always wins.
  late final List<Offset> detected = locateInk(pixels, bounds);
  FaceFit suggestFace(List<Offset>? pins) {
    final markers = pins ?? detected;
    final head = enclosedHead(pixels, markers.first, bounds);
    if (head == null) return autoFace(bounds, markers);
    final span = math
        .min(.214 * head.width, .26 * head.height)
        .clamp(6.0, 60.0);
    final centre = head.center;
    return FaceFit([
      for (final side in [-1, 1])
        Offset(centre.dx + side * span, centre.dy - head.height * .093),
      Offset(centre.dx, centre.dy + head.height * .164),
    ]);
  }

  Image? covered;
  Puppet(this.original, this.pixels, this.bounds);
  void dispose() {
    original.dispose();
    covered?.dispose();
  }

  static Future<Puppet> capture(Sheet? page, Drawing art) async {
    final rec = PictureRecorder();
    ArtPainter(page, art).paint(Canvas(rec), const Size.square(960));
    final pic = rec.endRecording();
    final image = await pic.toImage(960, 960);
    pic.dispose();
    final data = await image.toByteData();
    if (data == null) {
      image.dispose();
      throw const FormatException();
    }
    final bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );
    int x0 = 960, x1 = -1, y0 = 960, y1 = -1;
    for (int y = 0, k = 0; y < 960; y++) {
      for (int x = 0; x < 960; x++, k += 4) {
        if (bytes[k] >= 250 && bytes[k + 1] >= 250 && bytes[k + 2] >= 250)
          continue;
        if (x < x0) x0 = x;
        if (x > x1) x1 = x;
        if (y < y0) y0 = y;
        if (y > y1) y1 = y;
      }
    }
    Rect rect = const Rect.fromLTWH(0, 0, 480, 480);
    if (x1 >= x0) {
      rect = Rect.fromCenter(
        center: Offset((x0 + x1 + 1) / 4, (y0 + y1 + 1) / 4),
        width: math.max(24.0, (x1 - x0 + 1) / 2),
        height: math.max(24.0, (y1 - y0 + 1) / 2),
      );
    }
    return Puppet(image, bytes, rect);
  }

  Color sample(FaceFit fit, int i) {
    final radius = fit.radii(i), p = fit.points[i];
    final counts = <int, int>{};
    int best = 0xffffffff, n = 0;
    for (int j = 0; j < 48; j++) {
      final a = math.pi * j / 24;
      final d = Offset(radius.width * math.cos(a), radius.height * math.sin(a));
      final v =
          p +
          Offset.fromDirection(
            d.direction + fit.across.direction,
            d.distance * 1.15,
          );
      final x = (2 * v.dx).round(), y = (2 * v.dy).round();
      if (x < 0 || y < 0 || x >= 960 || y >= 960) continue;
      final k = (y * 960 + x) * 4;
      final color =
          0xff000000 | (pixels[k] << 16) | (pixels[k + 1] << 8) | pixels[k + 2];
      final count = (counts[color] ?? 0) + 1;
      counts[color] = count;
      if (count > n) {
        n = count;
        best = color;
      }
    }
    return Color(best);
  }

  void rig(Sheet? page, Drawing art) {
    final flat = page == null || art.strokes.isNotEmpty;
    // Colouring pages already have separate shapes. Keep them separate even
    // after the user has adjusted the dots.
    mesh = flat
        ? Mesh(bounds, art.pins ?? detected, fit: art.fit, pixels: pixels)
        : null;
    covered?.dispose();
    covered = null;
    final f = art.fit;
    if (mesh == null || art.face == 0 || f == null || !f.cover) return;
    final rec = PictureRecorder();
    final c = Canvas(rec);
    c.drawImage(original, Offset.zero, Paint());
    c.scale(2);
    for (int i = 0; i < 3; i++) {
      final p = f.points[i], r = f.radii(i);
      c.save();
      c.translate(p.dx, p.dy);
      c.rotate(f.across.direction);
      c.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: r.width * 2,
          height: r.height * 2,
        ),
        Paint()..color = sample(f, i),
      );
      c.restore();
    }
    final picture = rec.endRecording();
    covered = picture.toImageSync(960, 960);
    picture.dispose();
  }
}

typedef Pose = ({double angle, double dy});

// Integrate a compact velocity field. Each part has a centre that belongs
// only to it, a soft transition along the limb and zero influence outside.
// Face landmarks and enclosed head outlines also protect the surrounding ink.
class Mesh {
  static const cells = 80, stride = cells + 1, count = stride * stride;
  static final indices = Uint16List.fromList([
    for (int j = 0; j < cells; j++)
      for (int i = 0; i < cells; i++) ...[
        j * stride + i,
        j * stride + i + 1,
        (j + 1) * stride + i,
        j * stride + i + 1,
        (j + 1) * stride + i + 1,
        (j + 1) * stride + i,
      ],
  ]);
  final Rect rect;
  final src = Float32List(2 * count),
      dst = Float32List(2 * count),
      velocity = Float32List(2 * count);
  final weights = Float32List(5 * count);
  late final List<Offset> joints;
  late final List<double> range;
  late final List<Offset> tips;
  late final double clearance;
  late final double step, left, top;
  Mesh(this.rect, List<Offset> pins, {FaceFit? fit, Uint8List? pixels}) {
    final w = rect.width, h = rect.height;
    final side = math.max(w, h) * 1.55;
    step = side / cells;
    left = rect.center.dx - side / 2;
    top = rect.center.dy - side / 2;
    final head = pins.first;
    final gap = [
      for (int i = 0; i < 5; i++)
        [
          for (int j = 0; j < 5; j++)
            if (i != j) (pins[i] - pins[j]).distance,
        ].reduce(math.min),
    ];
    final neck = Offset(head.dx, math.min(head.dy + .16 * h, rect.bottom));
    // Use the actual head and foot positions to estimate the torso centre.
    final hips = Offset((pins[3].dx + pins[4].dx) / 2, rect.top + .68 * h);
    final chest = Offset.lerp(neck, hips, .24)!;
    joints = [
      neck,
      for (int i = 1; i <= 2; i++)
        Offset(chest.dx + (pins[i].dx - chest.dx) * .34, chest.dy),
      for (int i = 3; i <= 4; i++)
        Offset(hips.dx + (pins[i].dx - hips.dx) * .36, hips.dy),
    ];
    double smooth(double t) {
      t = t.clamp(0.0, 1.0);
      return t * t * (3 - 2 * t);
    }

    // A closed outline is common in stick figures. Flood only the small
    // enclosed area at the head dot, never the white outside of the page.
    final enclosed = pixels == null ? null : enclosedHead(pixels, head, rect);
    final defaultR = math.min(.233 * h, .30 * w);
    final radius = math.max(step, math.min(.75 * gap[0], defaultR));
    final face = fit?.points;
    final pad = fit == null
        ? 0.0
        : math.min(
            .13 * h,
            math.max(1.6 * step, fit.across.distance * .32 * fit.size / 100),
          );
    final box = face == null
        ? null
        : Rect.fromPoints(face.first, face[1])
              .expandToInclude(Rect.fromCircle(center: face[2], radius: 0))
              .inflate(pad);
    double headWeight(Offset point, double range) {
      double d = (point - head).distance - radius;
      // Use the measured head bounds as additional evidence, even if the
      // user hasn't placed the mouth or if a hand is raised beside the head.
      for (final area in [enclosed, box]) {
        if (area == null) continue;
        final x = (point.dx - area.center.dx).abs() - area.width / 2;
        final y = (point.dy - area.center.dy).abs() - area.height / 2;
        d = math.min(d, math.max(x, y));
      }
      return 1 - smooth((d - step * 1.45) / range);
    }

    tips = List.of(pins);
    clearance = radius + step * 3.4;
    range = [
      .85,
      for (int i = 1; i < 5; i++)
        i > 2
            ? .63
            : math.min(
                .35,
                math.max(
                  .16,
                  .74 *
                      ((pins[i] - head).distance - radius) /
                      (pins[i] - joints[i]).distance.clamp(1.0, 480.0),
                ),
              ),
    ];
    for (int k = 0; k < count; k++) {
      final x = left + (k % stride) * step, y = top + (k ~/ stride) * step;
      final p = Offset(x, y);
      src[k * 2] = x * 2;
      src[k * 2 + 1] = y * 2;
      final distances = [for (final pin in pins) (p - pin).distance];
      final fixedHead = headWeight(p, math.max(step * 2.4, .065 * h));
      double sum = 0;
      for (int i = 0; i < 5; i++) {
        final d = distances[i];
        var nearest = double.infinity;
        for (int j = 0; j < 5; j++) {
          if (j != i) nearest = math.min(nearest, distances[j]);
        }
        // A dot placed by hand takes precedence in its immediate vicinity.
        final core = math.max(step * 1.5, gap[i] * .10);
        final own = 1 - smooth((d - core) / math.max(2 * step, .12 * gap[i]));
        double weight;
        if (i == 0) {
          weight = fixedHead;
          for (var j = 1; j < 5; j++) {
            weight *= smooth(
              (distances[j] - math.max(step * 1.5, .1 * gap[j])) /
                  math.max(2 * step, .12 * gap[j]),
            );
          }
        } else {
          final limb = pins[i] - joints[i];
          final len = math.max(3 * step, limb.distance);
          final along =
              ((p.dx - joints[i].dx) * limb.dx +
                  (p.dy - joints[i].dy) * limb.dy) /
              (len * len);
          final cross =
              ((p.dx - joints[i].dx) * limb.dy -
                      (p.dy - joints[i].dy) * limb.dx)
                  .abs() /
              len;
          final band = math.max(
            3 * step,
            math.min(.175 * rect.longestSide, gap[i] * .52),
          );
          // Leave room for the tip to sweep an arc without squeezing down
          // to a hairline at the original rectangle's edge.
          final sweep = math.min(.77 * len, band * 1.28);
          final taper =
              smooth((along + .12) / .69) *
              (1 - smooth((cross - sweep) / (.85 * band)));
          final local = 1 - smooth((d - .62 * band) / (1.1 * band));
          // A nearby outline creates a hard stop at the face. Do not
          // squeeze free tips just because they pass close to a corner.
          weight = math.max(taper, local) * (1 - fixedHead);
          weight =
              math.max(own, weight) *
              (1 - smooth((d - .86 * len) / (.78 * len + band)));
        }
        // The nearest other pin has its own protected zone. At a tie,
        // divide the transition rather than letting displacements add.
        weight *= smooth((nearest - 1.42 * step) / math.max(step, d * .88));
        if (i > 0 && i < 3 && y > hips.dy)
          weight *= math.max(own, 1 - smooth((y - hips.dy) / (.10 * h)));
        if (i > 2 && y < hips.dy)
          weight *= math.max(own, 1 - smooth((hips.dy - y) / (.10 * h)));
        weights[k * 5 + i] = weight;
        sum += weight;
      }
      if (sum > 1) for (int i = 0; i < 5; i++) weights[k * 5 + i] /= sum;
    }
  }
  double interpolate(Float32List v, int l, double a, double b) {
    final m = l + stride * 2;
    final x = v[l] + a * (v[l + 2] - v[l]), y = v[m] + a * (v[m + 2] - v[m]);
    return x + (y - x) * b;
  }

  Offset project(Offset p) {
    final u = (p.dx - left) / step, v = (p.dy - top) / step;
    if (u < 0 || v < 0 || u >= cells || v >= cells) return p;
    final i = u.floor(), j = v.floor(), l = (j * stride + i) * 2;
    return Offset(
      interpolate(dst, l, u - i, v - j),
      interpolate(dst, l + 1, u - i, v - j),
    );
  }

  void update(List<Pose> poses) {
    final angles = [for (int i = 0; i < 5; i++) poses[i].angle * range[i]];
    // Redirect the inward component of a raised hand around the head so a
    // narrow stroke cannot get squeezed against the stationary face.
    final correction = List.filled(5, Offset.zero);
    for (int i = 1; i <= 2; i++) {
      final radial = tips[i] - tips[0];
      final arm = tips[i] - joints[i];
      final distance = radial.distance;
      if (distance <= 0) continue;
      final normal = radial / distance;
      final towards = angles[i] * (normal.dx * arm.dy - normal.dy * arm.dx);
      final safe = math.max(0.0, (distance - clearance) * .46);
      if (towards > safe) correction[i] = normal * (towards - safe);
    }
    for (int k = 0; k < count; k++) {
      final x = src[2 * k] / 2, y = src[2 * k + 1] / 2;
      double dx = 0, dy = 0;
      for (int i = 0; i < 5; i++) {
        final w = weights[k * 5 + i];
        if (w == 0) continue;
        dx += w * (correction[i].dx - angles[i] * (y - joints[i].dy));
        dy +=
            w *
            (correction[i].dy +
                angles[i] * (x - joints[i].dx) +
                poses[i].dy * rect.height / 405);
      }
      velocity[k * 2] = dx / (step * 8);
      velocity[k * 2 + 1] = dy / (step * 8);
    }
    for (int k = 0; k < count; k++) {
      double u = (k % stride).toDouble(), v = (k ~/ stride).toDouble();
      for (int n = 0; n < 8; n++) {
        if (u < 0 || v < 0 || u >= cells || v >= cells) break;
        final i = u.floor(), j = v.floor(), l = (j * stride + i) * 2;
        final a = u - i, b = v - j;
        u += interpolate(velocity, l, a, b);
        v += interpolate(velocity, l + 1, a, b);
      }
      dst[2 * k] = left + u * step;
      dst[2 * k + 1] = top + v * step;
    }
  }

  void draw(Canvas c, Image image, List<Pose> poses) {
    update(poses);
    final vertices = Vertices.raw(
      VertexMode.triangles,
      dst,
      textureCoordinates: src,
      indices: indices,
    );
    final shader = ImageShader(
      image,
      TileMode.decal,
      TileMode.decal,
      Float64List.fromList([1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]),
      filterQuality: FilterQuality.low,
    );
    c.drawVertices(vertices, BlendMode.srcOver, Paint()..shader = shader);
    vertices.dispose();
    shader.dispose();
  }
}
