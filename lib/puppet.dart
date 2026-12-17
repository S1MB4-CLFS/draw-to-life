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

// A texture is built only when entering the theatre or changing the rig.
// The drawing, including the original face, stays untouched in the editor.
class Puppet {
  final Rect bounds;
  final Image original;
  final Uint8List pixels;
  Mesh? mesh;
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
    mesh = flat || art.pins != null
        ? Mesh(bounds, art.pins ?? autoDots(bounds, false))
        : null;
    covered?.dispose();
    covered = null;
    final f = art.fit;
    if (mesh == null || art.face == 0) return;
    if (flat && (f == null || !f.cover)) return;
    final rec = PictureRecorder();
    final c = Canvas(rec);
    if (!flat) {
      ArtPainter(
        page,
        art,
        hideFeatures: true,
      ).paint(c, const Size.square(960));
    } else if (f != null) {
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
    }
    final picture = rec.endRecording();
    covered = picture.toImageSync(960, 960);
    picture.dispose();
  }
}

typedef Pose = ({double angle, double dy});

// Advect a regular grid using a smooth local velocity field. Only the first
// five anchors move. The other four anchor the middle of the character.
// The same forward map moves facial landmarks, including after a head nod.
class Mesh {
  static const cells = 64, stride = cells + 1, count = stride * stride;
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
  late final double step, left, top;
  Mesh(this.rect, List<Offset> pins) {
    final w = rect.width, h = rect.height;
    final side = math.max(w, h) * 1.55;
    step = side / cells;
    left = rect.center.dx - side / 2;
    top = rect.center.dy - side / 2;
    Offset at(double x, double y) => rect.center + Offset(x * w, y * h);
    joints = [
      at(0, -.13),
      at(-.18, -.07),
      at(.18, -.07),
      at(-.09, .2),
      at(.09, .2),
    ];
    final anchors = [
      ...pins,
      at(0, .03),
      at(0, .17),
      at(-.11, .06),
      at(.11, .06),
    ];
    final width = math.max(w, .28 * side), height = math.max(h, .28 * side);
    for (int k = 0; k < count; k++) {
      final x = left + (k % stride) * step, y = top + (k ~/ stride) * step;
      src[k * 2] = x * 2;
      src[k * 2 + 1] = y * 2;
      double sum = 0;
      for (int i = 0; i < anchors.length; i++) {
        final u = (x - anchors[i].dx) / width, v = (y - anchors[i].dy) / height;
        final r = u * u + v * v + .009, weight = 1 / (r * r);
        sum += weight;
        if (i < 5) weights[k * 5 + i] = weight;
      }
      for (int i = 0; i < 5; i++) weights[k * 5 + i] /= sum;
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
    final angles = [
      for (int i = 0; i < 5; i++)
        poses[i].angle *
            (i == 0
                ? .85
                : i < 3
                ? .35
                : .63),
    ];
    for (int k = 0; k < count; k++) {
      final x = src[2 * k] / 2, y = src[2 * k + 1] / 2;
      double dx = 0, dy = 0;
      for (int i = 0; i < 5; i++) {
        final w = weights[k * 5 + i];
        dx -= w * angles[i] * (y - joints[i].dy);
        dy +=
            w *
            (angles[i] * (x - joints[i].dx) + poses[i].dy * rect.height / 405);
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
