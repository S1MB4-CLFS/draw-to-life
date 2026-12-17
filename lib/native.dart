import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'page.dart';
import 'png.dart';
import 'package:flutter/foundation.dart' show compute;

const textStyle = TextStyle(
  color: ink,
  fontWeight: FontWeight.w800,
  fontSize: 15,
);
const outline = BorderSide(width: 2, color: ink);
const gap = SizedBox(height: 7, width: 7);

class NativeStudio extends StatefulWidget {
  const NativeStudio({super.key});
  @override
  State<NativeStudio> createState() => _Studio();
}

class _Studio extends State<NativeStudio> with SingleTickerProviderStateMixin {
  List<Sheet> pages = [];
  Drawing art = Drawing();
  List<Map> gallery = [];
  late final AnimationController clock;
  int color = colours.first, mode = 0;
  double width = 8, scale = 1, unit = 1;
  Offset offset = Offset.zero;
  final pointers = <int, Offset>{};
  double gap0 = 1, scale0 = 1;
  Offset point0 = Offset.zero;
  bool zooming = false, playing = false, saving = false, modified = false;
  int? pen;
  Stroke? stroke;
  final undo = <({VoidCallback back, VoidCallback forward})>[],
      redo = <({VoidCallback back, VoidCallback forward})>[];
  File? file;
  String? lastState;
  Sheet? get sheet =>
      art.model == null || pages.isEmpty ? null : pages[art.model!];
  @override
  void initState() {
    super.initState();
    clock = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    init();
  }

  Future<void> init() async {
    try {
      final dir = await io.invokeMethod<String>('folder');
      if (dir == null) throw const FileSystemException();
      final f = File('$dir/gallery-v1.json');
      final saved = await f.exists()
          ? List<Map>.from(jsonDecode(await f.readAsString()))
          : <Map>[];
      if (mounted)
        setState(() {
          file = f;
          gallery = saved;
        });
    } catch (_) {
      note('Storage unavailable. Use Keep PNG.');
    }
    try {
      final book = await loadPages();
      if (mounted) setState(() => pages = book);
    } catch (_) {
      note('The colouring book could not open.');
    }
  }

  @override
  void dispose() {
    clock.dispose();
    art.background?.dispose();
    super.dispose();
  }

  void note(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(text), duration: const Duration(seconds: 2)),
      );
  }

  Future<bool> confirm(String title, String action) async =>
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Go back'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;
  Future<void> replace(Drawing next, {bool imported = false}) async {
    if (!mounted ||
        (modified && !await confirm('Leave your unsaved changes?', 'Leave')) ||
        !mounted) {
      next.background?.dispose();
      return;
    }
    art.background?.dispose();
    setState(() {
      clock.stop();
      playing = false;
      art = next;
      mode = next.model == null ? 0 : 1;
      if (mode == 1) color = colours[4];
      undo.clear();
      redo.clear();
      stroke = null;
      resetZoom();
      modified = imported;
      lastState = null;
    });
  }

  void resetZoom() {
    scale = 1;
    offset = Offset.zero;
    zooming = false;
    pointers.clear();
    pen = null;
  }

  void record(VoidCallback back, VoidCallback forward) {
    forward();
    undo.add((back: back, forward: forward));
    redo.clear();
    modified = true;
  }

  Offset world(Offset p) => (p - offset) / scale;
  Offset clampPoint(Offset p) =>
      Offset(p.dx.clamp(0.0, 480.0), p.dy.clamp(0.0, 480.0));
  void startPair() {
    final a = pointers.values.first, b = pointers.values.elementAt(1);
    gap0 = math.max(1, (a - b).distance);
    point0 = world((a + b) / 2);
    scale0 = scale;
    zooming = true;
    stroke = null;
  }

  void down(PointerDownEvent e) {
    if (playing || saving || (art.model != null && sheet == null)) return;
    final stylus =
        e.kind == ui.PointerDeviceKind.stylus ||
        e.kind == ui.PointerDeviceKind.invertedStylus;
    if (stylus) {
      pointers.clear();
      stroke = null;
      zooming = false;
      pen = e.pointer;
    }
    if (pen != null && e.pointer != pen) return;
    final p = e.localPosition / unit;
    pointers[e.pointer] = p;
    if (pointers.length >= 2) {
      setState(startPair);
      return;
    }
    if (zooming) return;
    if (mode != 1 || sheet == null)
      setState(
        () => stroke = Stroke(
          mode == 2 || e.kind == ui.PointerDeviceKind.invertedStylus
              ? 0xffffffff
              : color,
          width,
          [clampPoint(world(p))],
        ),
      );
  }

  void drag(PointerMoveEvent e) {
    if (!pointers.containsKey(e.pointer)) return;
    final p = e.localPosition / unit;
    pointers[e.pointer] = p;
    if (zooming) {
      if (pointers.length < 2) return;
      final a = pointers.values.first, b = pointers.values.elementAt(1);
      setState(() {
        scale = (scale0 * (a - b).distance / gap0).clamp(1.0, 8.0);
        final low = 480 * (1 - scale);
        final next = (a + b) / 2 - point0 * scale;
        offset = Offset(next.dx.clamp(low, 0.0), next.dy.clamp(low, 0.0));
      });
      return;
    }
    if (stroke != null)
      setState(() => stroke!.points.add(clampPoint(world(p))));
  }

  void up(PointerEvent e) {
    if (pointers.remove(e.pointer) == null) return;
    if (e.pointer == pen) pen = null;
    setState(() {
      if (zooming) {
        if (pointers.length >= 2) startPair();
        if (pointers.isEmpty) zooming = false;
        return;
      }
      final line = stroke;
      stroke = null;
      if (e is PointerCancelEvent) return;
      if (line != null) {
        record(() => art.strokes.removeLast(), () => art.strokes.add(line));
      } else if (mode == 1) {
        final index = sheet?.hit(world(e.localPosition / unit));
        if (index == null) return;
        final key = index.toString(), old = art.tints[key], v = hex(color);
        record(() {
          if (old == null) {
            art.tints.remove(key);
          } else {
            art.tints[key] = old;
          }
        }, () => art.tints[key] = v);
      }
    });
  }

  Future<Uint8List> png({int size = 960}) async {
    final recorder = ui.PictureRecorder();
    ArtPainter(
      sheet,
      art,
    ).paint(Canvas(recorder), Size.square(size.toDouble()));
    final picture = recorder.endRecording();
    final im = await picture.toImage(size, size);
    final data = await im.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    im.dispose();
    picture.dispose();
    if (data == null) throw const FormatException();
    return compute(encodeDrawing, {
      'width': size,
      'height': size,
      'pixels': data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    });
  }

  Future<void> persist(List<Map> rows) async {
    final target = file;
    if (target == null) throw const FileSystemException();
    final tmp = File('${target.path}.next');
    await tmp.writeAsString(jsonEncode(rows), flush: true);
    await tmp.rename(target.path);
    if (mounted) setState(() => gallery = rows);
  }

  Future<void> save() async {
    if (saving) return;
    if (art.model != null && sheet == null) {
      note('Opening the colouring book…');
      return;
    }
    if (art.blank) {
      note('Draw something first!');
      return;
    }
    setState(() => saving = true);
    try {
      final flat = art.strokes.isNotEmpty || sheet == null;
      final model = flat ? null : art.model;
      final state = {
        'model': model,
        'tints': flat ? {} : Map.of(art.tints),
        'pins': null,
        'mix': List.of(art.mix),
        'faceKind': art.face,
        'faceFit': flat && art.face != 0
            ? {
                'points': [
                  [192, 180],
                  [288, 180],
                  [240, 243],
                ],
                'size': 100,
                'cover': false,
              }
            : null,
        'still': art.move == 0,
      };
      final item = <String, dynamic>{
        ...state,
        'set': jsonEncode(state),
        'm': math.max(0, art.move - 1),
        'theme': 0,
        'idea': 0,
      };
      if (flat)
        item['pic'] = 'data:image/png;base64,${base64Encode(await png())}';
      final stamp = jsonEncode(item);
      if (lastState != stamp) {
        final random = math.Random.secure();
        item['id'] = List.generate(
          16,
          (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
        ).join();
        item['at'] = DateTime.now().millisecondsSinceEpoch;
        final duplicate = gallery.any(
          (other) =>
              other['model'] == model &&
              other['pic'] == item['pic'] &&
              other['m'] == item['m'] &&
              other['set'] == item['set'],
        );
        if (!duplicate) await persist([item, ...gallery]);
        lastState = stamp;
      }
      modified = false;
      note('Saved! Find it in My art.');
    } catch (_) {
      note('Could not save. Try Keep PNG.');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> export(bool backup) async {
    try {
      final text = backup
          ? jsonEncode({'format': 'draw-to-life/1', 'pictures': gallery})
          : base64Encode(await png());
      if (text.length > 24 * 1024 * 1024) {
        note('Over 24 MB. Save individual PNGs instead.');
        return;
      }
      await io.invokeMethod('export', {
        'kind': backup ? 'json' : 'png',
        'data': text,
      });
    } catch (_) {
      note('Could not save this file.');
    }
  }

  Future<ui.Image> decodeImage(Uint8List data) async {
    if (data.length < 24 || base64Encode(data.sublist(0, 8)) != 'iVBORw0KGgo=')
      throw const FormatException();
    final info = ByteData.sublistView(data);
    if (info.getUint32(16) > 8192 || info.getUint32(20) > 8192)
      throw const FormatException();
    final width = info.getUint32(16), height = info.getUint32(20);
    if (width == 960 && height == 960) {
      final pixels = await compute(readDrawing, data);
      if (pixels != null) {
        final ready = Completer<ui.Image>();
        ui.decodeImageFromPixels(
          pixels,
          960,
          960,
          ui.PixelFormat.rgba8888,
          ready.complete,
        );
        return ready.future;
      }
    }
    final codec = await ui.instantiateImageCodec(
      data,
      targetWidth: width >= height && width > 960 ? 960 : null,
      targetHeight: height > width && height > 960 ? 960 : null,
      allowUpscaling: false,
    );
    final image = (await codec.getNextFrame()).image;
    codec.dispose();
    return image;
  }

  Future<Drawing> row(Map r) async {
    final model = r['model'] as int?;
    if (model != null && (model < 0 || model >= 64))
      throw const FormatException();
    final drawing = Drawing(model: model);
    if (model == null) {
      final s = r['pic'] as String;
      if (!s.startsWith('data:image/png;base64,'))
        throw const FormatException();
      drawing.background = await decodeImage(base64Decode(s.substring(22)));
    } else if (r['pic'] != null) {
      throw const FormatException();
    }
    for (final e in Map<String, String>.from(r['tints']).entries) {
      if (!RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(e.value) ||
          int.tryParse(e.key) == null)
        throw const FormatException();
      drawing.tints[e.key] = e.value;
    }
    final m = r['m'] as int;
    drawing.face = r['faceKind'] as int;
    drawing.mix = List<int>.from(r['mix']);
    if (drawing.face < 0 ||
        drawing.face >= expressions.length ||
        m < 0 ||
        m > 8 ||
        drawing.mix.length != 5 ||
        drawing.mix.any((v) => v < 0 || v > 2) ||
        r['at'] is! int ||
        !RegExp(r'^[0-9a-f]{32}$').hasMatch(r['id'] as String))
      throw const FormatException();
    drawing.move = r['still'] == true ? 0 : m + 1;
    return drawing;
  }

  Future<void> importFile(bool backup) async {
    try {
      final data = await io.invokeMethod<Uint8List>(
        'import',
        backup ? 'json' : 'png',
      );
      if (data == null) return;
      if (!backup) {
        final picture = Drawing()..background = await decodeImage(data);
        await replace(picture, imported: true);
        return;
      }
      final decoded = jsonDecode(utf8.decode(data));
      if (decoded['format'] != 'draw-to-life/1') throw const FormatException();
      final ids = gallery.map((r) => r['id']).toSet();
      final batch = <Map>[];
      for (final Map r in decoded['pictures']) {
        final checked = await row(r);
        checked.background?.dispose();
        if (ids.add(r['id'])) batch.add(r);
      }
      if (batch.isNotEmpty) await persist([...batch, ...gallery]);
      note(
        batch.isEmpty
            ? 'Already in My art.'
            : 'Restored ${batch.length} drawings!',
      );
    } catch (_) {
      note(
        backup
            ? 'Choose a Draw to Life JSON backup up to 24 MB.'
            : 'Choose a PNG picture.',
      );
    }
  }

  Widget action(
    IconData icon,
    String title,
    VoidCallback? onTap, {
    Color bg = white,
    Color fg = ink,
    bool compact = false,
  }) {
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 21, color: onTap == null ? Colors.grey : fg),
        if (!compact) ...[
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: textStyle.copyWith(
                color: onTap == null ? Colors.grey : fg,
              ),
            ),
          ),
        ],
      ],
    );
    return Tooltip(
      message: title,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          side: compact ? BorderSide.none : outline,
          borderRadius: BorderRadius.circular(14),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            alignment: Alignment.center,
            constraints: const BoxConstraints(minHeight: 42, minWidth: 40),
            padding: EdgeInsets.symmetric(horizontal: compact ? 6 : 11),
            child: content,
          ),
        ),
      ),
    );
  }

  Widget tile(int i, {Map? item}) {
    final n = item == null ? i : item['model'] as int?;
    final pic = item?['pic'] as String?;
    final drawing = Drawing(model: n);
    if (item != null)
      drawing.tints.addAll(Map<String, String>.from(item['tints']));
    return Material(
      color: white,
      shape: RoundedRectangleBorder(
        side: outline,
        borderRadius: BorderRadius.circular(15),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () async {
          Navigator.pop(context);
          try {
            if (item == null) {
              await replace(Drawing(model: n));
            } else {
              await replace(await row(item));
            }
          } catch (_) {
            note('This drawing could not open.');
          }
        },
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(5),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: pic != null
                      ? _Thumbnail(
                          key: ValueKey(item!['id']),
                          data: pic,
                          decode: decodeImage,
                        )
                      : CustomPaint(
                          painter: ArtPainter(
                            n == null || pages.isEmpty ? null : pages[n],
                            drawing,
                          ),
                        ),
                ),
              ),
            ),
            if (item == null)
              Text(
                pages[i].type,
                style: textStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              )
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      item['still'] == true ? 'Still' : moves[item['m'] + 1],
                      style: textStyle,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Delete',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      if (!await confirm('Delete this picture?', 'Delete'))
                        return;
                      if (!mounted) return;
                      Navigator.pop(context);
                      try {
                        await persist([...gallery]..remove(item));
                        lastState = null;
                      } catch (_) {
                        note('Could not delete.');
                      }
                    },
                  ),
                ],
              ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }

  Future<void> library(bool book) async {
    if ((book || gallery.any((item) => item["model"] != null)) &&
        pages.isEmpty) {
      note('Opening the colouring book…');
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: sky,
      builder: (ctx) {
        Widget command(String title, IconData icon, VoidCallback cb) =>
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                cb();
              },
              icon: Icon(icon, size: 18),
              label: Text(title),
            );
        return FractionallySizedBox(
          heightFactor: .92,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(
                        book ? 'Colour in' : 'My art',
                        style: textStyle.copyWith(fontSize: 23),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  if (!book) ...[
                    const Text(
                      'Saved on this device. Back up before uninstalling.',
                    ),
                    Wrap(
                      spacing: 5,
                      children: [
                        command(
                          'Open PNG',
                          Icons.image_outlined,
                          () => importFile(false),
                        ),
                        command(
                          'Keep PNG',
                          Icons.download,
                          () => export(false),
                        ),
                        command(
                          'Back up all',
                          Icons.inventory_2_outlined,
                          () => export(true),
                        ),
                        command(
                          'Restore art',
                          Icons.restore,
                          () => importFile(true),
                        ),
                      ],
                    ),
                  ],
                  gap,
                  if (!book && gallery.isEmpty)
                    const Expanded(
                      child: Center(
                        child: Text(
                          'Tap Save to keep a drawing here.',
                          style: textStyle,
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 176,
                              mainAxisSpacing: 8,
                              crossAxisSpacing: 8,
                              childAspectRatio: .8,
                            ),
                        itemCount: book ? pages.length : gallery.length,
                        itemBuilder: (ctx, i) =>
                            tile(i, item: book ? null : gallery[i]),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget chip(int value, {double size = 33}) {
    final c = Color(value);
    return Semantics(
      label: 'Colour ${hex(value)}',
      button: true,
      selected: color == value,
      child: GestureDetector(
        onTap: () {
          setState(() {
            color = value;
            if (mode == 2) mode = 0;
          });
        },
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: c,
            border: Border.all(
              color: color == value ? ink : Colors.black12,
              width: color == value ? 2.7 : 1,
            ),
          ),
          child: color == value
              ? Icon(
                  Icons.check,
                  size: 19,
                  color: c.computeLuminance() > .43 ? ink : white,
                )
              : null,
        ),
      ),
    );
  }

  Future<void> more() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Text('More colours', style: textStyle),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                for (int l = 0; l < 10; l++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        for (int h = 0; h < 9; h++)
                          Builder(
                            builder: (ctx) {
                              final c = HSLColor.fromAHSL(
                                1,
                                h * 45,
                                h == 8 ? 0 : .86,
                                .06 + l * .098,
                              ).toColor();
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    color = c.toARGB32();
                                    if (mode == 2) mode = 0;
                                  });
                                  Navigator.pop(ctx);
                                },
                                child: Container(
                                  width: MediaQuery.sizeOf(ctx).width < 360
                                      ? 26
                                      : 31,
                                  height: 33,
                                  decoration: BoxDecoration(
                                    color: c,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: Colors.black12),
                                  ),
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget tools() {
    const brushes = [3.0, 8.0, 18.0, 32.0];
    return Container(
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: ink, width: 2),
      ),
      padding: const EdgeInsets.all(6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    for (int i = 0; i < 2; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            for (int j = i * 6; j < i * 6 + 6; j++)
                              chip(colours[j], size: 32),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(
                width: 65,
                child: InkWell(
                  onTap: more,
                  child: Column(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: SweepGradient(
                            colors: [
                              Colors.pink,
                              Colors.orange,
                              Colors.green,
                              Colors.blue,
                              Colors.purple,
                              Colors.pink,
                            ],
                          ),
                        ),
                      ),
                      const Text('More', style: textStyle),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (int i = 0; i < 3; i++)
                action(
                  [
                    Icons.edit_outlined,
                    Icons.format_color_fill,
                    Icons.auto_fix_normal,
                  ][i],
                  ['Pen', 'Fill', 'Eraser'][i],
                  i == 1 && sheet == null
                      ? null
                      : () => setState(() => mode = i),
                  compact: i != 1 || MediaQuery.sizeOf(context).width < 360,
                  bg: i == mode ? const Color(0xffebe1ff) : white,
                ),
              for (final v in brushes)
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() {
                      width = v;
                      if (mode == 1) mode = 0;
                    }),
                    child: Container(
                      alignment: Alignment.center,
                      height: 41,
                      child: Container(
                        width: v * .58 + 4,
                        height: v * .58 + 4,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: v == width ? grape : ink,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget choices(List<String> items, int selected, void Function(int) choose) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (int i = 0; i < items.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: ChoiceChip(
                selected: i == selected,
                showCheckmark: false,
                label: Text(items[i]),
                onSelected: (_) => choose(i),
              ),
            ),
        ],
      ),
    );
  }

  Widget animations() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      choices(
        sheet == null ? moves.sublist(0, 9) : moves,
        art.move,
        (i) => setState(() {
          modified = true;
          art.move = i;
        }),
      ),
      choices(
        expressions,
        art.face,
        (i) => setState(() {
          modified = true;
          art.face = i;
        }),
      ),
      if (art.move == 9 && sheet != null)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (int i = 0; i < 5; i++)
                TextButton(
                  onPressed: () => setState(() {
                    modified = true;
                    art.mix[i] = (art.mix[i] + 1) % 3;
                  }),
                  child: Text(
                    "${['Head', 'L hand', 'R hand', 'L foot', 'R foot'][i]} ${['–', '1', '2'][art.mix[i]]}",
                  ),
                ),
            ],
          ),
        ),
      if (sheet == null)
        const Text(
          'Try a colouring page for moving arms and legs.',
          style: TextStyle(fontSize: 12),
        ),
    ],
  );
  void togglePlay() {
    if (art.blank) {
      note('Draw something first!');
      return;
    }
    setState(() {
      playing = !playing;
      if (playing) {
        if ((art.move == 0 && art.face == 0) ||
            (art.move == 9 && sheet == null)) {
          art.move = 5;
        }
        clock.repeat();
      } else {
        clock.stop();
      }
    });
  }

  Widget paper() => LayoutBuilder(
    builder: (ctx, c) {
      final side = math.max(1.0, math.min(c.maxHeight, c.maxWidth) - 4);
      unit = side / 480;
      return Center(
        child: Container(
          decoration: BoxDecoration(
            color: white,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: ink, width: 2),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: SizedBox.square(
              dimension: side,
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: down,
                onPointerMove: drag,
                onPointerUp: up,
                onPointerCancel: up,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Transform(
                      alignment: Alignment.topLeft,
                      transform: Matrix4.identity()
                        ..translateByDouble(
                          offset.dx * unit,
                          offset.dy * unit,
                          0,
                          1,
                        )
                        ..scaleByDouble(scale, scale, 1, 1),
                      child: AnimatedBuilder(
                        animation: clock,
                        builder: (_, child) => CustomPaint(
                          painter: ArtPainter(
                            sheet,
                            art,
                            playing: playing,
                            t: clock.value,
                          ),
                          foregroundPainter: stroke == null
                              ? null
                              : StrokePreview(stroke!),
                        ),
                      ),
                    ),
                    if (art.blank && stroke == null)
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Transform.rotate(
                              angle: .2,
                              child: const Icon(
                                Icons.draw_rounded,
                                color: grape,
                                size: 56,
                              ),
                            ),
                            const Text(
                              'Draw here!',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: Color(0xff777294),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
  Widget header() => Row(
    children: [
      const Icon(Icons.star_rounded, color: Color(0xffffad17), size: 37),
      const Expanded(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text.rich(
            TextSpan(
              text: 'Draw to ',
              children: [
                TextSpan(
                  text: 'Life',
                  style: TextStyle(color: grape),
                ),
              ],
            ),
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w900,
              letterSpacing: -1,
              color: ink,
            ),
          ),
        ),
      ),
      gap,
      action(
        Icons.folder_open_rounded,
        'My art${gallery.isEmpty ? "" : "  ${gallery.length}"}',
        () => library(false),
        bg: sun,
      ),
    ],
  );
  Widget bar() => Row(
    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    children: [
      action(
        Icons.undo,
        'Undo',
        undo.isEmpty
            ? null
            : () => setState(() {
                final a = undo.removeLast();
                a.back();
                redo.add(a);
                modified = true;
              }),
        compact: true,
      ),
      action(
        Icons.redo,
        'Redo',
        redo.isEmpty
            ? null
            : () => setState(() {
                final a = redo.removeLast();
                a.forward();
                undo.add(a);
                modified = true;
              }),
        compact: true,
      ),
      if (scale > 1)
        action(
          Icons.fit_screen,
          'Fit',
          () => setState(resetZoom),
          compact: true,
          bg: sun,
        ),
      Flexible(
        child: action(
          Icons.palette_outlined,
          'Colour in',
          () => library(true),
          bg: const Color(0xffbdf1dc),
        ),
      ),
      action(
        Icons.note_add_outlined,
        'New',
        () => replace(Drawing()),
        compact: true,
      ),
    ],
  );
  Widget bottom() => Row(
    children: [
      Expanded(
        flex: 2,
        child: action(Icons.save_outlined, 'Save', saving ? null : save),
      ),
      gap,
      Expanded(
        flex: 4,
        child: action(
          playing ? Icons.edit_outlined : Icons.play_arrow_rounded,
          playing ? 'Draw again' : 'Make it move!',
          togglePlay,
          bg: grape,
          fg: white,
        ),
      ),
    ],
  );
  Widget controls() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (!playing) ...[bar(), gap, tools()] else animations(),
      gap,
      bottom(),
      const SizedBox(height: 3),
      const Text(
        'A game idea by Namking ♥',
        style: TextStyle(
          fontSize: 13,
          fontStyle: FontStyle.italic,
          fontWeight: FontWeight.w700,
          color: Color(0xff645980),
        ),
      ),
    ],
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: sky,
    body: SafeArea(
      child: AbsorbPointer(
        absorbing: saving,
        child: Padding(
          padding: const EdgeInsets.all(9),
          child: LayoutBuilder(
            builder: (ctx, c) {
              final wide = c.maxWidth >= 580 && c.maxWidth > c.maxHeight * 1.04;
              if (wide)
                return Row(
                  children: [
                    Expanded(child: paper()),
                    gap,
                    SizedBox(
                      width: math.min(375, c.maxWidth * .48),
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [header(), gap, controls()],
                        ),
                      ),
                    ),
                  ],
                );
              return Column(
                children: [
                  header(),
                  gap,
                  Expanded(child: paper()),
                  gap,
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: c.maxHeight * .52),
                    child: SingleChildScrollView(child: controls()),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}

class StrokePreview extends CustomPainter {
  final Stroke line;
  StrokePreview(this.line);
  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.scale(size.width / 480);
    line.draw(c);
    c.restore();
  }

  @override
  bool shouldRepaint(StrokePreview old) => true;
}

// Retain at most one image per visible tile. Each tile owns its own image.
class _Thumbnail extends StatefulWidget {
  final String data;
  final Future<ui.Image> Function(Uint8List) decode;
  const _Thumbnail({super.key, required this.data, required this.decode});
  @override
  State<_Thumbnail> createState() => _ThumbnailState();
}

class _ThumbnailState extends State<_Thumbnail> {
  ui.Image? image;
  bool failed = false;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final loaded = await widget.decode(
        base64Decode(widget.data.substring(22)),
      );
      if (!mounted) {
        loaded.dispose();
        return;
      }
      setState(() => image = loaded);
    } catch (_) {
      if (mounted) setState(() => failed = true);
    }
  }

  @override
  void dispose() {
    image?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (failed) return const Icon(Icons.broken_image_outlined);
    if (image == null)
      return const Center(
        child: Icon(Icons.hourglass_empty_rounded, color: grape),
      );
    return RawImage(image: image, fit: BoxFit.contain);
  }
}
