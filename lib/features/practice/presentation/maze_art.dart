import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../../l10n/generated/app_localizations.dart';

import '../domain/arcade_games.dart';

class ExplorerPortrait extends StatelessWidget {
  final double size;
  final bool thinking;
  const ExplorerPortrait(
      {super.key, required this.size, this.thinking = false});

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _ExplorerPainter(thinking: thinking)),
      );
}

/// The same explorer is used in the banner and on the board.
class _ExplorerPainter extends CustomPainter {
  final bool thinking;
  const _ExplorerPainter({this.thinking = false});
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 48, size.height / 48);
    final p = Paint()..isAntiAlias = true;
    void circle(double x, double y, double r, Color color) {
      p.color = color;
      canvas.drawCircle(Offset(x, y), r, p);
    }

    void box(double x, double y, double w, double h, double r, Color color) {
      p.color = color;
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
          p);
    }

    void shape(List<Offset> points, Color color) {
      p.color = color;
      canvas.drawPath(Path()..addPolygon(points, true), p);
    }

    p.color = const Color(0x33203b59);
    canvas.drawOval(const Rect.fromLTWH(7, 42, 34, 5), p);
    box(14, 35, 9, 10, 3, const Color(0xff654530));
    box(26, 35, 9, 10, 3, const Color(0xff654530));
    box(7, 22, 13, 17, 5, const Color(0xff99552b));
    box(8, 23, 10, 12, 4, const Color(0xffe0a449));
    box(15, 23, 21, 16, 6, const Color(0xff167e85));
    box(18, 24, 4, 13, 2, const Color(0xffffcb75));
    box(32, 25, 6, 11, 3, const Color(0xff1b9398));
    circle(35, 35, 3, const Color(0xffffc797));
    shape([
      const Offset(17, 23),
      const Offset(35, 23),
      const Offset(29, 29),
      const Offset(16, 27),
      const Offset(7, 31),
      const Offset(10, 25)
    ], const Color(0xfff27645));
    circle(25, 16, 12, const Color(0xff633b2b));
    circle(25, 17, 10, const Color(0xffffc995));
    circle(15, 18, 2.5, const Color(0xffffc995));
    shape([
      const Offset(15, 13),
      const Offset(22, 9),
      const Offset(34, 12),
      const Offset(31, 15),
      const Offset(25, 12),
      const Offset(18, 16)
    ], const Color(0xff71442d));
    circle(22, 18, 1.45, const Color(0xff26384b));
    circle(29, 18, 1.45, const Color(0xff26384b));
    circle(21.6, 17.5, .45, Colors.white);
    circle(28.6, 17.5, .45, Colors.white);
    p
      ..color = const Color(0xffa05237)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    if (thinking) {
      canvas.drawLine(const Offset(20, 15), const Offset(24, 14), p);
      canvas.drawLine(const Offset(27, 14), const Offset(31, 15), p);
      canvas.drawLine(const Offset(24, 22), const Offset(28, 21), p);
    } else {
      canvas.drawArc(const Rect.fromLTWH(23, 20, 5, 3), .15, 2.7, false, p);
    }
    p.style = PaintingStyle.fill;
    box(11, 8, 28, 5, 2.5, const Color(0xffa76624));
    box(15, 3, 20, 9, 5, const Color(0xfff5b84e));
    box(16, 8, 18, 3, 1.5, const Color(0xffb86a2b));
    circle(31, 7, 3, const Color(0xfff9e2a3));
    circle(31, 7, 1.7, const Color(0xff5baeb0));
    if (thinking) {
      circle(30, 25, 3.1, const Color(0xffffc995));
      circle(28, 23.5, 1.5, const Color(0xffffc995));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ExplorerPainter oldDelegate) =>
      thinking != oldDelegate.thinking;
}

class MazeAdventureBanner extends StatelessWidget {
  final int opened, total;
  const MazeAdventureBanner(
      {super.key, required this.opened, required this.total});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xff234b7d), Color(0xff397bb0)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
                color: Color(0x26314e78), blurRadius: 12, offset: Offset(0, 5))
          ],
        ),
        child: Row(children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
                color: const Color(0xff9bd5e2),
                borderRadius: BorderRadius.circular(19)),
            child: const Center(child: ExplorerPortrait(size: 62)),
          ),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(L10n.of(context)!.mathMaze,
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.normal)),
                const SizedBox(height: 3),
                Text(L10n.of(context)!.mazeExplorer,
                    style: TextStyle(
                        color: Color(0xffffdfa0),
                        fontSize: 12,
                        fontWeight: FontWeight.normal)),
                Text(L10n.of(context)!.doorsOpenedCount('$opened', '$total'),
                    style: const TextStyle(
                        color: Color(0xffd9f5fa),
                        fontWeight: FontWeight.normal,
                        fontSize: 13)),
                const SizedBox(height: 7),
                ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: total == 0 ? 0 : opened / total,
                      minHeight: 5,
                      backgroundColor: const Color(0xff527fac),
                      color: const Color(0xffffcf65),
                    )),
              ])),
        ]),
      );
}

class AnimatedMazeBoard extends StatefulWidget {
  final MathMaze maze;
  final ArcadePoint player;
  final Set<ArcadePoint> opened;
  final ValueChanged<ArcadeDirection> onSwipe;
  const AnimatedMazeBoard(
      {super.key,
      required this.maze,
      required this.player,
      required this.opened,
      required this.onSwipe});
  @override
  State<AnimatedMazeBoard> createState() => _AnimatedMazeBoardState();
}

class _AnimatedMazeBoardState extends State<AnimatedMazeBoard>
    with TickerProviderStateMixin {
  late final AnimationController door = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 520), value: 1);
  late Set<ArcadePoint> previousOpened;
  ArcadePoint? animatingDoor;
  late final AnimationController pulse = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1800));
  bool reducedMotion = false;
  @override
  void initState() {
    super.initState();
    previousOpened = Set.of(widget.opened);
  }

  @override
  void didUpdateWidget(covariant AnimatedMazeBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final added = widget.opened.difference(previousOpened);
    previousOpened = Set.of(widget.opened);
    if (added.isNotEmpty) {
      animatingDoor = added.first;
      if (reducedMotion) {
        door.value = 1;
      } else {
        door.forward(from: 0);
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    reducedMotion = MediaQuery.disableAnimationsOf(context);
    if (reducedMotion) {
      pulse.stop();
    } else if (!pulse.isAnimating) {
      pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    pulse.dispose();
    door.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 390),
          child: Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [Color(0xffa9c9e3), Color(0xff648bb1)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(25),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x33456a91),
                    blurRadius: 16,
                    offset: Offset(0, 6))
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(17),
              child: Semantics(
                label: L10n.of(context)!.mazeBoard,
                child: GestureDetector(
                  onHorizontalDragEnd: (d) {
                    final v = d.primaryVelocity ?? 0;
                    if (v.abs() >= 30)
                      widget.onSwipe(
                          v > 0 ? ArcadeDirection.right : ArcadeDirection.left);
                  },
                  onVerticalDragEnd: (d) {
                    final v = d.primaryVelocity ?? 0;
                    if (v.abs() >= 30)
                      widget.onSwipe(
                          v > 0 ? ArcadeDirection.down : ArcadeDirection.up);
                  },
                  child: AspectRatio(
                    aspectRatio: MathMaze.width / 11,
                    child: LayoutBuilder(builder: (context, constraints) {
                      final unit = constraints.maxWidth / MathMaze.width;
                      final camera = (widget.player.$2 - 5)
                          .clamp(0, widget.maze.height - 11)
                          .toDouble();
                      final target = Offset(widget.player.$1.toDouble(),
                          widget.player.$2.toDouble());
                      return TweenAnimationBuilder<double>(
                          key: ValueKey(widget.maze),
                          tween: Tween(end: camera),
                          duration: reducedMotion
                              ? Duration.zero
                              : const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          builder: (context, cameraRow, _) => AnimatedBuilder(
                                animation: Listenable.merge([pulse, door]),
                                builder: (context, _) => Stack(children: [
                                  Positioned.fill(
                                      child: CustomPaint(
                                          painter: _GardenMazePainter(
                                              widget.maze,
                                              Set.of(widget.opened),
                                              pulse.value,
                                              cameraRow,
                                              animatingDoor,
                                              Curves.easeOutCubic
                                                  .transform(door.value)))),
                                  TweenAnimationBuilder<Offset>(
                                    key: ValueKey(widget.maze),
                                    tween: Tween(begin: target, end: target),
                                    duration: reducedMotion
                                        ? Duration.zero
                                        : const Duration(milliseconds: 190),
                                    curve: Curves.easeOutCubic,
                                    builder: (context, position, _) {
                                      final bob = reducedMotion
                                          ? 0.0
                                          : math.sin(pulse.value * math.pi) *
                                              unit *
                                              .045;
                                      return Positioned(
                                        left: position.dx * unit,
                                        top: (position.dy - cameraRow) * unit -
                                            bob,
                                        width: unit,
                                        height: unit,
                                        child: const CustomPaint(
                                            painter: _ExplorerPainter()),
                                      );
                                    },
                                  ),
                                ]),
                              ));
                    }),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

class _GardenMazePainter extends CustomPainter {
  final MathMaze maze;
  final Set<ArcadePoint> opened;
  final double pulse;
  final double cameraRow;
  final ArcadePoint? animatingDoor;
  final double doorProgress;
  _GardenMazePainter(this.maze, this.opened, this.pulse, this.cameraRow,
      this.animatingDoor, this.doorProgress);
  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / MathMaze.width;
    final p = Paint()..isAntiAlias = true;
    canvas.drawColor(const Color(0xffd9eadb), BlendMode.src);
    canvas.save();
    canvas.translate(0, -cameraRow * u);
    for (int y = math.max(0, cameraRow.floor());
        y < math.min(maze.height, cameraRow.ceil() + 11);
        y++) {
      for (int x = 0; x < MathMaze.width; x++) {
        final rect = Rect.fromLTWH(x * u, y * u, u, u);
        final point = (x, y);
        if (maze.walls[y][x]) {
          p.color = const Color(0xff527b8c);
          canvas.drawRect(rect, p);
          p.color = Color.lerp(const Color(0xff729ba8), const Color(0xff91b5bc),
              ((x + y) % 3) / 4)!;
          canvas.drawRRect(
              RRect.fromRectAndRadius(
                  rect.deflate(u * .045), Radius.circular(u * .13)),
              p);
          p.color = const Color(0x779fc2c5);
          canvas.drawRRect(
              RRect.fromRectAndRadius(
                  Rect.fromLTWH(rect.left + u * .16, rect.top + u * .13,
                      u * .58, u * .07),
                  Radius.circular(u * .04)),
              p);
        } else {
          p.color = (x + y).isEven
              ? const Color(0xffe7f2df)
              : const Color(0xffdcecd7);
          canvas.drawRect(rect, p);
          p.color = const Color(0xffb9d3b7);
          canvas.drawCircle(
              rect.center + Offset(u * .29, u * .28), u * .045, p);
          if (point == maze.exit || maze.gates.contains(point)) {
            final exit = point == maze.exit;
            final isOpen = opened.contains(point);
            p.color = (exit ? const Color(0xff55bf83) : const Color(0xffffba3d))
                .withValues(alpha: .18 + .18 * pulse);
            canvas.drawCircle(rect.center, u * .47, p);
            canvas.save();
            canvas.translate(rect.left, rect.top);
            canvas.scale(u / 48, u / 48);
            if (exit) {
              p.color = const Color(0xff26784c);
              p.strokeWidth = 3;
              p.strokeCap = StrokeCap.round;
              canvas.drawLine(const Offset(15, 36), const Offset(15, 10), p);
              canvas.drawPath(
                  Path()
                    ..moveTo(17, 11)
                    ..lineTo(36, 13)
                    ..lineTo(30, 21)
                    ..lineTo(36, 28)
                    ..lineTo(17, 25)
                    ..close(),
                  p);
              canvas.drawOval(const Rect.fromLTWH(10, 34, 13, 4), p);
            } else if (isOpen) {
              final progress = point == animatingDoor ? doorProgress : 1.0;
              final edge = 33.0 - 8 * progress;
              // Keep the doorway in place after solving it. The angled
              // wooden panel leaves the passage visibly open.
              p.color = const Color(0xff8b5926);
              canvas.drawRRect(
                  RRect.fromRectAndCorners(const Rect.fromLTWH(11, 5, 26, 36),
                      topLeft: const Radius.circular(13),
                      topRight: const Radius.circular(13),
                      bottomLeft: const Radius.circular(3),
                      bottomRight: const Radius.circular(3)),
                  p);
              p.color = const Color(0xff386e61);
              canvas.drawRRect(
                  RRect.fromRectAndCorners(const Rect.fromLTWH(15, 9, 18, 29),
                      topLeft: const Radius.circular(9),
                      topRight: const Radius.circular(9),
                      bottomLeft: const Radius.circular(2),
                      bottomRight: const Radius.circular(2)),
                  p);
              p.color = const Color(0xffffcf69);
              canvas.drawPath(
                  Path()
                    ..moveTo(15, 15)
                    ..quadraticBezierTo(16, 9, 19, 9)
                    ..lineTo(edge, 9 + 6 * progress)
                    ..lineTo(edge, 38 + progress)
                    ..lineTo(15, 37)
                    ..close(),
                  p);
              p.color = const Color(0xffa66b21);
              canvas.drawCircle(Offset(edge - 3, 26), 1.7, p);
            } else {
              // An arched wooden door with a bright frame and brass handle.
              p.color = const Color(0xff8b5926);
              canvas.drawRRect(
                  RRect.fromRectAndCorners(const Rect.fromLTWH(11, 5, 26, 36),
                      topLeft: const Radius.circular(13),
                      topRight: const Radius.circular(13),
                      bottomLeft: const Radius.circular(3),
                      bottomRight: const Radius.circular(3)),
                  p);
              p.color = const Color(0xffffcf69);
              canvas.drawRRect(
                  RRect.fromRectAndCorners(const Rect.fromLTWH(14, 8, 20, 30),
                      topLeft: const Radius.circular(10),
                      topRight: const Radius.circular(10),
                      bottomLeft: const Radius.circular(2),
                      bottomRight: const Radius.circular(2)),
                  p);
              p.color = const Color(0xffc78735);
              p.strokeWidth = 1.3;
              canvas.drawLine(const Offset(21, 14), const Offset(21, 36), p);
              canvas.drawLine(const Offset(27, 14), const Offset(27, 36), p);
              p.color = const Color(0xff80531c);
              canvas.drawCircle(const Offset(29.5, 25), 2.2, p);
            }
            canvas.restore();
          }
        }
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GardenMazePainter oldDelegate) =>
      maze != oldDelegate.maze ||
      cameraRow != oldDelegate.cameraRow ||
      animatingDoor != oldDelegate.animatingDoor ||
      doorProgress != oldDelegate.doorProgress ||
      opened.length != oldDelegate.opened.length ||
      pulse != oldDelegate.pulse;
}

class MazeLegend extends StatelessWidget {
  const MazeLegend({super.key});
  @override
  Widget build(BuildContext context) => Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 6,
        children: [
          for (final (icon, label, color) in [
            (
              Icons.person_rounded,
              L10n.of(context)!.explorer,
              const Color(0xff287c91)
            ),
            (
              Icons.meeting_room_rounded,
              L10n.of(context)!.mathDoor,
              const Color(0xffa66b21)
            ),
            (
              Icons.flag_rounded,
              L10n.of(context)!.mazeExit,
              const Color(0xff25895a)
            ),
          ])
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(icon, size: 15, color: color),
                const SizedBox(width: 4),
                Text(label,
                    style: TextStyle(
                        color: color,
                        fontSize: 12,
                        fontWeight: FontWeight.normal)),
              ]),
            ),
        ],
      );
}

class MazeDirectionControls extends StatelessWidget {
  final ValueChanged<ArcadeDirection> onDirection;
  const MazeDirectionControls({super.key, required this.onDirection});
  @override
  Widget build(BuildContext context) => Wrap(
        alignment: WrapAlignment.center,
        spacing: 10,
        runSpacing: 8,
        children: [
          for (final (direction, icon, label) in [
            (
              ArcadeDirection.left,
              Icons.arrow_back_rounded,
              L10n.of(context)!.directionLeft
            ),
            (
              ArcadeDirection.up,
              Icons.arrow_upward_rounded,
              L10n.of(context)!.directionUp
            ),
            (
              ArcadeDirection.down,
              Icons.arrow_downward_rounded,
              L10n.of(context)!.directionDown
            ),
            (
              ArcadeDirection.right,
              Icons.arrow_forward_rounded,
              L10n.of(context)!.directionRight
            ),
          ])
            IconButton.filledTonal(
              tooltip: label,
              style: IconButton.styleFrom(
                minimumSize: const Size(48, 48),
                backgroundColor: const Color(0xffd6e8f5),
                foregroundColor: const Color(0xff28577f),
              ),
              onPressed: () => onDirection(direction),
              icon: Icon(icon),
            ),
        ],
      );
}
