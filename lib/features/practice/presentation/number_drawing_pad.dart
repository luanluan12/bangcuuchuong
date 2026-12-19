import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import '../../../core/widgets/game_motion.dart';
import 'answer_field.dart';

/// Recognizes digits written from left to right. Overlapping strokes belong
/// to the same digit, allowing multi-stroke digits such as 4.
int? recognizeDrawnNumber(List<List<Offset>> strokes) {
  final nonempty = strokes.where((s) => s.isNotEmpty).toList();
  if (nonempty.isEmpty) return null;
  double height = 0;
  final bounds = <({double left, double right, List<Offset> stroke})>[];
  for (final stroke in nonempty) {
    final xs = stroke.map((p) => p.dx), ys = stroke.map((p) => p.dy);
    height = math.max(height, ys.reduce(math.max) - ys.reduce(math.min));
    bounds.add((
      left: xs.reduce(math.min),
      right: xs.reduce(math.max),
      stroke: stroke
    ));
  }
  if (height < 8) return null;
  bounds.sort((a, b) => a.left.compareTo(b.left));
  final groups = <List<List<Offset>>>[];
  double right = double.negativeInfinity;
  final gap = height * .09;
  for (final b in bounds) {
    if (groups.isEmpty || b.left > right + gap) {
      groups.add([]);
      right = b.right;
    } else {
      right = math.max(right, b.right);
    }
    groups.last.add(b.stroke);
  }
  final digits = <String>[];
  for (final group in groups) {
    final digit = DigitRecognizer.recognize(group);
    if (digit == null) return null;
    digits.add(digit);
  }
  return int.tryParse(digits.join());
}

/// Checks after a pause in drawing, then advances only on a correct answer.
class NumberDrawingPad extends StatefulWidget {
  final int expectedAnswer;
  final ValueChanged<int> onAnswer;
  const NumberDrawingPad(
      {super.key, required this.expectedAnswer, required this.onAnswer});
  @override
  State<NumberDrawingPad> createState() => _NumberDrawingPadState();
}

class _NumberDrawingPadState extends State<NumberDrawingPad> {
  final strokes = <List<Offset>>[];
  Timer? idle, advance;
  int? pointer, recognized;
  bool correct = false;

  void checkAfterPause() {
    idle?.cancel();
    idle = Timer(const Duration(milliseconds: 1000), () {
      if (!mounted || pointer != null || correct) return;
      final value = recognizeDrawnNumber(strokes);
      setState(() {
        recognized = value;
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
      pointer = null;
      recognized = null;
      correct = false;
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
          const Text('Vẽ đáp án từ trái sang phải. Hệ thống sẽ tự kiểm tra.'),
          const SizedBox(height: 8),
          Stack(children: [
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: correct ? const Color(0xffe2f7e8) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: correct ? Colors.green : const Color(0xff80cbaa),
                    width: 2),
              ),
              child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Listener(
                    onPointerDown: (e) {
                      if (pointer != null || correct) return;
                      idle?.cancel();
                      setState(() {
                        pointer = e.pointer;
                        recognized = null;
                        strokes.add([e.localPosition]);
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
                          painter: _RainbowPainter(strokes),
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
                child: const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text('Chính xác! Câu tiếp theo…',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.green, fontWeight: FontWeight.w900)),
                ))
          else if (recognized != null)
            Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                    'Nhận diện: $recognized. Vẽ tiếp hoặc xóa để thử lại.',
                    textAlign: TextAlign.center))
          else if (strokes.isNotEmpty && pointer == null)
            const Text('Vẽ rõ hơn hoặc xóa nét để thử lại.',
                textAlign: TextAlign.center),
          Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: correct ? null : clear,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Xóa nét'),
              )),
        ],
      );
}

class _RainbowPainter extends CustomPainter {
  final List<List<Offset>> strokes;
  _RainbowPainter(this.strokes);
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
    for (final stroke in strokes) {
      if (stroke.isEmpty) continue;
      paint.color = colors[dot++ % colors.length];
      canvas.drawCircle(stroke.first, 4.5, paint);
      for (int i = 1; i < stroke.length; i++) {
        final a = stroke[i - 1], b = stroke[i];
        final count = math.max(1, ((b - a).distance / 10).ceil());
        for (int j = 1; j <= count; j++) {
          paint.color = colors[dot++ % colors.length];
          canvas.drawCircle(Offset.lerp(a, b, j / count)!, 4.5, paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RainbowPainter oldDelegate) => true;
}
