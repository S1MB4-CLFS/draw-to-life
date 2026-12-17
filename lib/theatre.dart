part of 'native.dart';

const _parts = ['Head', 'L hand', 'R hand', 'L foot', 'R foot'];
const _features = ['Left eye', 'Right eye', 'Mouth'];
const _dots = [
  sun,
  Color(0xffffa6c6),
  Color(0xff89d5ff),
  Color(0xff8bf0bd),
  Color(0xffceb3ff),
];
const _lilac = Color(0xffe8e0ff);
const _mint = Color(0xffbdf1dc);

class _Setup {
  final List<int> mix;
  final int expression;
  final FaceFit? face;
  final List<Offset> defaults;
  List<Offset>? pins;
  int selected = 0;
  _Setup(Drawing art, Puppet puppet, this.expression, bool flat)
    : mix = List.of(art.mix),
      pins = art.pins?.toList(),
      defaults = flat ? puppet.detected : pageDots,
      face = expression == 0
          ? null
          : art.fit?.copy() ?? puppet.suggestFace(art.pins);
  List<Offset> get points => face?.points ?? pins ?? defaults;
  void place(Offset p) {
    if (face == null) pins ??= List.of(defaults);
    points[selected] = Offset(p.dx.clamp(0.0, 480.0), p.dy.clamp(0.0, 480.0));
  }

  List<String> get options => [
    'Still',
    ...(selected == 0
        ? ['Nod', 'Shake']
        : selected < 3
        ? ['Wave', 'Swing']
        : ['Kick', 'Step']),
  ];
}

class _Markers extends StatefulWidget {
  final _Setup setup;
  final VoidCallback changed;
  const _Markers(this.setup, this.changed);
  @override
  State<_Markers> createState() => _MarkerState();
}

class _MarkerState extends State<_Markers> {
  int? pointer;
  Offset? start;
  Offset? origin;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, c) {
      final d = widget.setup, scale = c.maxWidth / 480;
      final labels = d.face == null ? _parts : _features;
      final diameter = d.face == null
          ? (c.maxWidth * .105).clamp(24.0, 42.0)
          : (d.face!.across.distance * scale * .72).clamp(18.0, 34.0);
      // One listener keeps tracking a pen after it leaves its original dot.
      // Selecting a part in the panel and tapping the paper also places it.
      return Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (e) {
          if (pointer != null) return;
          pointer = e.pointer;
          double best = math.max(20.0, diameter * .68);
          int? near;
          for (final (i, p) in d.points.indexed) {
            final dist = (p * scale - e.localPosition).distance;
            if (dist < best || (dist == best && i == d.selected)) {
              best = dist;
              near = i;
            }
          }
          start = e.localPosition;
          if (near != null) {
            d.selected = near;
          } else {
            d.place(e.localPosition / scale);
          }
          origin = d.points[d.selected];
          widget.changed();
        },
        onPointerMove: (e) {
          if (e.pointer != pointer) return;
          d.place(origin! + (e.localPosition - start!) / scale);
          widget.changed();
        },
        onPointerUp: (e) {
          if (e.pointer == pointer) pointer = null;
        },
        onPointerCancel: (e) {
          if (e.pointer == pointer) pointer = null;
        },
        child: Stack(
          clipBehavior: Clip.hardEdge,
          fit: StackFit.expand,
          children: [
            if (d.face != null) CustomPaint(painter: _Outlines(d.face!)),
            for (final (i, p) in d.points.indexed)
              Positioned(
                left: p.dx * scale - diameter / 2,
                top: p.dy * scale - diameter / 2,
                width: diameter,
                height: diameter,
                child: Semantics(
                  label: 'Drag ${labels[i]}',
                  selected: d.selected == i,
                  child: Center(
                    child: Container(
                      key: ValueKey('pin$i'),
                      width: diameter,
                      height: diameter,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _dots[i].withValues(alpha: .84),
                        border: Border.all(
                          color: d.selected == i ? grape : ink,
                          width: d.selected == i ? 3 : 1.7,
                        ),
                        boxShadow: const [
                          BoxShadow(color: Colors.white70, spreadRadius: 1.6),
                        ],
                      ),
                      child: Center(
                        child: d.face == null
                            ? Text('${i + 1}', style: textStyle)
                            : Icon(
                                i < 2
                                    ? Icons.visibility
                                    : Icons.sentiment_very_satisfied,
                                color: ink,
                                size: diameter * .57,
                              ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}

class _Outlines extends CustomPainter {
  final FaceFit fit;
  _Outlines(this.fit);
  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.scale(size.width / 480);
    for (final (i, p) in fit.points.indexed) {
      final r = fit.radii(i);
      c.save();
      c.translate(p.dx, p.dy);
      c.rotate(fit.across.direction);
      final oval = Rect.fromCenter(
        center: Offset.zero,
        width: 2 * r.width,
        height: 2 * r.height,
      );
      c.drawOval(
        oval,
        Paint()
          ..color = grape
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
      c.restore();
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_Outlines old) => true;
}

// Keep every preset on screen, including on phones without a scroll hint.
class _ChoiceRow extends StatelessWidget {
  final List<String> items;
  final int selected;
  final ValueChanged<int> choose;
  final bool markers;
  final List<int>? activeMoves;
  final double height;
  const _ChoiceRow(
    this.items,
    this.selected,
    this.choose, {
    this.markers = false,
    this.activeMoves,
    this.height = 42,
  });
  String _moveName(int i) {
    if (activeMoves == null || activeMoves![i] == 0) return '';
    final options = i == 0
        ? const ['Nod', 'Shake']
        : i < 3
        ? const ['Wave', 'Swing']
        : const ['Kick', 'Step'];
    return ' · ${options[activeMoves![i] - 1]}';
  }

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (i, label) in items.indexed) ...[
        if (i > 0) const SizedBox(width: 4),
        Expanded(
          child: Semantics(
            button: true,
            selected: i == selected,
            child: Material(
              color: markers
                  ? _dots[i]
                  : i == selected
                  ? grape
                  : white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
                side: BorderSide(
                  width: markers && i == selected ? 2.5 : 1.3,
                  color: i == selected ? grape : const Color(0xffc6c5d8),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => choose(i),
                child: SizedBox(
                  height: height,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (markers && items.length == 5)
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '${i + 1}${_moveName(i)}',
                              style: textStyle.copyWith(
                                fontSize: 12.5,
                                height: 1.12,
                              ),
                            ),
                          ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            label,
                            style: textStyle.copyWith(
                              fontSize: 14,
                              height: 1.25,
                              color: i == selected && !markers ? white : ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ],
  );
}

// Six visual choices per row. The artwork is also the touch target.
class _FeatureSwatch extends CustomPainter {
  final int kind;
  final bool eyes;
  _FeatureSwatch(this.kind, this.eyes);
  @override
  void paint(Canvas c, Size size) {
    c.translate(size.width / 2, size.height / 2);
    if (eyes) {
      c.scale(math.min(size.width / 72, size.height / 45));
      for (final side in [-1, 1]) {
        c.save();
        c.translate(side * 17.0, 0);
        paintEye(c, kind, side, .5);
        c.restore();
      }
    } else {
      c.scale(math.min(size.width / (kind == 5 ? 114 : 78), size.height / 59));
      c.translate(0, kind == 3 ? -12 : -4);
      paintMouth(c, kind, .48);
    }
  }

  @override
  bool shouldRepaint(_FeatureSwatch old) =>
      kind != old.kind || eyes != old.eyes;
}

class _FeatureStrip extends StatelessWidget {
  final bool eyes;
  final int selected;
  final ValueChanged<int> choose;
  const _FeatureStrip(this.eyes, this.selected, this.choose);
  @override
  Widget build(BuildContext context) {
    final options = eyes ? eyeTypes : mouthTypes;
    return Row(
      children: [
        for (final (index, label) in options.indexed) ...[
          if (index > 0) const SizedBox(width: 4),
          Expanded(
            child: Semantics(
              selected: selected == index + 1,
              button: true,
              child: Tooltip(
                message: '$label ${eyes ? "eyes" : "mouth"}',
                child: Material(
                  color: selected == index + 1 ? _lilac : white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      width: selected == index + 1 ? 2.4 : 1.25,
                      color: selected == index + 1
                          ? grape
                          : const Color(0xffc6c5d8),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => choose(index + 1),
                    child: SizedBox(
                      height: 43,
                      child: CustomPaint(
                        painter: _FeatureSwatch(index + 1, eyes),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
