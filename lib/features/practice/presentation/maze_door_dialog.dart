import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../../l10n/generated/app_localizations.dart';

import '../domain/arcade_games.dart';
import 'maze_art.dart';

Future<bool> showMazeDoorDialog(BuildContext context,
    {required ArcadeQuestion question, required List<int> choices}) async {
  return await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _MazeDoorDialog(question: question, choices: choices),
      ) ??
      false;
}

class _MazeDoorDialog extends StatefulWidget {
  final ArcadeQuestion question;
  final List<int> choices;
  const _MazeDoorDialog({required this.question, required this.choices});

  @override
  State<_MazeDoorDialog> createState() => _MazeDoorDialogState();
}

class _MazeDoorDialogState extends State<_MazeDoorDialog>
    with TickerProviderStateMixin {
  late final AnimationController idle = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1500));
  late final AnimationController effect = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 850));
  int? selected;
  bool solved = false;
  bool reducedMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    reducedMotion = MediaQuery.disableAnimationsOf(context);
    if (reducedMotion) {
      idle.stop();
    } else if (!idle.isAnimating) {
      idle.repeat(reverse: true);
    }
  }

  Future<void> choose(int value) async {
    if (solved) return;
    final correct = value == widget.question.answer;
    setState(() {
      selected = value;
      solved = correct;
    });
    effect.duration = Duration(milliseconds: correct ? 850 : 360);
    if (reducedMotion) {
      if (correct) Navigator.of(context).pop(true);
      return;
    }
    await effect.forward(from: 0);
    if (mounted && correct) Navigator.of(context).pop(true);
  }

  @override
  void dispose() {
    idle.dispose();
    effect.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: !solved,
        child: Dialog(
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
          backgroundColor: const Color(0xfff7fbff),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(28)),
                  child: SizedBox(
                    height: 152,
                    width: double.infinity,
                    child: AnimatedBuilder(
                      animation: Listenable.merge([idle, effect]),
                      builder: (context, _) => Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned.fill(
                              child: DecoratedBox(
                                  decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: solved
                                  ? const [Color(0xff147f69), Color(0xff48b988)]
                                  : const [
                                      Color(0xff244a80),
                                      Color(0xff488cba)
                                    ],
                            ),
                          ))),
                          Positioned(
                              right: 18,
                              top: 12,
                              child: IconButton(
                                tooltip: L10n.of(context)!.close,
                                onPressed: solved
                                    ? null
                                    : () => Navigator.of(context).pop(false),
                                icon: const Icon(Icons.close_rounded,
                                    color: Colors.white),
                              )),
                          Transform.translate(
                            offset:
                                Offset(0, reducedMotion ? 0 : -4 * idle.value),
                            child:
                                ExplorerPortrait(size: 110, thinking: !solved),
                          ),
                          Positioned(
                              left: 30,
                              top: 28,
                              child: Text(
                                  solved
                                      ? '★'
                                      : selected != null
                                          ? '!'
                                          : '?',
                                  style: const TextStyle(
                                      color: Color(0xffffd271),
                                      fontSize: 30,
                                      fontWeight: FontWeight.normal))),
                          if (solved)
                            Positioned.fill(
                                child: IgnorePointer(
                                    child: CustomPaint(
                              painter: _Sparkles(effect.value),
                            ))),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(
                        solved
                            ? L10n.of(context)!.doorOpenedSuccessfully
                            : L10n.of(context)!.secretDoor,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.normal,
                            color: Color(0xff244768))),
                    const SizedBox(height: 5),
                    Text(
                        solved
                            ? L10n.of(context)!.miloFoundTheWay
                            : L10n.of(context)!.miloThinkingDoor,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Color(0xff526c80))),
                    const SizedBox(height: 15),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          vertical: 14, horizontal: 8),
                      decoration: BoxDecoration(
                          color: const Color(0xffe5eff8),
                          borderRadius: BorderRadius.circular(16)),
                      child: Text(widget.question.text,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.normal,
                              color: Color(0xff183955))),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          for (final value in widget.choices)
                            AnimatedBuilder(
                              animation: effect,
                              builder: (context, child) => Transform.translate(
                                offset: Offset(
                                    !solved &&
                                            selected == value &&
                                            !reducedMotion
                                        ? 6 *
                                            math.sin(
                                                effect.value * math.pi * 5) *
                                            (1 - effect.value)
                                        : 0,
                                    0),
                                child: child,
                              ),
                              child: FilledButton(
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size(66, 48),
                                  backgroundColor: selected == value
                                      ? solved
                                          ? const Color(0xff218365)
                                          : const Color(0xffbd4545)
                                      : const Color(0xffd4e7f5),
                                  foregroundColor: selected == value
                                      ? Colors.white
                                      : const Color(0xff244768),
                                ),
                                onPressed: solved ? null : () => choose(value),
                                child: Text('$value',
                                    style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.normal)),
                              ),
                            ),
                        ]),
                    if (selected != null && !solved) ...[
                      const SizedBox(height: 10),
                      Text(L10n.of(context)!.wrongTryAgain,
                          style: TextStyle(
                              color: Color(0xffac3535),
                              fontWeight: FontWeight.normal)),
                    ],
                  ]),
                ),
              ]),
            ),
          ),
        ),
      );
}

class _Sparkles extends CustomPainter {
  final double progress;
  _Sparkles(this.progress);
  @override
  void paint(Canvas canvas, Size size) {
    const colors = [Color(0xffffd36b), Color(0xffa5f2dd), Colors.white];
    final p = Paint()..isAntiAlias = true;
    for (var i = 0; i < 18; i++) {
      final angle = i * math.pi * 2 / 18;
      final distance = progress * size.width * .43;
      final center = Offset(size.width / 2 + math.cos(angle) * distance,
          size.height / 2 + math.sin(angle) * distance * .6);
      p.color = colors[i % colors.length].withValues(alpha: 1 - progress);
      canvas.drawCircle(center, 4 * (1 - progress) + 1, p);
    }
  }

  @override
  bool shouldRepaint(covariant _Sparkles oldDelegate) =>
      progress != oldDelegate.progress;
}
