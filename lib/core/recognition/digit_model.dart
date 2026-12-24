import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'portable_cnn.dart';
import 'angular_four.dart';

/// Rejects an open C-shaped stroke that the classifier often mistakes for 6.
/// A handwritten 6 may have distant endpoints, but its lower loop approaches
/// an earlier part of the stroke after traveling around the loop.
bool isOpenSixStroke(List<List<Offset>> strokes) {
  final nonempty = strokes.where((stroke) => stroke.isNotEmpty).toList();
  if (nonempty.length != 1 || nonempty.single.length < 8) return false;
  final stroke = nonempty.single;
  final xs = stroke.map((point) => point.dx);
  final ys = stroke.map((point) => point.dy);
  final width = xs.reduce(math.max) - xs.reduce(math.min);
  final height = ys.reduce(math.max) - ys.reduce(math.min);
  final extent = math.max(width, height);
  if (extent < 8) return false;

  // Ignore nearby samples from the same local curve. A loop has two distant
  // sections of the stroke that nearly meet; an open C does not.
  final minIndexGap = math.max(8, (stroke.length * .18).round());
  final closureDistance = extent * .16;
  for (int i = 0; i < stroke.length - minIndexGap; i++) {
    for (int j = i + minIndexGap; j < stroke.length; j++) {
      if ((stroke[i] - stroke[j]).distance <= closureDistance) return false;
    }
  }
  return true;
}

/// Distinguishes a looped 6 from 9 by the vertical position of its loop.
/// Returns null when no clear loop can be found.
String? sixOrNineFromLoop(List<List<Offset>> strokes) {
  final nonempty = strokes.where((stroke) => stroke.isNotEmpty).toList();
  if (nonempty.length != 1 || nonempty.single.length < 12) return null;
  final stroke = nonempty.single;
  final top = stroke.map((point) => point.dy).reduce(math.min);
  final bottom = stroke.map((point) => point.dy).reduce(math.max);
  final height = bottom - top;
  if (height < 8) return null;

  final minIndexGap = math.max(8, (stroke.length * .18).round());
  final closureDistance = height * .18;
  var largestGap = 0;
  double? loopY;
  for (int i = 0; i < stroke.length - minIndexGap; i++) {
    for (int j = i + minIndexGap; j < stroke.length; j++) {
      if ((stroke[i] - stroke[j]).distance <= closureDistance &&
          j - i > largestGap) {
        largestGap = j - i;
        loopY = (stroke[i].dy + stroke[j].dy) / 2;
      }
    }
  }
  if (loopY == null) return null;
  return loopY < top + height * .5 ? '9' : '6';
}

/// Converts touch strokes to the centered, light-on-dark MNIST input format.
class DigitRaster {
  static List<List<List<double>>> fromStrokes(List<List<Offset>> strokes) {
    final points = strokes.expand((s) => s).toList();
    if (points.length < 2) throw ArgumentError('Not enough points');
    final left = points.map((p) => p.dx).reduce(math.min);
    final right = points.map((p) => p.dx).reduce(math.max);
    final top = points.map((p) => p.dy).reduce(math.min);
    final bottom = points.map((p) => p.dy).reduce(math.max);
    final extent = math.max(right - left, bottom - top);
    if (extent < 5) throw ArgumentError('Stroke too small');
    final scale = 19 / extent;
    Offset map(Offset p) => Offset(
          13.5 + (p.dx - (left + right) / 2) * scale,
          13.5 + (p.dy - (top + bottom) / 2) * scale,
        );
    final segments = <(Offset, Offset)>[];
    for (final stroke in strokes) {
      if (stroke.isEmpty) continue;
      if (stroke.length == 1)
        segments.add((map(stroke.first), map(stroke.first)));
      for (int i = 1; i < stroke.length; i++) {
        segments.add((map(stroke[i - 1]), map(stroke[i])));
      }
    }
    return List.generate(
        28,
        (y) => List.generate(28, (x) {
              final p = Offset(x.toDouble(), y.toDouble());
              double nearest = double.infinity;
              for (final (a, b) in segments) {
                final v = b - a;
                final t = v.distanceSquared == 0
                    ? 0.0
                    : (((p.dx - a.dx) * v.dx + (p.dy - a.dy) * v.dy) /
                            v.distanceSquared)
                        .clamp(0.0, 1.0);
                nearest = math.min(nearest, (p - (a + v * t)).distanceSquared);
              }
              return [math.exp(-nearest / (2 * 1.05 * 1.05))];
            }));
  }
}

/// The model is loaded once and inference stays on the device.
class DigitModel {
  static final DigitModel instance = DigitModel._();
  DigitModel._();
  PortableDigitCnn? _portable;
  Future<void>? _loading;

  Future<void> _load() => _loading ??= _open();
  Future<void> _open() async {
    try {
      _portable = await PortableDigitCnn.load();
    } catch (_) {
      _loading = null;
      rethrow;
    }
  }

  Future<String?> predict(List<List<Offset>> strokes) async {
    if (isAngularFour(strokes)) return '4';
    final raster = DigitRaster.fromStrokes(strokes);
    await _load();
    final scores = _portable!.run(raster);
    final output = [scores];
    final ranked = List.generate(10, (i) => i)
      ..sort((a, b) => output[0][b].compareTo(output[0][a]));
    final best = output[0][ranked[0]], second = output[0][ranked[1]];
    if (best < .65 || best - second < .15) return null;
    final digit = ranked[0].toString();
    if (digit == '6' && isOpenSixStroke(strokes)) return null;
    if (digit == '6' || digit == '9') {
      return sixOrNineFromLoop(strokes) ?? digit;
    }
    return digit;
  }
}
