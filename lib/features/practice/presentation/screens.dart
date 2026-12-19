import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/models.dart';
import 'practice_bloc.dart';
import 'number_drawing_pad.dart';
import '../../../core/widgets/game_motion.dart';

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
        appBar: AppBar(
          leading: const BounceBackButton(),
          title: Text('Phép tính ${operation.label.toLowerCase()} $number'),
        ),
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
                      fontWeight: FontWeight.bold,
                      color: const Color(0xff19213f),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: onPractice,
              child: const Text('Luyện bảng này'),
            ),
          ],
        ),
      );
}

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key});
  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  bool drawing = false, submitting = false;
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
    final answers = <int>{problem.answer};
    for (int delta = 1; answers.length < 4; delta++) {
      if (problem.answer - delta >= 0) answers.add(problem.answer - delta);
      if (answers.length < 4) answers.add(problem.answer + delta);
    }
    return answers.toList()
      ..shuffle(Random(index * 997 + problem.left * 31 + problem.right));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            leading: const BounceBackButton(), title: const Text('Luyện tập')),
        body: BlocConsumer<PracticeBloc, PracticeState>(
          listener: (context, state) {
            submitting = false;
            if (state.lastCorrect != null && !state.finished) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    duration: const Duration(milliseconds: 700),
                    content: Text(
                      state.lastCorrect!
                          ? 'Chính xác!'
                          : 'Chưa đúng, tiếp tục nhé!',
                    ),
                  ),
                );
            }
          },
          builder: (context, state) {
            if (state.finished)
              return Stack(children: [
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.emoji_events_rounded,
                          size: 76,
                          color: Colors.amber,
                        ),
                        const Text(
                          'Hoàn thành!',
                          style: TextStyle(
                              fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${state.correct}/${state.problems.length} câu đúng',
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (state.warning != null) Text(state.warning!),
                        const SizedBox(height: 20),
                        FilledButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Về trang chủ'),
                        ),
                      ],
                    ),
                  ),
                ),
                const CompletionCelebration(active: true)
              ]);
            final problem = state.current;
            if (problem == null)
              return const Center(child: CircularProgressIndicator());
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Câu ${state.index + 1} / ${state.problems.length}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      LinearProgressIndicator(
                        value: state.index / state.problems.length,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      if (state.started != null)
                        _ElapsedTime(started: state.started!),
                      const SizedBox(height: 28),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 42,
                            horizontal: 12,
                          ),
                          child: Text(
                            '${problem.text} = ?',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              color: Color(0xff19213f),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment(
                              value: false,
                              icon: Icon(Icons.grid_view_rounded),
                              label: Text('Trắc nghiệm')),
                          ButtonSegment(
                              value: true,
                              icon: Icon(Icons.draw_rounded),
                              label: Text('Vẽ')),
                        ],
                        selected: {drawing},
                        onSelectionChanged: (selection) =>
                            setState(() => drawing = selection.first),
                      ),
                      const SizedBox(height: 16),
                      if (drawing)
                        NumberDrawingPad(
                            key: ValueKey(state.index),
                            expectedAnswer: problem.answer,
                            onAnswer: submit)
                      else
                        Wrap(spacing: 10, runSpacing: 10, children: [
                          for (final answer in choices(problem, state.index))
                            SizedBox(
                                width: (MediaQuery.sizeOf(context)
                                            .width
                                            .clamp(240.0, 508.0) -
                                        58) /
                                    2,
                                child: FilledButton.tonal(
                                  onPressed: () => submit(answer),
                                  style: FilledButton.styleFrom(
                                      minimumSize: const Size(0, 54)),
                                  child: Text('$answer',
                                      style: const TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.w900)),
                                )),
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
        'Thời gian $minutes:$remainder',
        style: const TextStyle(color: Colors.black54),
      ),
    );
  }
}
