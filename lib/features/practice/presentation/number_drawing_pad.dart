import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

import 'package:flutter/gestures.dart';
import '../../../core/widgets/game_motion.dart';
import '../../../core/recognition/digit_model.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'answer_field.dart';

/// Recognizes digits written from left to right. Strokes with substantial
/// horizontal overlap belong to the same digit (for example, the crossbar and
/// stem of 4). A small edge overlap is treated as the join between adjacent
/// digits, such as a 1 with a long foot followed by 0.
List<List<List<Offset>>>? _groupStrokes(List<List<Offset>> strokes) {
  final nonempty = strokes.where((s) => s.isNotEmpty).toList();
  if (nonempty.isEmpty) return null;
  double height = 0;
  final bounds =
      <({double left, double right, double width, List<Offset> stroke})>[];
  for (final stroke in nonempty) {
    final xs = stroke.map((p) => p.dx), ys = stroke.map((p) => p.dy);
    height = math.max(height, ys.reduce(math.max) - ys.reduce(math.min));
    bounds.add((
      left: xs.reduce(math.min),
      right: xs.reduce(math.max),
      width: xs.reduce(math.max) - xs.reduce(math.min),
      stroke: stroke
    ));
  }
  if (height < 8) return null;
  bounds.sort((a, b) => a.left.compareTo(b.left));
  final groups = <List<List<Offset>>>[];
  double right = double.negativeInfinity;
  double narrowestStroke = double.infinity;
  final gap = height * .09;
  for (final b in bounds) {
    final overlap = math.max(0.0, right - b.left);
    final smallEdgeOverlap = groups.isNotEmpty &&
        overlap > 0 &&
        overlap < height * .14 &&
        overlap < math.min(narrowestStroke, b.width) * .18;
    if (groups.isEmpty || b.left > right + gap || smallEdgeOverlap) {
      groups.add([]);
      right = b.right;
      narrowestStroke = b.width;
    } else {
      right = math.max(right, b.right);
      narrowestStroke = math.min(narrowestStroke, b.width);
    }
    groups.last.add(b.stroke);
  }
  return groups;
}

/// Template helper retained for local diagnostics.
int? recognizeDrawnNumber(List<List<Offset>> strokes) {
  final groups = _groupStrokes(strokes);
  if (groups == null) return null;
  final digits = <String>[];
  for (final group in groups) {
    final digit = DigitRecognizer.recognize(group);
    if (digit == null) return null;
    digits.add(digit);
  }
  return int.tryParse(digits.join());
}

typedef DigitPredictor = Future<String?> Function(List<List<Offset>> strokes);

enum DrawingBrush {
  rainbow(Icons.palette_rounded),
  pencil(Icons.edit_rounded),
  ink(Icons.brush_rounded),
  neon(Icons.auto_awesome_rounded),
  sparkle(Icons.star_rounded);

  final IconData icon;
  const DrawingBrush(this.icon);

  String localizedName(L10n l10n) => switch (this) {
        DrawingBrush.rainbow => l10n.brushRainbow,
        DrawingBrush.pencil => l10n.brushPencil,
        DrawingBrush.ink => l10n.brushInk,
        DrawingBrush.neon => l10n.brushNeon,
        DrawingBrush.sparkle => l10n.brushSparkle,
      };
}

Future<int?> recognizeWithModel(List<List<Offset>> strokes,
    {DigitPredictor? predict}) async {
  final groups = _groupStrokes(strokes);
  if (groups == null) return null;
  final digits = <String>[];
  for (final group in groups) {
    final digit = await (predict ?? DigitModel.instance.predict)(group);
    if (digit == null) return null;
    digits.add(digit);
  }
  return int.tryParse(digits.join());
}

/// Checks after a pause in drawing, then advances only on a correct answer.
class NumberDrawingPad extends StatefulWidget {
  final int expectedAnswer;
  final ValueChanged<int> onAnswer;
  final DigitPredictor? predict;
  final DrawingBrush brush;
  final ValueChanged<DrawingBrush>? onBrushChanged;
  const NumberDrawingPad(
      {super.key,
      required this.expectedAnswer,
      required this.onAnswer,
      this.predict,
      this.brush = DrawingBrush.rainbow,
      this.onBrushChanged});
  @override
  State<NumberDrawingPad> createState() => _NumberDrawingPadState();
}

class _NumberDrawingPadState extends State<NumberDrawingPad> {
  final strokes = <List<Offset>>[];
  final strokeBrushes = <DrawingBrush>[];
  late DrawingBrush localBrush = widget.brush;
  DrawingBrush get activeBrush =>
      widget.onBrushChanged == null ? localBrush : widget.brush;

  void selectBrush(DrawingBrush value) {
    setState(() => localBrush = value);
    widget.onBrushChanged?.call(value);
  }

  Timer? idle, advance;
  int? pointer;
  bool correct = false;
  bool checked = false;
  bool modelError = false;
  int revision = 0;

  void checkAfterPause() {
    idle?.cancel();
    idle = Timer(const Duration(milliseconds: 1000), () async {
      if (!mounted || pointer != null || correct) return;
      final current = revision;
      int? value;
      try {
        value = await recognizeWithModel(strokes.map(List<Offset>.of).toList(),
            predict: widget.predict);
      } catch (_) {
        if (mounted && current == revision) setState(() => modelError = true);
        return;
      }
      if (!mounted || current != revision || pointer != null) return;
      setState(() {
        modelError = false;
        checked = true;
        correct = value != null && value == widget.expectedAnswer;
      });
      if (correct) {
        advance = Timer(const Duration(milliseconds: 800), () {
          if (mounted && correct) widget.onAnswer(value!);
        });
      }
    });
  }

  void clear() {
    idle?.cancel();
    advance?.cancel();
    setState(() {
      strokes.clear();
      strokeBrushes.clear();
      pointer = null;
      correct = false;
      checked = false;
      modelError = false;
      revision++;
    });
  }

  @override
  void dispose() {
    idle?.cancel();
    advance?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(L10n.of(context)!.drawingAutoCheck),
          const SizedBox(height: 8),
          SizedBox(
            height: 46,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: DrawingBrush.values.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (context, index) {
                final item = DrawingBrush.values[index];
                final brushName = item.localizedName(L10n.of(context)!);
                return Tooltip(
                  message: brushName,
                  child: Semantics(
                    label: brushName,
                    selected: activeBrush == item,
                    button: true,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: correct || pointer != null
                          ? null
                          : () => selectBrush(item),
                      child: Container(
                        width: 46,
                        height: 44,
                        decoration: BoxDecoration(
                          color: activeBrush == item
                              ? const Color(0xffd3eaf5)
                              : const Color(0xfff1f5f7),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: activeBrush == item
                                  ? const Color(0xff2586af)
                                  : const Color(0xffcbdce2),
                              width: activeBrush == item ? 2 : 1),
                        ),
                        child: CustomPaint(painter: _BrushTipPainter(item)),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Stack(children: [
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: correct
                    ? const Color(0xffe2f7e8)
                    : checked
                        ? const Color(0xffffeeee)
                        : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: correct
                        ? Colors.green
                        : checked
                            ? Colors.red
                            : const Color(0xff80cbaa),
                    width: 2),
              ),
              child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Listener(
                    onPointerDown: (e) {
                      if (pointer != null || correct) return;
                      idle?.cancel();
                      setState(() {
                        revision++;
                        modelError = false;
                        pointer = e.pointer;
                        checked = false;
                        strokes.add([e.localPosition]);
                        strokeBrushes.add(activeBrush);
                      });
                    },
                    onPointerMove: (e) {
                      if (e.pointer == pointer && strokes.isNotEmpty) {
                        setState(() => strokes.last.add(e.localPosition));
                      }
                    },
                    onPointerUp: (e) {
                      if (e.pointer == pointer) {
                        pointer = null;
                        checkAfterPause();
                      }
                    },
                    onPointerCancel: (e) {
                      if (e.pointer == pointer) {
                        pointer = null;
                        checkAfterPause();
                      }
                    },
                    child: RawGestureDetector(
                      behavior: HitTestBehavior.opaque,
                      gestures: {
                        EagerGestureRecognizer:
                            GestureRecognizerFactoryWithHandlers<
                                    EagerGestureRecognizer>(
                                () => EagerGestureRecognizer(), (_) {}),
                      },
                      child: CustomPaint(
                          painter: _RainbowPainter(strokes, strokeBrushes),
                          child: const SizedBox.expand()),
                    ),
                  )),
            ),
            if (correct)
              Positioned(
                  top: 10,
                  right: 10,
                  child: CorrectPulse(
                      correct: true,
                      child: const CircleAvatar(
                          backgroundColor: Colors.green,
                          child:
                              Icon(Icons.check_rounded, color: Colors.white)))),
          ]),
          if (correct)
            CorrectPulse(
                correct: true,
                child: Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    L10n.of(context)!.correctNextQuestion,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Colors.green, fontWeight: FontWeight.normal),
                  ),
                ))
          else if (modelError)
            Text(L10n.of(context)!.recognitionModelMissing),
          Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: correct ? null : clear,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(L10n.of(context)!.clearDrawing),
              )),
        ],
      );
}

class _BrushTipPainter extends CustomPainter {
  final DrawingBrush brush;
  const _BrushTipPainter(this.brush);

  @override
  void paint(Canvas canvas, Size size) {
    final color = switch (brush) {
      DrawingBrush.rainbow => const Color(0xff8656d9),
      DrawingBrush.pencil => const Color(0xff677480),
      DrawingBrush.ink => const Color(0xff2465c7),
      DrawingBrush.neon => const Color(0xffc043e8),
      DrawingBrush.sparkle => const Color(0xffffa620),
    };
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(math.pi / 4);
    final body = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-5, -17, 10, 23), const Radius.circular(3));
    final paint = Paint()
      ..shader = LinearGradient(
        colors: brush == DrawingBrush.rainbow
            ? const [
                Color(0xffff526b),
                Color(0xffffd03b),
                Color(0xff32bf83),
                Color(0xff3989ef)
              ]
            : [color.withValues(alpha: .65), color],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(body.outerRect);
    canvas.drawRRect(body, paint);
    final tip = Path()
      ..moveTo(-5, 4)
      ..lineTo(5, 4)
      ..lineTo(0, 15)
      ..close();
    canvas.drawPath(
        tip,
        Paint()
          ..color =
              brush == DrawingBrush.pencil ? const Color(0xffd6ab76) : color);
    canvas.drawCircle(
        const Offset(0, 14), 1.8, Paint()..color = const Color(0xff344454));
    canvas.restore();
    if (brush == DrawingBrush.neon || brush == DrawingBrush.sparkle) {
      final p = Paint()..color = color;
      canvas.drawCircle(const Offset(35, 9), 2.5, p);
      canvas.drawCircle(const Offset(9, 30), 1.8, p);
    }
  }

  @override
  bool shouldRepaint(covariant _BrushTipPainter oldDelegate) =>
      brush != oldDelegate.brush;
}

class _RainbowPainter extends CustomPainter {
  final List<List<Offset>> strokes;
  final List<DrawingBrush> brushes;
  _RainbowPainter(this.strokes, this.brushes);
  static const colors = [
    Color(0xffed4066),
    Color(0xffff9d20),
    Color(0xffffcc32),
    Color(0xff38b976),
    Color(0xff268fe8),
    Color(0xffa347ca)
  ];
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    int dot = 0;
    for (int index = 0; index < strokes.length; index++) {
      final stroke = strokes[index];
      if (stroke.isEmpty) continue;
      final brush = brushes[index];
      if (brush == DrawingBrush.pencil ||
          brush == DrawingBrush.ink ||
          brush == DrawingBrush.neon) {
        final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
        for (final p in stroke.skip(1)) {
          path.lineTo(p.dx, p.dy);
        }
        final color = switch (brush) {
          DrawingBrush.pencil => const Color(0xff59636e),
          DrawingBrush.ink => const Color(0xff2465c7),
          _ => const Color(0xffc043e8),
        };
        final line = Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = brush == DrawingBrush.pencil ? 3 : 6;
        if (brush == DrawingBrush.neon) {
          canvas.drawPath(
              path,
              Paint()
                ..color = color.withValues(alpha: .65)
                ..style = PaintingStyle.stroke
                ..strokeWidth = 12
                ..strokeCap = StrokeCap.round
                ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
        }
        canvas.drawPath(path, line);
        canvas.drawCircle(
            stroke.first, line.strokeWidth / 2, Paint()..color = color);
        continue;
      }
      paint.color = colors[dot++ % colors.length];
      canvas.drawCircle(stroke.first, 4.5, paint);
      for (int i = 1; i < stroke.length; i++) {
        final a = stroke[i - 1], b = stroke[i];
        final count = math.max(1, ((b - a).distance / 10).ceil());
        for (int j = 1; j <= count; j++) {
          paint.color = colors[dot++ % colors.length];
          final point = Offset.lerp(a, b, j / count)!;
          if (brush == DrawingBrush.sparkle) {
            final star = Path();
            for (int k = 0; k < 8; k++) {
              final angle = k * math.pi / 4 - math.pi / 2;
              final radius = k.isEven ? 7.0 : 2.5;
              final p =
                  point + Offset(math.cos(angle), math.sin(angle)) * radius;
              if (k == 0) {
                star.moveTo(p.dx, p.dy);
              } else {
                star.lineTo(p.dx, p.dy);
              }
            }
            canvas.drawPath(star..close(), paint);
          } else {
            canvas.drawCircle(point, 4.5, paint);
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RainbowPainter oldDelegate) => true;
}
