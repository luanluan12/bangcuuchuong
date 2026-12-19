import 'dart:math';

import 'package:flutter/material.dart';

import 'answer_field.dart';
import 'game_frame.dart';

class CaroGame extends StatefulWidget {
  const CaroGame({super.key});
  @override
  State<CaroGame> createState() => _CaroState();
}

class _CaroState extends State<CaroGame> {
  final board = <(int, int), bool>{}; // true is the player
  final random = Random();
  Offset pan = Offset.zero, startPan = Offset.zero, startFocal = Offset.zero;
  double zoom = 1, startZoom = 1;
  bool ended = false, busy = false;
  String status = 'Chọn một ô, giải phép tính để đặt X.';
  static const cell = 42.0;
  bool won((int, int) at, bool player) {
    for (final (dx, dy) in [(1, 0), (0, 1), (1, 1), (1, -1)]) {
      int count = 1;
      for (final sign in [-1, 1]) {
        int n = 1;
        while (board[(at.$1 + dx * n * sign, at.$2 + dy * n * sign)] ==
            player) {
          count++;
          n++;
        }
      }
      if (count >= 5) return true;
    }
    return false;
  }

  (int, int) locate(Offset point, Size size) {
    final p = (point - size.center(Offset.zero) - pan) / (cell * zoom);
    return (p.dx.floor(), p.dy.floor());
  }

  (int, int) botMove() {
    final candidates = <(int, int)>{};
    for (final p in board.keys) {
      for (int x = -2; x <= 2; x++) {
        for (int y = -2; y <= 2; y++) {
          final c = (p.$1 + x, p.$2 + y);
          if (!board.containsKey(c)) candidates.add(c);
        }
      }
    }
    for (final player in [false, true]) {
      for (final c in candidates) {
        board[c] = player;
        final win = won(c, player);
        board.remove(c);
        if (win) return c;
      }
    }
    final near = candidates
        .where(
          (p) => board.keys.any(
            (q) => (p.$1 - q.$1).abs() <= 1 && (p.$2 - q.$2).abs() <= 1,
          ),
        )
        .toList();
    return near[random.nextInt(near.length)];
  }

  Future<void> play((int, int) at) async {
    if (ended || busy || board.containsKey(at)) return;
    busy = true;
    final a = random.nextInt(9) + 1, b = random.nextInt(9) + 1;
    final answer = await showDialog<int>(
      context: context,
      builder: (_) => _MoveDialog(a: a, b: b),
    );
    busy = false;
    if (!mounted || answer == null) return;
    setState(() {
      if (answer != a * b) {
        status = 'Đáp án chưa đúng. Hãy chọn lại ô.';
        return;
      }
      board[at] = true;
      if (won(at, true)) {
        ended = true;
        status = 'Bạn đã nối 5 ô! Bạn thắng!';
        return;
      }
      final bot = botMove();
      board[bot] = false;
      ended = won(bot, false);
      status = ended ? 'Máy đã nối 5 ô.' : 'Đã đặt X. Nối 5 ô để thắng!';
    });
  }

  void reset() => setState(() {
    board.clear();
    pan = Offset.zero;
    zoom = 1;
    ended = false;
    status = 'Chọn một ô, giải phép tính để đặt X.';
  });
  @override
  Widget build(BuildContext context) => GameFrame(
    title: 'Cờ Caro',
    celebrate: ended && status.contains('Bạn đã'),
    subtitle: 'Bàn cờ mở rộng • Nối 5 quân liên tiếp',
    icon: Icons.grid_on_rounded,
    accent: const Color(0xffc05272),
    background: const Color(0xfffff0f3),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GameCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Bàn cờ',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Text(
                    '${board.length} quân',
                    style: const TextStyle(color: Color(0xffa4415e)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LayoutBuilder(
                builder: (context, c) {
                  final size = Size(c.maxWidth, 340);
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: SizedBox(
                      width: size.width,
                      height: size.height,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapUp: (d) => play(locate(d.localPosition, size)),
                        onScaleStart: (d) {
                          startPan = pan;
                          startZoom = zoom;
                          startFocal = d.localFocalPoint;
                        },
                        onScaleUpdate: (d) {
                          final next = (startZoom * d.scale).clamp(.55, 2.2);
                          final center = size.center(Offset.zero);
                          final world =
                              (startFocal - center - startPan) / startZoom;
                          setState(() {
                            zoom = next;
                            pan = d.localFocalPoint - center - world * next;
                          });
                        },
                        child: CustomPaint(
                          painter: _BoardPainter(Map.of(board), pan, zoom),
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              const Text(
                'Kéo để di chuyển, chụm để phóng to. Chạm ô trống để đánh.',
                style: TextStyle(fontSize: 12, color: Color(0xff536f7b)),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                children: [
                  TextButton.icon(
                    onPressed: () => setState(() {
                      pan = Offset.zero;
                      zoom = 1;
                    }),
                    icon: const Icon(Icons.center_focus_strong),
                    label: const Text('Về giữa'),
                  ),
                  TextButton.icon(
                    onPressed: reset,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Ván mới'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          status,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ],
    ),
  );
}

class _BoardPainter extends CustomPainter {
  final Map<(int, int), bool> board;
  final Offset pan;
  final double zoom;
  _BoardPainter(this.board, this.pan, this.zoom);
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(const Color(0xfffffbfc), BlendMode.src);
    final unit = 42 * zoom, origin = size.center(Offset.zero) + pan;
    final p = Paint()
      ..color = const Color(0xffe6cbd4)
      ..strokeWidth = 1;
    double x = origin.dx % unit;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
      x += unit;
    }
    double y = origin.dy % unit;
    while (y < size.height) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
      y += unit;
    }
    for (final e in board.entries) {
      final c = origin + Offset((e.key.$1 + .5) * unit, (e.key.$2 + .5) * unit);
      if (!(Offset.zero & size).inflate(unit).contains(c)) continue;
      final r = unit * .27;
      p
        ..color = e.value ? const Color(0xffb74168) : const Color(0xff087e94)
        ..strokeWidth = 3 * zoom
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      if (e.value) {
        canvas.drawLine(c + Offset(-r, -r), c + Offset(r, r), p);
        canvas.drawLine(c + Offset(-r, r), c + Offset(r, -r), p);
      } else {
        canvas.drawCircle(c, r, p);
      }
      p.style = PaintingStyle.fill;
    }
  }

  @override
  bool shouldRepaint(covariant _BoardPainter oldDelegate) => true;
}

class _MoveDialog extends StatefulWidget {
  final int a, b;
  const _MoveDialog({required this.a, required this.b});
  @override
  State<_MoveDialog> createState() => _MoveDialogState();
}

class _MoveDialogState extends State<_MoveDialog> {
  final input = TextEditingController();
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  void submit() {
    final value = int.tryParse(input.text);
    if (value != null) Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('${widget.a} × ${widget.b} = ?'),
    content: AnswerField(controller: input, onSubmitted: submit),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Hủy'),
      ),
      FilledButton(onPressed: submit, child: const Text('Đặt X')),
    ],
  );
}
