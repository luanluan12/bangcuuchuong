import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/models.dart';

sealed class PracticeEvent {}

class StartPractice extends PracticeEvent {
  final Operation operation;
  final int limit;
  final int? table;
  final bool daily;
  final bool assessment;
  StartPractice(this.operation, this.limit,
      {this.table, this.daily = false, this.assessment = false});
}

class SubmitAnswer extends PracticeEvent {
  final int answer;
  SubmitAnswer(this.answer);
}

class ExitPractice extends PracticeEvent {}

class PracticeState {
  final List<Problem> problems;
  final int index, correct;
  final bool? lastCorrect;
  final bool finished;
  final bool daily;
  final int? table;
  final Operation? operation;
  final String? warning;
  final DateTime? started;
  const PracticeState({
    this.problems = const [],
    this.index = 0,
    this.correct = 0,
    this.lastCorrect,
    this.finished = false,
    this.warning,
    this.started,
    this.daily = false,
    this.table,
    this.operation,
  });
  Problem? get current => index < problems.length ? problems[index] : null;
}

class PracticeBloc extends Bloc<PracticeEvent, PracticeState> {
  final ProblemGenerator generator;
  final ProgressRepository repository;
  bool _saving = false;
  PracticeBloc(this.generator, this.repository) : super(const PracticeState()) {
    on<StartPractice>((event, emit) {
      final now = DateTime.now();
      final dailyRandom = Random(now.year * 10000 + now.month * 100 + now.day);
      final dailyGenerator = ProblemGenerator(dailyRandom);
      final generated = List.generate(10, (_) {
        if (event.daily) {
          final op =
              Operation.values[dailyRandom.nextInt(Operation.values.length)];
          return dailyGenerator.generate(op, 12);
        }
        if (event.table != null) {
          final n = generator.random.nextInt(10) + 1;
          final t = event.table!;
          return switch (event.operation) {
            Operation.multiply => Problem(t, n, t * n, event.operation),
            Operation.add => Problem(t, n, t + n, event.operation),
            Operation.subtract => Problem(t + n, t, n, event.operation),
            Operation.divide => Problem(t * n, t, n, event.operation),
          };
        }
        return generator.generate(event.operation, event.limit);
      });
      final problems = [
        for (int i = 0; i < generated.length; i++)
          if (event.assessment &&
              !event.daily &&
              event.operation == Operation.multiply)
            generated[i].withMissing(switch (i % 5) {
              1 => MissingPart.leftFactor,
              2 => MissingPart.rightFactor,
              3 => MissingPart.divisor,
              _ => MissingPart.answer,
            })
          else
            generated[i],
      ];
      emit(
        PracticeState(
          problems: problems,
          started: DateTime.now(),
          daily: event.daily,
          table: event.table,
          operation: event.operation,
        ),
      );
    });
    on<SubmitAnswer>((event, emit) async {
      final s = state;
      if (s.current == null || s.finished || _saving) return;
      final right = event.answer == s.current!.response;
      final next = s.index + 1;
      final score = s.correct + (right ? 1 : 0);
      final done = next == s.problems.length;
      String? warning;
      if (done) {
        _saving = true;
        try {
          await repository.save(
            SessionResult(
              score,
              next,
              DateTime.now().difference(s.started!).inSeconds,
              DateTime.now(),
              daily: s.daily,
              table: s.table,
              operation: s.operation?.name,
            ),
          );
        } catch (_) {
          warning = 'history_save_failed';
        } finally {
          _saving = false;
        }
        if (!identical(state, s)) return;
      }
      emit(
        PracticeState(
          problems: s.problems,
          index: next,
          correct: score,
          lastCorrect: right,
          finished: done,
          started: s.started,
          warning: warning,
          daily: s.daily,
          table: s.table,
          operation: s.operation,
        ),
      );
    });
    on<ExitPractice>((event, emit) => emit(const PracticeState()));
  }
}
