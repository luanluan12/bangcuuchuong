import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_sprint/features/practice/presentation/answer_field.dart';
import 'package:math_sprint/features/practice/presentation/number_drawing_pad.dart';

void main() {
  test('recognizes a narrow handwritten three with a leftward middle', () {
    final three = [
      const Offset(4, 10),
      const Offset(13, 3),
      const Offset(22, 2),
      const Offset(32, 7),
      const Offset(37, 16),
      const Offset(35, 26),
      const Offset(27, 33),
      const Offset(7, 39),
      const Offset(23, 39),
      const Offset(36, 44),
      const Offset(44, 53),
      const Offset(47, 68),
      const Offset(45, 81),
      const Offset(38, 88),
      const Offset(24, 89),
      const Offset(20, 79),
    ];
    expect(DigitRecognizer.recognize([three]), '3');
    expect(DigitRecognizer.recognize([three.reversed.toList()]), '3');
  });

  test('zero and eight survive small changes in size and stroke noise', () {
    final random = math.Random(42);
    for (final digit in ['0', '8']) {
      for (int trial = 0; trial < 20; trial++) {
        final scale = 55 + random.nextDouble() * 80;
        final strokes = DigitRecognizer.templates[digit]!.map((line) {
          final points = <Offset>[];
          for (int i = 1; i < line.length; i++) {
            final a = Offset(line[i - 1][0], line[i - 1][1]);
            final b = Offset(line[i][0], line[i][1]);
            for (int j = 0; j < 5; j++) {
              final p = Offset.lerp(a, b, j / 5)! * scale;
              points.add(p +
                  Offset(20 + random.nextDouble() * 1.5,
                      30 + random.nextDouble() * 1.5));
            }
          }
          return trial.isEven ? points : points.reversed.toList();
        }).toList();
        expect(DigitRecognizer.recognize(strokes), digit,
            reason: '$digit trial $trial');
      }
    }
  });

  test('rejects an unstructured scribble', () {
    final random = math.Random(73);
    final scribble = [
      for (int i = 0; i < 70; i++)
        Offset(random.nextDouble() * 100, random.nextDouble() * 100)
    ];
    expect(DigitRecognizer.recognize([scribble]), isNull);
  });

  test('eight with two loops is distinguished from zero in either direction',
      () {
    final eight = [
      for (int i = 0; i <= 120; i++)
        Offset(60 + 30 * math.sin(2 * math.pi * i / 60),
            70 + 55 * math.cos(2 * math.pi * i / 120)),
    ];
    final zero = [
      for (int i = 0; i <= 120; i++)
        Offset(60 + 30 * math.sin(2 * math.pi * i / 120),
            70 + 55 * math.cos(2 * math.pi * i / 120)),
    ];
    for (final (stroke, expected) in [(eight, '8'), (zero, '0')]) {
      expect(DigitRecognizer.recognize([stroke]), expected);
      expect(DigitRecognizer.recognize([stroke.reversed.toList()]), expected);
    }
  });

  test('recognizes common handwritten eight starting at the top right', () {
    final stroke = [
      const Offset(90, 3),
      const Offset(48, 0),
      const Offset(12, 9),
      const Offset(3, 27),
      const Offset(17, 43),
      const Offset(52, 56),
      const Offset(82, 70),
      const Offset(95, 89),
      const Offset(80, 105),
      const Offset(42, 108),
      const Offset(23, 96),
      const Offset(28, 75),
      const Offset(55, 54),
      const Offset(78, 32),
      const Offset(90, 3),
    ];
    expect(DigitRecognizer.recognize([stroke]), '8');
    expect(DigitRecognizer.recognize([stroke.reversed.toList()]), '8');
  });

  test('recognizes reordered strokes and rejects empty or tiny marks', () {
    final four = DigitRecognizer.templates['4']!
        .map((s) => s.map((p) => Offset(p[0] * 100, p[1] * 100)).toList())
        .toList();
    expect(
        DigitRecognizer.recognize(
            four.reversed.map((s) => s.reversed.toList()).toList()),
        '4');
    expect(DigitRecognizer.recognize([]), isNull);
    expect(
        DigitRecognizer.recognize([
          [Offset.zero, const Offset(1, 1)]
        ]),
        isNull);
  });

  test('reads adjacent handwritten digits independently', () {
    final strokes = <List<Offset>>[];
    for (final (i, digit) in ['8', '0'].indexed) {
      for (final line in DigitRecognizer.templates[digit]!) {
        strokes.add(
            [for (final p in line) Offset(i * 70 + p[0] * 40, p[1] * 100)]);
      }
    }
    expect(recognizeDrawnNumber(strokes), 80);
  });
}
