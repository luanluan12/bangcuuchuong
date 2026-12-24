import 'dart:math' as math;
import 'dart:ui';

/// Detects an open, angular handwritten 4, including a continuous stroke.
/// Requires a diagonal, a crossbar and a long right-hand vertical stroke.
bool isAngularFour(List<List<Offset>> strokes) {
  final points = strokes.expand((s) => s).toList();
  if (points.length < 3) return false;
  final left = points.map((p) => p.dx).reduce(math.min);
  final right = points.map((p) => p.dx).reduce(math.max);
  final top = points.map((p) => p.dy).reduce(math.min);
  final bottom = points.map((p) => p.dy).reduce(math.max);
  final w = right - left, h = bottom - top;
  if (w < 5 || h < 8 || w / h < .25 || w / h > 1.4) return false;
  Offset normalize(Offset p) => Offset((p.dx - left) / w, (p.dy - top) / h);
  final segments = <(Offset, Offset)>[];
  for (final stroke in strokes) {
    for (int i = 1; i < stroke.length; i++) {
      segments.add((normalize(stroke[i - 1]), normalize(stroke[i])));
    }
  }
  if (segments.isEmpty) return false;
  double distance(Offset p, Offset a, Offset b) {
    final v = b - a;
    final t = v.distanceSquared == 0
        ? 0.0
        : (((p.dx - a.dx) * v.dx + (p.dy - a.dy) * v.dy) / v.distanceSquared)
            .clamp(0.0, 1.0);
    return (p - (a + v * t)).distance;
  }

  double coverage(Offset a, Offset b) {
    int hits = 0;
    for (int i = 0; i <= 12; i++) {
      final p = Offset.lerp(a, b, i / 12)!;
      if (segments.any((s) => distance(p, s.$1, s.$2) < .13)) hits++;
    }
    return hits / 13;
  }

  // A loop in 9 can pass near the same positions as an open 4. Require
  // actual near-horizontal ink across most of the crossbar.
  double horizontalCoverage(double y) {
    int hits = 0;
    for (int i = 0; i <= 12; i++) {
      final p = Offset(i / 12, y);
      if (segments.any((s) {
        final d = s.$2 - s.$1;
        return d.dx.abs() > .001 &&
            d.dy.abs() < d.dx.abs() * .18 &&
            distance(p, s.$1, s.$2) < .09;
      })) hits++;
    }
    return hits / 13;
  }

  for (final x in [.75, .9, 1.0]) {
    for (final y in [.4, .5, .6, .67]) {
      final diagonal = coverage(Offset(x, 0), Offset(0, y));
      final crossbar = coverage(Offset(0, y), Offset(1, y));
      final upright = coverage(Offset(x, 0), Offset(x, 1));
      if (diagonal > .84 &&
          crossbar > .84 &&
          upright > .84 &&
          horizontalCoverage(y) > .70) return true;
    }
  }
  return false;
}
