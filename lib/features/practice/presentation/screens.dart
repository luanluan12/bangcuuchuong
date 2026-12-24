import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import '../../../l10n/generated/app_localizations.dart';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/models.dart';
import 'practice_bloc.dart';
import 'number_drawing_pad.dart';
import '../../../core/widgets/game_motion.dart';
import '../../../core/widgets/common_app_bar.dart';
import '../../../core/widgets/practice_result_card.dart';

class TableScreen extends StatelessWidget {
  final int number;
  final Operation operation;
  final Future<void> Function() onPractice;
  const TableScreen({
    super.key,
    required this.number,
    required this.onPractice,
    this.operation = Operation.multiply,
  });
  String equation(int i) => switch (operation) {
        Operation.multiply => '$number × $i = ${number * i}',
        Operation.add => '$number + $i = ${number + i}',
        Operation.subtract => '${number + i} − $number = $i',
        Operation.divide => '${number * i} ÷ $number = $i',
      };
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: const CommonAppBar(),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            for (int i = 1; i <= 10; i++)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    equation(i),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.normal,
                      color: const Color(0xff19213f),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: onPractice,
              child: Text(L10n.of(context)!.continueLearning),
            ),
          ],
        ),
      );
}

class PracticeScreen extends StatefulWidget {
  final DigitPredictor? digitPredictor;
  final bool assessment;
  const PracticeScreen(
      {super.key, this.digitPredictor, this.assessment = false});
  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  bool drawing = false, submitting = false;
  DrawingBrush brush = DrawingBrush.rainbow;
  int? chosen;
  bool? choiceCorrect;
  Timer? feedbackTimer;

  void choose(int answer, Problem problem) {
    if (chosen != null || submitting) return;
    final correct = answer == problem.response;
    setState(() {
      chosen = answer;
      choiceCorrect = correct;
    });
    feedbackTimer = Timer(const Duration(milliseconds: 850), () {
      if (!mounted) return;
      submit(answer);
      setState(() {
        chosen = null;
        choiceCorrect = null;
      });
    });
  }

  @override
  void dispose() {
    feedbackTimer?.cancel();
    super.dispose();
  }

  void submit(int answer) {
    if (submitting) return;
    submitting = true;
    SharedPreferences.getInstance().then((prefs) {
      if (prefs.getBool('sound') ?? true)
        SystemSound.play(SystemSoundType.click);
    });
    context.read<PracticeBloc>().add(SubmitAnswer(answer));
  }

  List<int> choices(Problem problem, int index) {
    final answers = <int>{problem.response};
    for (int delta = 1; answers.length < 4; delta++) {
      if (problem.response - delta >= 0) answers.add(problem.response - delta);
      if (answers.length < 4) answers.add(problem.response + delta);
    }
    return answers.toList()
      ..shuffle(Random(index * 997 + problem.left * 31 + problem.right));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: const CommonAppBar(),
        body: BlocConsumer<PracticeBloc, PracticeState>(
          listener: (context, state) {
            submitting = false;
          },
          builder: (context, state) {
            if (state.finished) {
              return PracticeResultCard(
                correct: state.correct,
                total: state.problems.length,
                seconds: state.started == null
                    ? 0
                    : DateTime.now().difference(state.started!).inSeconds,
                warning: state.warning,
                onHome: () => Navigator.of(context).pop(),
              );
            }
            final problem = state.current;
            if (problem == null)
              return const Center(child: CircularProgressIndicator());
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(children: [
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: const Color(0xffdff2ed),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: const Icon(Icons.edit_note_rounded,
                              color: Color(0xff087e94)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                            child: Text(
                          L10n.of(context)!.questionProgress(
                              '${state.index + 1}', '${state.problems.length}'),
                          style: const TextStyle(
                              fontSize: 18, color: Color(0xff193442)),
                        )),
                      ]),
                      const SizedBox(height: 10),
                      LinearProgressIndicator(
                        value: state.index / state.problems.length,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      if (state.started != null)
                        _ElapsedTime(started: state.started!),
                      const SizedBox(height: 28),
                      Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                              colors: [Colors.white, Color(0xffffedcf)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight),
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(color: const Color(0xffeadbc0)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 42,
                            horizontal: 12,
                          ),
                          child: Text(
                            problem.question,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.normal,
                              color: Color(0xff19213f),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      SegmentedButton<bool>(
                        segments: [
                          ButtonSegment(
                              value: false,
                              icon: Icon(Icons.grid_view_rounded),
                              label: Text(L10n.of(context)!.quizMode)),
                          ButtonSegment(
                              value: true,
                              icon: Icon(Icons.draw_rounded),
                              label: Text(L10n.of(context)!.drawMode)),
                        ],
                        selected: {drawing},
                        onSelectionChanged: (selection) =>
                            setState(() => drawing = selection.first),
                      ),
                      const SizedBox(height: 16),
                      if (drawing)
                        NumberDrawingPad(
                            key: ValueKey(state.index),
                            predict: widget.digitPredictor,
                            brush: brush,
                            onBrushChanged: (value) =>
                                setState(() => brush = value),
                            expectedAnswer: problem.response,
                            onAnswer: submit)
                      else
                        Stack(children: [
                          Wrap(spacing: 10, runSpacing: 10, children: [
                            for (final answer in choices(problem, state.index))
                              SizedBox(
                                  width: (MediaQuery.sizeOf(context)
                                              .width
                                              .clamp(240.0, 508.0) -
                                          58) /
                                      2,
                                  child: _AnswerChoice(
                                    key: ValueKey(
                                        '${state.index}-$answer-${chosen == answer}'),
                                    answer: answer,
                                    selected: chosen == answer,
                                    correct: choiceCorrect == true,
                                    onTap: () => choose(answer, problem),
                                  )),
                          ]),
                          CompletionCelebration(active: choiceCorrect == true),
                        ]),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
}

class _AnswerChoice extends StatelessWidget {
  final int answer;
  final bool selected, correct;
  final VoidCallback onTap;
  const _AnswerChoice(
      {super.key,
      required this.answer,
      required this.selected,
      required this.correct,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? (correct ? const Color(0xff15966e) : const Color(0xffdb4355))
        : Colors.white;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: selected ? 1 : 0),
      duration: const Duration(milliseconds: 520),
      builder: (context, t, child) {
        final shake =
            selected && !correct ? sin(t * pi * 8) * (1 - t) * 8 : 0.0;
        final scale = selected && correct ? 1 + sin(t * pi) * .06 : 1.0;
        return Transform.translate(
            offset: Offset(shake, 0),
            child: Transform.scale(scale: scale, child: child));
      },
      child: Material(
        color: color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(19),
          side: BorderSide(color: selected ? color : const Color(0xffcfe3df)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(19),
          onTap: onTap,
          child: SizedBox(
              height: 54,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (selected) ...[
                    Icon(
                        correct
                            ? Icons.check_circle_rounded
                            : Icons.cancel_rounded,
                        color: Colors.white,
                        size: 22),
                    const SizedBox(width: 6),
                  ],
                  Text('$answer',
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.normal,
                          color: selected
                              ? Colors.white
                              : const Color(0xff214553))),
                ],
              )),
        ),
      ),
    );
  }
}

class _ElapsedTime extends StatefulWidget {
  final DateTime started;
  const _ElapsedTime({required this.started});
  @override
  State<_ElapsedTime> createState() => _ElapsedTimeState();
}

class _ElapsedTimeState extends State<_ElapsedTime> {
  late final Timer timer;
  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final seconds = DateTime.now().difference(widget.started).inSeconds;
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final remainder = (seconds % 60).toString().padLeft(2, '0');
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        L10n.of(context)!.elapsedTime('$minutes:$remainder'),
        style: const TextStyle(color: Colors.black54),
      ),
    );
  }
}
