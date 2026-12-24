import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../../l10n/generated/app_localizations.dart';

import 'package:flutter/services.dart';
import '../../../core/recognition/digit_model.dart';

/// A keyboard field with an optional local, template-based handwriting pad.
class AnswerField extends StatelessWidget {
  final TextEditingController controller;
  final String? label;
  final VoidCallback? onSubmitted;
  final int? maxLength;
  const AnswerField({
    super.key,
    required this.controller,
    this.label,
    this.onSubmitted,
    this.maxLength,
  });
  Future<void> draw(BuildContext context) async {
    final value = await showDialog<String>(
      context: context,
      builder: (_) => const _DrawingDialog(),
    );
    if (value == null || !context.mounted) return;
    controller.text = maxLength == null
        ? value
        : value.substring(0, math.min(value.length, maxLength!));
    controller.selection = TextSelection.collapsed(
      offset: controller.text.length,
    );
  }

  @override
  Widget build(BuildContext context) => TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
        ],
        onSubmitted: (_) => onSubmitted?.call(),
        decoration: InputDecoration(
          labelText: label ?? L10n.of(context)!.answerLabel,
          border: const OutlineInputBorder(),
          suffixIcon: IconButton(
            tooltip: L10n.of(context)!.writeNumberManually,
            icon: const Icon(Icons.draw_rounded),
            onPressed: () => draw(context),
          ),
        ),
      );
}

class _DrawingDialog extends StatefulWidget {
  const _DrawingDialog();
  @override
  State<_DrawingDialog> createState() => _DrawingState();
}

class _DrawingState extends State<_DrawingDialog> {
  final strokes = <List<Offset>>[];
  final digits = <String>[];
  int? pointer;
  String hint = '';
  void addDigit() {
    if (strokes.isEmpty) return;
    final result = DigitRecognizer.recognize(strokes);
    if (result == null) {
      setState(() => hint = L10n.of(context)!.drawDigitLarger);
      return;
    }
    setState(() {
      digits.add(result);
      strokes.clear();
      hint = L10n.of(context)!.recognizedDigitEditable(result);
    });
  }

  void finish() {
    if (strokes.isNotEmpty) addDigit();
    if (strokes.isNotEmpty || digits.isEmpty) return;
    Navigator.of(context).pop(digits.join());
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(L10n.of(context)!.writeAnswer),
        content: SizedBox(
          width: 300,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(L10n.of(context)!.drawingInstruction),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    height: 170,
                    decoration: BoxDecoration(
                      color: const Color(0xffeef7f5),
                      border: Border.all(color: const Color(0xff91c5bb)),
                    ),
                    child: Listener(
                      onPointerDown: (e) {
                        if (pointer != null) return;
                        setState(() {
                          pointer = e.pointer;
                          strokes.add([e.localPosition]);
                        });
                      },
                      onPointerMove: (e) {
                        if (e.pointer == pointer && strokes.isNotEmpty) {
                          setState(() => strokes.last.add(e.localPosition));
                        }
                      },
                      onPointerUp: (e) {
                        if (e.pointer == pointer) pointer = null;
                      },
                      onPointerCancel: (e) {
                        if (e.pointer == pointer) pointer = null;
                      },
                      child: CustomPaint(
                        painter: _StrokePainter(strokes),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  children: [
                    for (int i = 0; i < digits.length; i++)
                      InputChip(
                        label: Text(digits[i]),
                        onDeleted: () => setState(() => digits.removeAt(i)),
                      ),
                  ],
                ),
                if (hint.isNotEmpty)
                  Text(hint, style: const TextStyle(fontSize: 12)),
                Row(
                  children: [
                    TextButton(
                      onPressed: () => setState(() {
                        strokes.clear();
                        hint = '';
                      }),
                      child: Text(L10n.of(context)!.clearDrawing),
                    ),
                    const Spacer(),
                    FilledButton.tonal(
                      onPressed: addDigit,
                      child: Text(L10n.of(context)!.addDigit),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(L10n.of(context)!.cancel),
          ),
          FilledButton(
              onPressed: finish, child: Text(L10n.of(context)!.useAnswer)),
        ],
      );
}

class _StrokePainter extends CustomPainter {
  final List<List<Offset>> strokes;
  _StrokePainter(this.strokes);
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xff086b79)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final stroke in strokes) {
      if (stroke.length == 1) canvas.drawCircle(stroke.first, 2, p);
      for (int i = 1; i < stroke.length; i++) {
        canvas.drawLine(stroke[i - 1], stroke[i], p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StrokePainter oldDelegate) => true;
}

/// Offline shape matching using stroke-order-independent raster features.
class DigitRecognizer {
  static const templates = <String, List<List<List<double>>>>{
    '0': [
      [
        [.5, 0],
        [.18, .08],
        [0, .4],
        [.04, .78],
        [.3, 1],
        [.65, .98],
        [.94, .72],
        [1, .35],
        [.8, .06],
        [.5, 0],
      ],
    ],
    '1': [
      [
        [.1, .22],
        [.55, 0],
        [.55, 1],
      ],
    ],
    '2': [
      [
        [0, .2],
        [.2, .02],
        [.65, 0],
        [.95, .18],
        [.94, .36],
        [.05, 1],
        [1, 1],
      ],
    ],
    '3': [
      [
        [0, .08],
        [.45, 0],
        [.86, .12],
        [.86, .32],
        [.45, .48],
        [.87, .55],
        [1, .77],
        [.82, .96],
        [.35, 1],
        [0, .87],
      ],
    ],
    '4': [
      [
        [.7, 0],
        [0, .65],
        [1, .65],
      ],
      [
        [.7, 0],
        [.7, 1],
      ],
    ],
    '5': [
      [
        [1, 0],
        [.15, 0],
        [.05, .47],
        [.55, .4],
        [.92, .58],
        [1, .82],
        [.78, 1],
        [.25, 1],
        [0, .85],
      ],
    ],
    '6': [
      [
        [.9, 0],
        [.45, .15],
        [.08, .5],
        [0, .8],
        [.25, 1],
        [.65, 1],
        [.95, .8],
        [.9, .58],
        [.55, .46],
        [.12, .59],
      ],
    ],
    '7': [
      [
        [0, 0],
        [1, 0],
        [.35, 1],
      ],
    ],
    '8': [
      [
        [.5, .48],
        [.06, .27],
        [.15, .06],
        [.54, 0],
        [.9, .12],
        [.91, .3],
        [.5, .48],
        [.05, .68],
        [0, .86],
        [.28, 1],
        [.74, 1],
        [1, .82],
        [.9, .65],
        [.5, .48],
      ],
    ],
    '9': [
      [
        [.9, .4],
        [.55, .55],
        [.15, .48],
        [0, .23],
        [.18, .03],
        [.56, 0],
        [.9, .18],
        [.95, .5],
        [.55, 1],
      ],
    ],
  };
  static List<Offset> normalize(List<List<Offset>> strokes) {
    final points = strokes.expand((s) => s).toList();
    if (points.isEmpty) return [];
    final xs = points.map((p) => p.dx), ys = points.map((p) => p.dy);
    final left = xs.reduce(math.min), top = ys.reduce(math.min);
    final width = xs.reduce(math.max) - left,
        height = ys.reduce(math.max) - top;
    final scale = math.max(width, height);
    if (scale < 1) return [];
    final segments = <(Offset, Offset)>[];
    double length = 0;
    for (final stroke in strokes) {
      for (int i = 1; i < stroke.length; i++) {
        final a = stroke[i - 1], b = stroke[i];
        if ((b - a).distance > 0) {
          segments.add((a, b));
          length += (b - a).distance;
        }
      }
    }
    if (length == 0) return [];
    final result = <Offset>[];
    int segment = 0;
    double before = 0;
    for (int i = 0; i < 64; i++) {
      final distance = length * i / 63;
      while (segment < segments.length - 1 &&
          before + (segments[segment].$2 - segments[segment].$1).distance <
              distance) {
        before += (segments[segment].$2 - segments[segment].$1).distance;
        segment++;
      }
      final (a, b) = segments[segment];
      final p = Offset.lerp(
        a,
        b,
        ((distance - before) / (b - a).distance).clamp(0.0, 1.0),
      )!;
      result.add(
        Offset(
          (p.dx - left - width / 2) / scale,
          (p.dy - top - height / 2) / scale,
        ),
      );
    }
    return result;
  }

  static const _variants = <String, List<List<List<List<double>>>>>{
    '1': [
      [
        [
          [.5, 0],
          [.5, 1]
        ]
      ],
      [
        [
          [0, .25],
          [.55, 0],
          [.55, 1]
        ],
        [
          [0, 1],
          [1, 1]
        ]
      ],
    ],
    '2': [
      [
        [
          [0, .25],
          [.15, .05],
          [.5, 0],
          [.85, .08],
          [1, .28],
          [.9, .45],
          [.55, .65],
          [.05, .95],
          [1, .95]
        ]
      ],
    ],
    '3': [
      [
        [
          [0, .12],
          [.22, .02],
          [.48, 0],
          [.72, .06],
          [.84, .18],
          [.81, .32],
          [.62, .41],
          [.12, .46],
          [.45, .46],
          [.75, .51],
          [.93, .62],
          [1, .80],
          [.94, .94],
          [.73, 1],
          [.40, .99],
          [.29, .88],
        ]
      ],
      [
        [
          [0, .10],
          [.35, 0],
          [.72, .04],
          [.95, .18],
          [.92, .32],
          [.68, .43],
          [.35, .49],
          [.69, .49],
          [.93, .60],
          [1, .78],
          [.91, .93],
          [.63, 1],
          [.26, .98],
          [0, .88],
        ]
      ],
    ],
    '4': [
      [
        [
          [.7, 0],
          [0, .65],
          [1, .65]
        ],
        [
          [.7, 0],
          [.7, 1]
        ]
      ],
      [
        [
          [.7, 0],
          [0, .65],
          [1, .65],
          [.7, .65],
          [.7, 1]
        ]
      ],
    ],
    '7': [
      [
        [
          [0, 0],
          [1, 0],
          [.35, 1]
        ],
        [
          [.35, .5],
          [.8, .5]
        ]
      ],
    ],
    '8': [
      [
        [
          [.5, 0],
          [.15, .05],
          [.03, .2],
          [.15, .34],
          [.5, .5],
          [.87, .65],
          [1, .82],
          [.85, .96],
          [.5, 1],
          [.15, .95],
          [0, .8],
          [.15, .65],
          [.5, .5],
          [.85, .34],
          [.97, .19],
          [.85, .05],
          [.5, 0]
        ]
      ],
      [
        [
          [.5, .5],
          [.1, .32],
          [.08, .13],
          [.3, 0],
          [.72, 0],
          [.93, .14],
          [.9, .32],
          [.5, .5],
          [.1, .68],
          [0, .85],
          [.2, 1],
          [.75, 1],
          [1, .85],
          [.9, .68],
          [.5, .5]
        ]
      ],
    ],
  };

  static final Map<String, List<_DigitShape>> _references = {
    for (final entry in templates.entries)
      entry.key: [
        for (final shape in [entry.value, ...?_variants[entry.key]])
          if (_shape(shape
                  .map((s) =>
                      s.map((p) => Offset(p[0] * 100, p[1] * 100)).toList())
                  .toList())
              case final shape?)
            shape,
      ],
  };

  static _DigitShape? _shape(List<List<Offset>> strokes) {
    final points = strokes.expand((s) => s).toList();
    if (points.length < 2) return null;
    final xs = points.map((p) => p.dx), ys = points.map((p) => p.dy);
    final left = xs.reduce(math.min), top = ys.reduce(math.min);
    final width = xs.reduce(math.max) - left,
        height = ys.reduce(math.max) - top;
    if (math.max(width, height) < 5) return null;
    // Normalize position and size, keeping narrow strokes narrow.
    final sx = 36 / math.max(width, height * .45);
    final sy = 36 / math.max(height, width * .55);
    Offset map(Offset p) => Offset(24 + (p.dx - left - width / 2) * sx,
        24 + (p.dy - top - height / 2) * sy);
    const size = 48;
    final ink = List<bool>.filled(size * size, false);
    void stamp(Offset p) {
      for (int y = math.max(0, (p.dy - 2.2).floor());
          y <= math.min(size - 1, (p.dy + 2.2).ceil());
          y++) {
        for (int x = math.max(0, (p.dx - 2.2).floor());
            x <= math.min(size - 1, (p.dx + 2.2).ceil());
            x++) {
          if ((Offset(x.toDouble(), y.toDouble()) - p).distanceSquared <=
              4.84) {
            ink[y * size + x] = true;
          }
        }
      }
    }

    for (final stroke in strokes) {
      if (stroke.isEmpty) continue;
      stamp(map(stroke.first));
      for (int i = 1; i < stroke.length; i++) {
        final a = map(stroke[i - 1]), b = map(stroke[i]);
        final steps = math.max(1, ((b - a).distance * 2).ceil());
        for (int j = 1; j <= steps; j++) {
          stamp(Offset.lerp(a, b, j / steps)!);
        }
      }
    }
    final cloud = <int>[
      for (int i = 0; i < ink.length; i++)
        if (ink[i]) i,
    ];
    final seen = List<bool>.filled(size * size, false);
    int flood(int start) {
      final queue = <int>[start];
      seen[start] = true;
      for (int head = 0; head < queue.length; head++) {
        final n = queue[head], x = n % size, y = n ~/ size;
        for (final next in [
          if (x > 0) n - 1,
          if (x < size - 1) n + 1,
          if (y > 0) n - size,
          if (y < size - 1) n + size,
        ]) {
          if (!ink[next] && !seen[next]) {
            seen[next] = true;
            queue.add(next);
          }
        }
      }
      return queue.length;
    }

    flood(0);
    int holes = 0;
    for (int i = 0; i < ink.length; i++) {
      if (!ink[i] && !seen[i] && flood(i) >= 14) holes++;
    }
    return _DigitShape(cloud, math.min(holes, 3), _distanceMap(ink));
  }

  // Two-pass chamfer distance transform on the normalized 48×48 raster.
  static List<double> _distanceMap(List<bool> ink) {
    const size = 48;
    final d = [for (final pixel in ink) pixel ? 0.0 : 1000.0];
    const diagonal = 1.41421356237;
    for (int y = 0; y < size; y++) {
      for (int x = 0; x < size; x++) {
        final i = y * size + x;
        if (x > 0) d[i] = math.min(d[i], d[i - 1] + 1);
        if (y > 0) {
          d[i] = math.min(d[i], d[i - size] + 1);
          if (x > 0) d[i] = math.min(d[i], d[i - size - 1] + diagonal);
          if (x < size - 1) d[i] = math.min(d[i], d[i - size + 1] + diagonal);
        }
      }
    }
    for (int y = size - 1; y >= 0; y--) {
      for (int x = size - 1; x >= 0; x--) {
        final i = y * size + x;
        if (x < size - 1) d[i] = math.min(d[i], d[i + 1] + 1);
        if (y < size - 1) {
          d[i] = math.min(d[i], d[i + size] + 1);
          if (x > 0) d[i] = math.min(d[i], d[i + size - 1] + diagonal);
          if (x < size - 1) d[i] = math.min(d[i], d[i + size + 1] + diagonal);
        }
      }
    }
    return d;
  }

  static double _distance(_DigitShape a, _DigitShape b) {
    double directed(List<int> from, List<double> distances) {
      double sum = 0;
      for (final p in from) sum += distances[p];
      return sum / from.length;
    }

    return (directed(a.cloud, b.distances) + directed(b.cloud, a.distances)) /
            2 +
        (a.holes - b.holes).abs() * 5.0;
  }

  /// Returns null for ambiguous or poorly matching input so the user can retry.
  static String? recognize(List<List<Offset>> strokes) {
    final input = _shape(strokes);
    if (input == null || input.cloud.length < 20) return null;
    final scores = <MapEntry<String, double>>[];
    for (final entry in _references.entries) {
      double best = double.infinity;
      for (final reference in entry.value) {
        best = math.min(best, _distance(input, reference));
      }
      scores.add(MapEntry(entry.key, best));
    }
    scores.sort((a, b) => a.value.compareTo(b.value));
    if (scores.first.value > 4.8 ||
        scores[1].value - scores.first.value < .35) {
      return null;
    }
    if (scores.first.key == '6' && isOpenSixStroke(strokes)) return null;
    if (scores.first.key == '6' || scores.first.key == '9') {
      return sixOrNineFromLoop(strokes) ?? scores.first.key;
    }
    return scores.first.key;
  }
}

class _DigitShape {
  final List<int> cloud;
  final int holes;
  final List<double> distances;
  const _DigitShape(this.cloud, this.holes, this.distances);
}
