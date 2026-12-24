import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import 'package:flutter/services.dart';
import '../../../l10n/generated/app_localizations.dart';

import '../../../core/widgets/common_app_bar.dart';
import '../../../core/widgets/game_result_dialog.dart';
import '../domain/arcade_games.dart';
import 'maze_art.dart';
import 'maze_door_dialog.dart';

class MazeGame extends StatefulWidget {
  const MazeGame({super.key});
  @override
  State<MazeGame> createState() => _MazeGameState();
}

class _MazeGameState extends State<MazeGame> {
  final random = Random();
  late MathMaze maze;
  ArcadePoint player = MathMaze.start;
  final opened = <ArcadePoint>{};
  bool doorOpen = false;
  String notice = '';
  bool finishing = false;

  @override
  void initState() {
    super.initState();
    reset();
  }

  void reset() {
    maze = MathMaze.generate(random);
    player = MathMaze.start;
    opened.clear();
    doorOpen = false;
    notice = '';
    finishing = false;
  }

  void move(ArcadeDirection direction) {
    if (doorOpen || finishing) return;
    final next = direction.step(player);
    if (!maze.canMove(next)) return;
    if (maze.gates.contains(next) && !opened.contains(next)) {
      openDoor(next);
      return;
    }
    setState(() {
      player = next;
      notice = '';
      if (player == maze.exit) finishing = true;
    });
    if (finishing) finish();
  }

  Future<void> openDoor(ArcadePoint next) async {
    setState(() {
      doorOpen = true;
      notice = '';
    });
    final question = ArcadeQuestion.random(random);
    final solved = await showMazeDoorDialog(context,
        question: question, choices: question.choices(random));
    if (!mounted) return;
    setState(() {
      doorOpen = false;
      if (solved) {
        opened.add(next);
        player = next;
        notice = L10n.of(context)!.mazeDoorOpened;
      }
    });
    if (solved && player == maze.exit) {
      setState(() => finishing = true);
      finish();
    }
  }

  Future<void> finish() async {
    final action = await showGameResultDialog(context,
        won: true,
        title: L10n.of(context)!.mazeEscaped,
        description: L10n.of(context)!.mazeGatesOpened('${opened.length}'));
    if (!mounted) return;
    if (action == GameResultAction.replay) {
      setState(reset);
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: const CommonAppBar(),
        backgroundColor: const Color(0xffeef5fb),
        body: SafeArea(
          child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 490),
                child: Focus(
                  autofocus: true,
                  onKeyEvent: (_, event) => _handleKey(event, move),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
                    child: Column(children: [
                      MazeAdventureBanner(
                          opened: opened.length, total: maze.gates.length),
                      const SizedBox(height: 16),
                      AnimatedMazeBoard(
                          key: ValueKey(maze),
                          maze: maze,
                          player: player,
                          opened: opened,
                          onSwipe: move),
                      const SizedBox(height: 12),
                      const MazeLegend(),
                      const SizedBox(height: 16),
                      MazeDirectionControls(onDirection: move),
                      if (notice.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(notice,
                              style: const TextStyle(
                                  color: Color(0xff425f86),
                                  fontWeight: FontWeight.normal)),
                        ),
                    ]),
                  ),
                ),
              )),
        ),
      );
}

class SnakeAnswerGame extends StatefulWidget {
  final AnswerSnake Function()? createSnake;
  const SnakeAnswerGame({super.key, this.createSnake});
  @override
  State<SnakeAnswerGame> createState() => _SnakeAnswerGameState();
}

class _SnakeAnswerGameState extends State<SnakeAnswerGame>
    with WidgetsBindingObserver {
  final random = Random();
  late AnswerSnake snake;
  Timer? timer;
  ArcadeDirection next = ArcadeDirection.right;
  bool running = false, started = false, finished = false, queued = false;
  String notice = '';

  AnswerSnake newSnake() => widget.createSnake?.call() ?? AnswerSnake(random);

  @override
  void initState() {
    super.initState();
    snake = newSnake();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && running) pause();
  }

  void schedule() {
    timer?.cancel();
    if (!running) return;
    timer =
        Timer(Duration(milliseconds: max(180, 460 - snake.score * 30)), tick);
  }

  void start() {
    setState(() {
      if (finished) snake = newSnake();
      started = true;
      finished = false;
      running = true;
      queued = false;
      next = snake.direction;
      notice = '';
    });
    schedule();
  }

  void pause() {
    timer?.cancel();
    if (mounted) setState(() => running = false);
  }

  void steer(ArcadeDirection direction) {
    if (!running || queued || snake.direction.opposite(direction)) return;
    next = direction;
    queued = true;
  }

  void tick() {
    if (!mounted || !running) return;
    final step = snake.step(next);
    setState(() {
      queued = false;
      next = snake.direction;
      final l10n = L10n.of(context)!;
      notice = switch (step) {
        SnakeStep.correct => l10n.snakeCorrect,
        SnakeStep.wrong => l10n.snakeWrongFood,
        SnakeStep.collision => l10n.snakeCollision,
        _ => notice,
      };
      if (step == SnakeStep.won ||
          step == SnakeStep.lost ||
          step == SnakeStep.wrong) {
        running = false;
        finished = true;
      }
    });
    if (finished) {
      finish(step == SnakeStep.won, wrongAnswer: step == SnakeStep.wrong);
    } else {
      schedule();
    }
  }

  Future<void> finish(bool won, {bool wrongAnswer = false}) async {
    final action = await showGameResultDialog(context,
        won: won,
        title: won
            ? L10n.of(context)!.snakeVictory
            : wrongAnswer
                ? L10n.of(context)!.gameNotWon
                : L10n.of(context)!.snakeOutOfLives,
        description: L10n.of(context)!.snakeScoreSummary(
            '${snake.score}',
            '${AnswerSnake.goal}',
            wrongAnswer ? '${L10n.of(context)!.snakeWrongFood} ' : ''));
    if (!mounted) return;
    if (action == GameResultAction.replay) {
      start();
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: const CommonAppBar(),
        backgroundColor: const Color(0xffedf7ef),
        body: SafeArea(
          child: Center(
              child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 490),
            child: Focus(
              autofocus: true,
              onKeyEvent: (_, event) => _handleKey(event, steer),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
                child: Column(children: [
                  _ArcadeHeading(
                      title: L10n.of(context)!.answerSnake,
                      subtitle: L10n.of(context)!.snakeDescription,
                      icon: Icons.route_rounded,
                      color: Color(0xff24845d)),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18)),
                    child: Row(children: [
                      Expanded(
                          child: Text(snake.question.text,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontSize: 25,
                                  fontWeight: FontWeight.normal,
                                  color: Color(0xff205d43)))),
                      Text('${snake.score}/${AnswerSnake.goal}',
                          style:
                              const TextStyle(fontWeight: FontWeight.normal)),
                      const SizedBox(width: 8),
                      Icon(Icons.favorite_rounded,
                          color: Colors.red.shade400, size: 18),
                      Text('${snake.lives}',
                          style:
                              const TextStyle(fontWeight: FontWeight.normal)),
                    ]),
                  ),
                  const SizedBox(height: 10),
                  _ArcadeBoard(
                      size: AnswerSnake.size,
                      label: L10n.of(context)!.snakeBoard,
                      onSwipe: steer,
                      painter: _SnakePainter(snake)),
                  const SizedBox(height: 10),
                  if (!running)
                    FilledButton.icon(
                        onPressed: start,
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: Text(started
                            ? L10n.of(context)!.resume
                            : L10n.of(context)!.start))
                  else
                    OutlinedButton.icon(
                        onPressed: pause,
                        icon: const Icon(Icons.pause_rounded),
                        label: Text(L10n.of(context)!.pause)),
                  _DirectionPad(onDirection: steer),
                  if (notice.isNotEmpty)
                    Text(notice,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Color(0xff376650),
                            fontWeight: FontWeight.normal)),
                ]),
              ),
            ),
          )),
        ),
      );
}

KeyEventResult _handleKey(KeyEvent event, ValueChanged<ArcadeDirection> move) {
  if (event is! KeyDownEvent) return KeyEventResult.ignored;
  final direction = switch (event.logicalKey) {
    LogicalKeyboardKey.arrowUp => ArcadeDirection.up,
    LogicalKeyboardKey.arrowDown => ArcadeDirection.down,
    LogicalKeyboardKey.arrowLeft => ArcadeDirection.left,
    LogicalKeyboardKey.arrowRight => ArcadeDirection.right,
    _ => null,
  };
  if (direction == null) return KeyEventResult.ignored;
  move(direction);
  return KeyEventResult.handled;
}

class _ArcadeHeading extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final Color color;
  const _ArcadeHeading(
      {required this.title,
      required this.subtitle,
      required this.icon,
      required this.color});
  @override
  Widget build(BuildContext context) => Row(children: [
        CircleAvatar(
            backgroundColor: color.withValues(alpha: .14),
            child: Icon(icon, color: color)),
        const SizedBox(width: 10),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: TextStyle(
                  fontSize: 23, fontWeight: FontWeight.normal, color: color)),
          Text(subtitle,
              style: const TextStyle(fontSize: 14, color: Color(0xff536f7b))),
        ])),
      ]);
}

class _DirectionPad extends StatelessWidget {
  final ValueChanged<ArcadeDirection> onDirection;
  const _DirectionPad({required this.onDirection});
  @override
  Widget build(BuildContext context) {
    Widget button(ArcadeDirection d, IconData icon) => IconButton.filledTonal(
          tooltip: switch (d) {
            ArcadeDirection.up => L10n.of(context)!.directionUp,
            ArcadeDirection.down => L10n.of(context)!.directionDown,
            ArcadeDirection.left => L10n.of(context)!.directionLeft,
            ArcadeDirection.right => L10n.of(context)!.directionRight,
          },
          onPressed: () => onDirection(d),
          icon: Icon(icon),
        );
    return Column(mainAxisSize: MainAxisSize.min, children: [
      button(ArcadeDirection.up, Icons.keyboard_arrow_up_rounded),
      Row(mainAxisSize: MainAxisSize.min, children: [
        button(ArcadeDirection.left, Icons.keyboard_arrow_left_rounded),
        button(ArcadeDirection.down, Icons.keyboard_arrow_down_rounded),
        button(ArcadeDirection.right, Icons.keyboard_arrow_right_rounded),
      ]),
    ]);
  }
}

class _ArcadeBoard extends StatelessWidget {
  final int size;
  final String label;
  final ValueChanged<ArcadeDirection> onSwipe;
  final CustomPainter painter;
  const _ArcadeBoard(
      {required this.size,
      required this.label,
      required this.onSwipe,
      required this.painter});
  @override
  Widget build(BuildContext context) => Semantics(
        label: label,
        child: GestureDetector(
          onHorizontalDragEnd: (details) {
            final v = details.primaryVelocity ?? 0;
            if (v.abs() >= 30) {
              onSwipe(v > 0 ? ArcadeDirection.right : ArcadeDirection.left);
            }
          },
          onVerticalDragEnd: (details) {
            final v = details.primaryVelocity ?? 0;
            if (v.abs() >= 30) {
              onSwipe(v > 0 ? ArcadeDirection.down : ArcadeDirection.up);
            }
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: AspectRatio(
                aspectRatio: 1, child: CustomPaint(painter: painter)),
          ),
        ),
      );
}

class _SnakePainter extends CustomPainter {
  final List<ArcadePoint> body;
  final Map<ArcadePoint, int> food;
  final ArcadeDirection direction;
  _SnakePainter(AnswerSnake snake)
      : body = List.of(snake.body),
        food = Map.of(snake.food),
        direction = snake.direction;
  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / AnswerSnake.size;
    final paint = Paint()..isAntiAlias = true;
    canvas.drawColor(const Color(0xfff4fbf3), BlendMode.src);
    for (int i = 0; i <= AnswerSnake.size; i++) {
      paint.color = const Color(0xffdcebdc);
      canvas.drawLine(
          Offset(i * unit, 0), Offset(i * unit, size.height), paint);
      canvas.drawLine(Offset(0, i * unit), Offset(size.width, i * unit), paint);
    }
    Offset center(ArcadePoint p) =>
        Offset((p.$1 + .5) * unit, (p.$2 + .5) * unit);
    for (final entry in food.entries) {
      final c = center(entry.key);
      paint.color = const Color(0xffffd27b);
      canvas.drawCircle(c, unit * .44, paint);
      final text = TextPainter(
          text: TextSpan(
              text: '${entry.value}',
              style: TextStyle(
                  color: const Color(0xff644214),
                  fontWeight: FontWeight.normal,
                  fontSize: unit * .43)),
          textDirection: TextDirection.ltr)
        ..layout();
      text.paint(canvas, c - Offset(text.width / 2, text.height / 2));
    }
    for (int i = body.length - 1; i >= 0; i--) {
      paint.color = i == 0 ? const Color(0xff176b45) : const Color(0xff49a76e);
      canvas.drawCircle(center(body[i]), unit * .46, paint);
    }
    final head = center(body.first);
    final forward = Offset(direction.dx.toDouble(), direction.dy.toDouble());
    final sideways = Offset(-forward.dy, forward.dx);
    for (final sign in [-1.0, 1.0]) {
      final eye =
          head + forward * (unit * .16) + sideways * (sign * unit * .19);
      paint.color = Colors.white;
      canvas.drawCircle(eye, unit * .13, paint);
      paint.color = const Color(0xff173c2a);
      canvas.drawCircle(eye + forward * (unit * .035), unit * .055, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SnakePainter oldDelegate) => true;
}
