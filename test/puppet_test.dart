import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:draw_to_life/native.dart';
import 'package:draw_to_life/page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  if (Platform.environment['DTL_SCREEN_DIR'] != null) {
    setUpAll(() async {
      final path = Platform.environment['FLUTTER_ROOT']!;
      Future<ByteData> font(String name) async => ByteData.sublistView(
        await File(
          '$path/bin/cache/artifacts/material_fonts/$name',
        ).readAsBytes(),
      );
      await (FontLoader('Roboto')
            ..addFont(font('Roboto-Regular.ttf'))
            ..addFont(font('Roboto-Bold.ttf')))
          .load();
      await (FontLoader(
        'MaterialIcons',
      )..addFont(font('MaterialIcons-Regular.otf'))).load();
    });
  }
  test(
    'Placement data accepts old saves and rejects malformed coordinates',
    () {
      expect(readDots(null, 5), isNull);
      expect(FaceFit.read(null), isNull);
      final fit = autoFace(const Rect.fromLTWH(111, 220, 120, 175), null);
      expect(FaceFit.read(fit.toJson())!.points, fit.points);
      expect(
        () => FaceFit.read({...fit.toJson(), 'size': 300}),
        throwsFormatException,
      );
      expect(
        () => readDots([
          [32, 24],
          [double.nan, 5],
          [480, 8],
        ], 3),
        throwsFormatException,
      );
      expect(
        () => readDots([
          [32, 24],
          [61, 5],
          [481, 8],
        ], 3),
        throwsFormatException,
      );
      expect(
        () => readDots([
          [0, 0],
        ], 5),
        throwsFormatException,
      );
    },
  );

  test('Each of the five body points independently affects the surface', () {
    const rect = Rect.fromLTWH(90, 90, 240, 300);
    final pins = autoDots(rect, false), mesh = Mesh(rect, pins);
    for (int i = 0; i < 5; i++) {
      mesh.update(List.generate(5, (j) => (angle: j == i ? .4 : 0.0, dy: 0.0)));
      final shifts = pins.map((p) => (mesh.project(p) - p).distance).toList();
      expect(shifts[i], greaterThan(4), reason: 'Part $i $shifts');
      expect(
        shifts[i],
        greaterThan(shifts[(i + 2) % 5]),
        reason: 'Part $i $shifts',
      );
      expect(mesh.project(rect.center).distance, lessThan(500));
    }
  });

  test(
    'The rendered hand moves. Cover and expressions leave the saved ink intact.',
    () async {
      final art = Drawing()
        ..move = 9
        ..mix = [0, 0, 0, 0, 0];
      art.strokes.add(
        Stroke(0xff000000, 6, const [
          Offset(80, 245),
          Offset(224, 220),
          Offset(360, 245),
        ]),
      );
      art.strokes.add(
        Stroke(0xff000000, 6, const [
          Offset(190, 90),
          Offset(210, 90),
          Offset(210, 400),
        ]),
      );
      final rig = await Puppet.capture(null, art);
      addTearDown(rig.dispose);
      rig.rig(null, art);
      Future<Uint8List> render(bool playing) async {
        final rec = ui.PictureRecorder();
        ArtPainter(
          null,
          art,
          t: .125,
          playing: playing,
          puppet: rig,
        ).paint(Canvas(rec), const Size.square(480));
        final pic = rec.endRecording(), im = await pic.toImage(480, 480);
        final data = await im.toByteData();
        im.dispose();
        pic.dispose();
        return data!.buffer.asUint8List();
      }

      final original = await render(false), still = await render(true);
      art.mix[1] = 1;
      final wave = await render(true);
      int moved = 0, inkCount = 0;
      for (int y = 0; y < 480; y++) {
        for (int x = 0; x < 480; x++) {
          final k = (y * 480 + x) * 4;
          if (x < 178 && (wave[k] - still[k]).abs() > 100) moved++;
          if (wave[k] < 80) inkCount++;
        }
      }
      expect(moved, greaterThan(180));
      expect(inkCount, greaterThan(1000));
      art.fit = FaceFit(const [
        Offset(190, 90),
        Offset(232, 90),
        Offset(210, 130),
      ]);
      art.face = 2;
      rig.rig(null, art);
      expect(rig.covered, isNotNull);
      final changed = await render(true);
      expect(changed, isNot(equals(wave)));
      expect(await render(false), equals(original));
      art.face = 0;
      rig.rig(null, art);
      expect(rig.covered, isNull);
      expect(await render(true), equals(wave));
    },
  );

  for (final size in const [
    Size(360, 740),
    Size(1180, 624),
    Size(320, 568),
    Size(640, 360),
  ]) {
    testWidgets('Fit an off-centre drawing and recover its rig at $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final temp = Directory.systemTemp.createTempSync('dtl-puppet');
      addTearDown(() => temp.deleteSync(recursive: true));
      final calls =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      String? backup;
      calls.setMockMethodCallHandler(io, (call) async {
        if (call.method == 'folder') return temp.path;
        if (call.method == 'export') {
          backup = call.arguments['data'];
          return null;
        }
        if (call.method == 'import')
          return Uint8List.fromList(utf8.encode(backup!));
        throw PlatformException(code: 'Unknown');
      });
      addTearDown(() => calls.setMockMethodCallHandler(io, null));
      Future<void> wait([int ms = 40]) async {
        await tester.runAsync(
          () => Future<void>.delayed(Duration(milliseconds: ms)),
        );
        await tester.pump(const Duration(milliseconds: 110));
      }

      Future<void> until(String text) async {
        for (int n = 0; n < 60 && find.text(text).evaluate().isEmpty; n++) {
          await wait();
        }
        expect(find.text(text), findsOneWidget);
      }

      Future<void> tap(String text) async {
        final f = find.text(text);
        expect(f, findsOneWidget);
        await tester.ensureVisible(f);
        await tester.pump();
        await tester.tap(f);
        await tester.pump(const Duration(milliseconds: 110));
      }

      final boundary = GlobalKey();
      Future<void> open() async {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(
              fontFamily: 'Roboto',
              colorSchemeSeed: grape,
              useMaterial3: true,
            ),
            home: RepaintBoundary(key: boundary, child: const NativeStudio()),
          ),
        );
        for (int i = 0; i < 12; i++) await wait(10);
      }

      Future<void> shot(String tag) async {
        final dest = Platform.environment['DTL_SCREEN_DIR'];
        if (dest == null) return;
        await tester.pump(const Duration(milliseconds: 260));
        final box =
            boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final image = await box.toImage();
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          await File(
            '$dest/${size.width.toInt()}-$tag.png',
          ).writeAsBytes(data!.buffer.asUint8List());
          image.dispose();
        });
      }

      ArtPainter painter() => tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((w) => w.painter)
          .whereType<ArtPainter>()
          .single;
      await open();
      final center = tester.getCenter(find.text('Draw here!'));
      final art = painter().art;
      // A small stick figure in the bottom half of a largely empty page.
      await tester.dragFrom(
        center,
        const Offset(1, 1),
        kind: ui.PointerDeviceKind.stylus,
      );
      art.strokes.clear();
      void path(List<Offset> p) => art.strokes.add(Stroke(0xff15121d, 4, p));
      path(const [
        Offset(172, 202),
        Offset(206, 181),
        Offset(241, 198),
        Offset(254, 242),
        Offset(233, 269),
        Offset(183, 269),
        Offset(156, 240),
        Offset(172, 202),
      ]);
      path(const [Offset(205, 269), Offset(205, 350), Offset(153, 406)]);
      path(const [Offset(205, 350), Offset(261, 402)]);
      path(const [Offset(140, 283), Offset(205, 300), Offset(274, 272)]);
      path(const [Offset(184, 222), Offset(185, 222)]);
      path(const [Offset(227, 222), Offset(228, 222)]);
      path(const [Offset(192, 246), Offset(217, 246)]);
      await tap('Make it move!');
      await until('Body parts');
      await shot('moves');
      await tap('Body parts');
      await tap('L hand');
      await tap('Wave');
      await tap('Apply');
      expect(art.mix, [0, 1, 0, 0, 0]);
      expect(art.move, 9);
      await shot('wave');
      expect(find.text('My mix'), findsOneWidget);
      expect(find.text('Fit face'), findsOneWidget);
      await tap('Eyes + mouth');
      await tester.ensureVisible(find.byTooltip('Stars eyes'));
      await tester.pump();
      await tester.tap(find.byTooltip('Stars eyes'));
      await tester.pump();
      expect(find.text('Try it!'), findsOneWidget);
      await tester.tap(find.byTooltip('Cancel'));
      await tester.pump();
      expect(art.eyes, 0);
      expect(art.fit, isNull);
      await tap('Funny faces');
      await tap('Smile');
      expect(find.text('Try it!'), findsOneWidget);
      await shot('face');
      Finder pin(int i) => find.byKey(ValueKey('pin$i'));
      final eye = tester.getCenter(pin(0));
      await tester.drag(
        pin(0),
        const Offset(-14, 5),
        kind: ui.PointerDeviceKind.stylus,
      );
      await tester.pump();
      expect(tester.getCenter(pin(0)).dx, lessThan(eye.dx - 6));
      await tap('Reset dots');
      expect(tester.getCenter(pin(0)), eye);
      await tester.drag(pin(2), const Offset(3, 4));
      await tester.pump();
      await tester.drag(find.byType(Slider), const Offset(36, 0));
      await tester.pump();
      await tap('Cover old eyes and mouth');
      await tap('Try it!');
      expect(art.fit!.cover, false);
      expect(art.fit!.size, greaterThan(100));
      expect(art.fit!.points.first.dy, greaterThan(190));
      final initial = art.fit!.toJson();
      await tap('Fit face');
      await tap('Reset dots');
      await tester.tap(find.byTooltip('Cancel'));
      await tester.pump();
      expect(art.fit!.toJson(), initial);
      await tap('Wink');
      await tap('Eyes + mouth');
      Future<void> feature(String label) async {
        final button = find.byTooltip(label);
        await tester.ensureVisible(button);
        await tester.pump();
        await tester.tap(button);
        await tester.pump();
      }

      await feature('Hearts eyes');
      await feature('Tongue mouth');
      expect(art.eyes, 4);
      expect(art.mouth, 3);
      await shot('custom');
      await tap('Body parts');
      await tap('Shake');
      await tap('L hand');
      await tap('Wave');
      await tap('R hand');
      await tap('Swing');
      await tap('L foot');
      await tap('Kick');
      await tap('R foot');
      await tap('Step');
      await tester.drag(pin(1), const Offset(-9, -10));
      await tester.pump();
      await shot('body');
      await tap('Play my mix');
      await shot('mix');
      expect(art.move, 9);
      expect(art.mix, [2, 1, 2, 1, 2]);
      expect(art.pins, hasLength(5));
      expect(art.face, 3);
      await tester.tap(find.byTooltip('Pause'));
      await tester.pump();
      final time = painter().t;
      await tester.pump(const Duration(milliseconds: 400));
      expect(painter().t, time);
      await tester.tap(find.byTooltip('Play'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(painter().t, isNot(time));
      await tester.ensureVisible(find.byTooltip('Save'));
      await tester.pump();
      await tester.tap(find.byTooltip('Save'));
      await tester.pump();
      await until('My art  1');
      await tester.pumpWidget(const SizedBox.shrink());
      await open();
      await until('My art  1');
      await tap('My art  1');
      await tester.pumpAndSettle();
      await tap('Back up all');
      await wait();
      await tester.pumpAndSettle();
      final saved = jsonDecode(backup!)['pictures'][0];
      expect(saved['faceFit'], initial);
      expect(saved['eyes'], 4);
      expect(saved['mouth'], 3);
      expect(saved['pins'], writeDots(art.pins));
      expect(saved['m'], 8);
      await tap('My art  1');
      await tester.pumpAndSettle();
      await tap('My mix');
      for (int i = 0; i < 50 && painter().art.background == null; i++)
        await wait();
      expect(painter().art.fit!.toJson(), initial);
      expect(painter().art.eyes, 4);
      expect(painter().art.mouth, 3);
      expect(painter().art.mix, art.mix);
      expect(painter().art.pins, art.pins);
      await tester.pumpAndSettle();
      await tap('Make it move!');
      await until('Body parts');
      expect(painter().art.move, 9);
      await tap('Funny faces');
      await tap('Original');
      expect(painter().art.face, 0);
      expect(painter().art.eyes, 0);
      expect(painter().art.mouth, 0);
      await tap('Draw again');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
