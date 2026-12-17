import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:draw_to_life/page.dart';

void main() {
  test(
    'Measure hand-only drift over a stick figure with one hand near its face',
    () {
      const rect = Rect.fromLTWH(90, 60, 300, 360);
      const pins = [
        Offset(240, 140),
        Offset(134, 154),
        Offset(390, 249),
        Offset(177, 420),
        Offset(311, 420),
      ];
      final mesh = Mesh(rect, pins);
      double head = 0, hand = 0, other = 0;
      for (int step = 0; step <= 20; step++) {
        mesh.update(
          List.generate(
            5,
            (j) => (angle: j == 1 ? step * 1.73 / 20 : 0.0, dy: 0.0),
          ),
        );
        double motion(Offset p) => (mesh.project(p) - p).distance;
        for (int x = -70; x <= 70; x += 5) {
          for (int y = -70; y <= 70; y += 5) {
            if (x * x + y * y > 70 * 70) continue;
            final d = motion(pins.first + Offset(x.toDouble(), y.toDouble()));
            if (d > head) head = d;
          }
        }
        for (final p in pins.skip(2)) {
          if (motion(p) > other) other = motion(p);
        }
        if (motion(pins[1]) > hand) hand = motion(pins[1]);
      }
      expect(head, lessThan(.001));
      expect(other, lessThan(.001));
      expect(hand, greaterThan(15));
      print('peak hand $hand, head $head, other $other (480-unit canvas)');
    },
  );
}
