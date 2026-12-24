import 'dart:math';

import 'package:flutter/material.dart';

import 'package:flutter/foundation.dart' show compute, kIsWeb;

import '../../../core/widgets/game_result_dialog.dart';
import '../../../core/widgets/common_app_bar.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/caro_ai.dart';
import 'game_frame.dart';

enum CaroMode { machine, twoPlayers }

class CaroGame extends StatefulWidget {
  const CaroGame({super.key});
  @override
  State<CaroGame> createState() => _CaroState();
}

class _CaroState extends State<CaroGame> {
  final board = <(int, int), bool>{}; // true is the player
  final random = Random();
  CaroMode? mode;
  bool xTurn = true;
  int generation = 0;
  Offset pan = Offset.zero, startPan = Offset.zero, startFocal = Offset.zero;
  double zoom = 1, startZoom = 1;
  bool ended = false, busy = false;
  String status = '';
  bool playerWon = false;
  static const cell = 30.0;
  bool won((int, int) at, bool player) {
    for (final (dx, dy) in [(1, 0), (0, 1), (1, 1), (1, -1)]) {
      int count = 1;
      for (final sign in [-1, 1]) {
        int n = 1;
        while (
            board[(at.$1 + dx * n * sign, at.$2 + dy * n * sign)] == player) {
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

  Future<void> play((int, int) at) async {
    final l10n = L10n.of(context)!;
    if (mode == null) return;
    if (ended || busy || board.containsKey(at)) return;
    final current = xTurn;
    final turnGeneration = generation;
    setState(() {
      board[at] = current;
      if (won(at, current)) {
        ended = true;
        status = l10n.fiveStonesConnected;
        playerWon = mode == CaroMode.twoPlayers || current;
        return;
      }
      if (mode == CaroMode.twoPlayers) {
        xTurn = !current;
        status = l10n.playerTurnMark(xTurn ? 'X' : 'O');
        return;
      }
      busy = true;
      status = l10n.machineChoosingMove;
    });
    if (ended) {
      await result(current);
      return;
    }
    if (mode != CaroMode.machine) return;
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted || generation != turnGeneration) return;
    final position = Map<CaroPoint, bool>.of(board);
    CaroPoint bot;
    try {
      bot = position.length <= 2
          ? const CaroAi(depth: 1, width: 5).chooseMove(position)
          : kIsWeb
              ? const CaroAi(depth: 3, width: 7).chooseMove(position)
              : await compute(chooseCaroMove, position);
    } catch (_) {
      bot = const CaroAi(depth: 2, width: 5).chooseMove(position);
    }
    if (!mounted || generation != turnGeneration) return;
    setState(() {
      board[bot] = false;
      ended = won(bot, false);
      busy = false;
      status = ended ? l10n.machineWonGomoku : l10n.yourTurn;
      playerWon = false;
    });
    if (ended) await result(false);
  }

  Future<void> result(bool xWon) async {
    final l10n = L10n.of(context)!;
    final action = await showGameResultDialog(
      context,
      won: mode == CaroMode.twoPlayers || xWon,
      title: mode == CaroMode.twoPlayers
          ? l10n.gomokuPlayerWon(xWon ? 'X' : 'O')
          : null,
      description: l10n.gomokuWinHint,
    );
    if (!mounted) return;
    if (action == GameResultAction.replay) reset();
    if (action == GameResultAction.close) Navigator.of(context).pop();
  }

  void reset() => setState(() {
        generation++;
        board.clear();
        pan = Offset.zero;
        zoom = 1;
        ended = false;
        busy = false;
        xTurn = true;
        playerWon = false;
        status = mode == CaroMode.twoPlayers
            ? L10n.of(context)!.playerTurnMark('X')
            : L10n.of(context)!.emptyCellHint;
      });
  @override
  Widget build(BuildContext context) {
    if (mode == null) {
      return _CaroLobby(onChoose: (choice) {
        mode = choice;
        reset();
      });
    }
    return GameFrame(
      horizontalPadding: 8,
      title: L10n.of(context)!.gomoku,
      celebrate: ended && playerWon,
      subtitle: L10n.of(context)!.gomokuSubtitle,
      icon: Icons.grid_on_rounded,
      accent: const Color(0xffc05272),
      background: const Color(0xfffff0f3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GameCard(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        L10n.of(context)!.boardLabel,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ),
                    Text(
                      L10n.of(context)!.stoneCount('${board.length}'),
                      style: const TextStyle(color: Color(0xffa4415e)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LayoutBuilder(
                  builder: (context, c) {
                    final size = Size(c.maxWidth, 400);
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
                Text(
                  L10n.of(context)!.gomokuBoardHelp,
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
                      label: Text(L10n.of(context)!.centerBoard),
                    ),
                    TextButton.icon(
                      onPressed: reset,
                      icon: const Icon(Icons.refresh),
                      label: Text(L10n.of(context)!.newGame),
                    ),
                    TextButton(
                      onPressed: () => setState(() {
                        generation++;
                        busy = false;
                        mode = null;
                      }),
                      child: Text(L10n.of(context)!.chooseMode),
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
            style: const TextStyle(fontWeight: FontWeight.normal),
          ),
        ],
      ),
    );
  }
}

class _CaroLobby extends StatelessWidget {
  final ValueChanged<CaroMode> onChoose;
  const _CaroLobby({required this.onChoose});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xfffff2f5),
        appBar: const CommonAppBar(),
        body: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                children: [
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xffffdce7), Color(0xffffe9d3)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: const Color(0xfff3c7d5)),
                    ),
                    child: Row(children: [
                      Expanded(
                          child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(L10n.of(context)!.gomoku,
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.normal,
                                color: Color(0xff873854),
                              )),
                          SizedBox(height: 6),
                          Text(L10n.of(context)!.gomokuWinHint,
                              style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.normal,
                                  color: Color(0xff654656))),
                        ],
                      )),
                      const SizedBox(width: 12),
                      const SizedBox(
                          width: 104,
                          height: 104,
                          child: CustomPaint(painter: _CaroPreview())),
                    ]),
                  ),
                  const SizedBox(height: 28),
                  Text(L10n.of(context)!.chooseMode,
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.normal,
                        color: Color(0xff382c38),
                      )),
                  const SizedBox(height: 6),
                  Text(L10n.of(context)!.chooseOpponentHint,
                      style: TextStyle(color: Color(0xff735e68))),
                  const SizedBox(height: 16),
                  _CaroModeTile(
                    icon: Icons.smart_toy_rounded,
                    title: L10n.of(context)!.playAgainstMachine,
                    subtitle: L10n.of(context)!.playerXMachineO,
                    accent: const Color(0xffa43d62),
                    tint: const Color(0xffffe1eb),
                    onTap: () => onChoose(CaroMode.machine),
                  ),
                  const SizedBox(height: 12),
                  _CaroModeTile(
                    icon: Icons.people_rounded,
                    title: L10n.of(context)!.twoPlayers,
                    subtitle: L10n.of(context)!.takeTurnsSameDevice,
                    accent: const Color(0xff6950a8),
                    tint: const Color(0xffeee6ff),
                    onTap: () => onChoose(CaroMode.twoPlayers),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _CaroModeTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final Color accent, tint;
  final VoidCallback onTap;
  const _CaroModeTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.tint,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                    color: tint, borderRadius: BorderRadius.circular(17)),
                child: Icon(icon, color: accent, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(title,
                        style: TextStyle(
                            color: accent,
                            fontSize: 19,
                            fontWeight: FontWeight.normal)),
                    const SizedBox(height: 3),
                    Text(subtitle,
                        style: const TextStyle(
                            color: Color(0xff635966), fontSize: 14)),
                  ])),
              const SizedBox(width: 6),
              Icon(Icons.arrow_forward_ios_rounded, color: accent, size: 17),
            ]),
          ),
        ),
      );
}

class _CaroPreview extends CustomPainter {
  const _CaroPreview();
  @override
  void paint(Canvas canvas, Size size) {
    final board =
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(18));
    canvas.drawRRect(board, Paint()..color = const Color(0xfffff8f7));
    canvas.save();
    canvas.clipRRect(board);
    final line = Paint()
      ..color = const Color(0xffe8c4ce)
      ..strokeWidth = 1.3;
    final cell = size.width / 4;
    for (int i = 1; i < 4; i++) {
      canvas.drawLine(Offset(cell * i, 0), Offset(cell * i, size.height), line);
      canvas.drawLine(Offset(0, cell * i), Offset(size.width, cell * i), line);
    }
    final mark = Paint()
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (final (x, y, isX) in [
      (0, 0, true),
      (1, 1, false),
      (2, 2, true),
      (3, 1, false)
    ]) {
      final center = Offset((x + .5) * cell, (y + .5) * cell);
      final d = cell * .24;
      mark.color = isX ? const Color(0xffc05272) : const Color(0xff7455b4);
      if (isX) {
        canvas.drawLine(center - Offset(d, d), center + Offset(d, d), mark);
        canvas.drawLine(center + Offset(-d, d), center + Offset(d, -d), mark);
      } else {
        canvas.drawCircle(center, d, mark);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CaroPreview oldDelegate) => false;
}

class _BoardPainter extends CustomPainter {
  final Map<(int, int), bool> board;
  final Offset pan;
  final double zoom;
  _BoardPainter(this.board, this.pan, this.zoom);
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(const Color(0xfffffbfc), BlendMode.src);
    final unit = _CaroState.cell * zoom,
        origin = size.center(Offset.zero) + pan;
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
