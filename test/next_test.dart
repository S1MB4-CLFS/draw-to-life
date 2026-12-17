import 'dart:convert';
import 'dart:io';
import 'package:draw_to_life/native.dart';
import 'package:draw_to_life/page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final size in const [Size(320, 568), Size(1180, 624)]) {
    testWidgets(
      'The heart saves, Next skips, and 64 untouched pages make zero saves at $size',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final dir = Directory.systemTemp.createTempSync('draw-next');
        final storage = File('${dir.path}/gallery-v1.json');
        addTearDown(() => dir.deleteSync(recursive: true));
        final calls =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        calls.setMockMethodCallHandler(io, (call) async => dir.path);
        addTearDown(() => calls.setMockMethodCallHandler(io, null));
        Future<void> tick() async {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 40)),
          );
          await tester.pump(const Duration(milliseconds: 120));
        }

        Future<void> tap(Finder target) async {
          await tester.ensureVisible(target);
          await tester.pump();
          await tester.tap(target);
          await tester.pumpAndSettle();
        }

        Future<void> press(String t) => tap(find.text(t));
        ArtPainter getArt() => tester
            .widgetList<CustomPaint>(find.byType(CustomPaint))
            .map((w) => w.painter)
            .whereType<ArtPainter>()
            .single;
        Finder heart() => find.byTooltip('Save');
        bool enabled() =>
            tester
                .widget<IconButton>(
                  find.ancestor(of: heart(), matching: find.byType(IconButton)),
                )
                .onPressed !=
            null;
        await tester.pumpWidget(const MaterialApp(home: NativeStudio()));
        for (int i = 0; i < 24; i++) await tick();
        expect(enabled(), isFalse);
        expect(find.text('Save & next'), findsNothing);
        await press('Colour in');
        await press('Frog');
        for (int i = 0; i < 64; i++) {
          expect(getArt().art.model, i);
          expect(enabled(), isFalse);
          expect(find.text('Save & next'), findsNothing);
          await press('Next');
        }
        expect(getArt().art.model, 0);
        expect(storage.existsSync(), isFalse);
        await press('My art');
        expect(find.text('Save & next'), findsNothing);
        await tap(find.byIcon(Icons.close));
        final canvas = find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is ArtPainter,
        );
        await tester.tap(canvas);
        await tester.pumpAndSettle();
        expect(enabled(), isTrue);
        await tap(find.byTooltip('Undo'));
        expect(enabled(), isFalse);
        await tap(find.byTooltip('Redo'));
        expect(enabled(), isTrue);
        await press('Next');
        await press('Go back');
        expect(getArt().art.model, 0);
        await press('Next');
        await press('Leave');
        expect(getArt().art.model, 1);
        expect(storage.existsSync(), isFalse);
        await tester.tap(canvas);
        await tester.pumpAndSettle();
        expect(enabled(), isTrue);
        await tap(heart());
        for (int k = 0; k < 15; k++) await tick();
        expect(find.text('My art  1'), findsOneWidget);
        expect(getArt().art.model, 1);
        await tap(heart());
        await tick();
        expect(find.text('My art  1'), findsOneWidget);
        await press('Next');
        expect(getArt().art.model, 2);
        await tester.tap(canvas);
        await tester.pumpAndSettle();
        await press('My art  1');
        await press('Save & next');
        for (int k = 0; k < 15; k++) await tick();
        expect(getArt().art.model, 3);
        expect(find.text('My art  2'), findsOneWidget);
        expect(
          jsonDecode(
            storage.readAsStringSync(),
          ).map((r) => r['model']).toList(),
          [2, 1],
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}
