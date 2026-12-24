import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_sprint/core/recognition/digit_model.dart';

void main() {
  test('raster is centered and invariant to translation and scale', () {
    final stroke = [
      const Offset(0, 30),
      const Offset(20, 0),
      const Offset(22, 60)
    ];
    final a = DigitRaster.fromStrokes([stroke]);
    final b = DigitRaster.fromStrokes(
        [stroke.map((p) => p * 2 + const Offset(40, 15)).toList()]);
    expect(a.length, 28);
    expect(a.first.length, 28);
    for (int y = 0; y < 28; y++) {
      for (int x = 0; x < 28; x++) {
        expect(a[y][x][0], closeTo(b[y][x][0], 1e-8));
      }
    }
  });

  test('rejects empty strokes', () {
    expect(() => DigitRaster.fromStrokes([]), throwsArgumentError);
  });
}
