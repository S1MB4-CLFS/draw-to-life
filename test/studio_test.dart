import 'dart:io';
import 'dart:ui' as ui;
import 'dart:convert';
import 'package:draw_to_life/page.dart';
import 'package:draw_to_life/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    '64 original pages render with all nine moves and expressions',
    () async {
      final rows = parseBook(await File('assets/colouring.gz').readAsBytes());
      expect(rows.length, 64);
      for (final entry in rows.indexed) {
        final sheet = Sheet(entry.$2);
        final art = Drawing(model: entry.$1);
        expect(sheet.regions, isNotEmpty);
        for (int i = 0; i <= 9; i++) {
          art.face = i % 9;
          art.move = i;
          final rec = ui.PictureRecorder();
          ArtPainter(
            sheet,
            art,
            t: .37,
            playing: true,
          ).paint(Canvas(rec), const Size.square(160));
          final pic = rec.endRecording();
          if (i == 0) {
            final img = await pic.toImage(160, 160);
            final pixels = (await img.toByteData())!.buffer.asUint8List();
            expect(pixels.any((v) => v < 100), true, reason: sheet.type);
            img.dispose();
          }
          pic.dispose();
        }
        if (entry.$1 == 0) expect(sheet.hit(const Offset(219, 260)), isNotNull);
      }
    },
  );
  for (final size in const [
    Size(360, 568),
    Size(390, 750),
    Size(1180, 624),
    Size(840, 1140),
    Size(640, 360),
  ]) {
    testWidgets('Draw, colour, save, restart and restore at $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final temp = Directory.systemTemp.createTempSync('sketch-test');
      addTearDown(() => temp.deleteSync(recursive: true));
      final calls =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      String? archive;
      calls.setMockMethodCallHandler(io, (call) async {
        if (call.method == 'folder') return temp.path;
        if (call.method == 'export') {
          archive = call.arguments['data'];
          return null;
        }
        if (call.method == 'import')
          return Uint8List.fromList(utf8.encode(archive!));
        throw PlatformException(code: 'Unknown');
      });
      addTearDown(() => calls.setMockMethodCallHandler(io, null));
      Future<void> wait(int ms) async {
        await tester.runAsync(
          () async => Future<void>.delayed(Duration(milliseconds: ms)),
        );
        await tester.pump(const Duration(milliseconds: 380));
      }

      Future<void> open() async {
        await tester.pumpWidget(const MaterialApp(home: NativeStudio()));
        for (int i = 0; i < 25; i++) {
          await wait(15);
        }
      }

      Future<void> press(String label) async {
        final widget = find.text(label);
        expect(widget, findsOneWidget);
        await tester.ensureVisible(widget);
        await tester.pumpAndSettle();
        await tester.tap(widget);
        await tester.pumpAndSettle();
      }

      await open();
      expect(tester.takeException(), isNull);
      final center = tester.getCenter(find.text('Draw here!'));
      final first = await tester.startGesture(
        center - const Offset(15, 0),
        pointer: 1,
      );
      final second = await tester.startGesture(
        center + const Offset(15, 0),
        pointer: 2,
      );
      await first.moveBy(const Offset(-15, 0));
      await second.moveBy(const Offset(15, 0));
      await first.up();
      await second.up();
      await tester.pump();
      expect(find.byTooltip('Fit'), findsOneWidget);
      await tester.tap(find.byTooltip('Fit'));
      await tester.pump();
      await tester.dragFrom(
        center,
        const Offset(20, 20),
        kind: ui.PointerDeviceKind.stylus,
      );
      await tester.pump();
      expect(find.text('Draw here!'), findsNothing);
      await tester.ensureVisible(find.byTooltip('Save'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Save'));
      await tester.pump();
      for (int n = 0; n < 15; n++) {
        await wait(40);
      }
      await tester.pumpAndSettle();
      expect(find.text('My art  1'), findsOneWidget);
      await press('Colour in');
      await press('Frog');
      await tester.tapAt(center);
      await tester.pump();
      await tester.tap(find.text('Make it move!'));
      for (
        int n = 0;
        n < 30 && find.text('Draw again').evaluate().isEmpty;
        n++
      ) {
        await wait(20);
      }
      expect(find.text('Draw again'), findsOneWidget);
      await tester.tap(find.text('Funny faces'));
      await tester.pump();
      await tester.ensureVisible(find.text('Wink'));
      await tester.pump();
      await tester.tap(find.text('Wink'));
      await tester.pump();
      await tester.ensureVisible(find.text('Draw again'));
      await tester.pump();
      await tester.tap(find.text('Draw again'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byTooltip('Save'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Save'));
      for (int n = 0; n < 15; n++) {
        await wait(40);
      }
      await tester.pumpAndSettle();
      expect(find.text('My art  2'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await open();
      await press('My art  2');
      await press('Back up all');
      await wait(40);
      final exported = jsonDecode(archive!)['pictures'] as List;
      expect(exported.length, 2);
      expect(exported.first['faceKind'], 3);
      expect(exported.first['tints'], isNotEmpty);
      final exchange = Platform.environment['DTL_TEST_EXCHANGE'];
      if (exchange != null) {
        File('$exchange/android.json').writeAsStringSync(archive!);
      }
      Future<void> restore(String button, int target) async {
        await press(button);
        await press('Restore art');
        for (int i = 0; i < 15; i++) {
          await wait(20);
        }
        await tester.pumpAndSettle();
        expect(find.text('My art  $target'), findsOneWidget);
      }

      // Start over with an empty storage directory and restore twice.
      await tester.pumpWidget(const SizedBox.shrink());
      File('${temp.path}/gallery-v1.json').deleteSync();
      await open();
      await restore('My art', 2);
      await restore('My art  2', 2);
      await press('My art  2');
      await press('Still');
      for (int i = 0; i < 12; i++) {
        await wait(25);
      }
      await tester.pumpAndSettle();
      expect(find.text('Draw here!'), findsNothing);
      final drawing = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((w) => w.painter)
          .whereType<ArtPainter>()
          .single
          .art;
      final savedPixels = await tester.runAsync(
        () async =>
            (await drawing.background!.toByteData())!.buffer.asUint8List(),
      );
      expect(savedPixels!.any((value) => value < 90), isTrue);
      if (exchange != null) {
        archive = File('$exchange/windows.json').readAsStringSync();
        final windows = jsonDecode(archive!)['pictures'] as List;
        await restore('My art  2', 4);
        await restore('My art  4', 4);
        await press('My art  4');
        await press('Back up all');
        await wait(40);
        final combined = jsonDecode(archive!)['pictures'] as List;
        for (final original in windows) {
          expect(
            combined.singleWhere((item) => item['id'] == original['id']),
            original,
          );
        }
      }
      expect(tester.takeException(), isNull);
    });
  }
}
