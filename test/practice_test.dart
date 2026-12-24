import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:math_sprint/features/practice/domain/models.dart';
import 'package:math_sprint/features/practice/presentation/practice_bloc.dart';

class MemoryRepository implements ProgressRepository {
  final results = <SessionResult>[];
  @override
  Future<List<SessionResult>> load() async => results;
  @override
  Future<void> save(SessionResult result) async => results.add(result);
}

void main() {
  test('generates valid arithmetic problems', () {
    final generator = ProblemGenerator(Random(42));
    for (final op in Operation.values) {
      for (var i = 0; i < 100; i++) {
        final p = generator.generate(op, 30);
        final expected = switch (op) {
          Operation.add => p.left + p.right,
          Operation.subtract => p.left - p.right,
          Operation.multiply => p.left * p.right,
          Operation.divide => p.left ~/ p.right,
        };
        expect(p.answer, expected);
        expect(p.answer, greaterThanOrEqualTo(0));
        if (op == Operation.divide) expect(p.left % p.right, 0);
      }
    }
  });

  test('completes and saves a table session', () async {
    final repository = MemoryRepository();
    final bloc = PracticeBloc(ProblemGenerator(Random(1)), repository);
    bloc.add(StartPractice(Operation.multiply, 10, table: 7));
    await bloc.stream.firstWhere((s) => s.current != null);
    expect(bloc.state.problems.every((p) => p.missing == MissingPart.answer),
        isTrue);
    for (var i = 0; i < 10; i++) {
      final answer = bloc.state.current!.response;
      final next = bloc.stream.firstWhere((s) => s.index == i + 1);
      bloc.add(SubmitAnswer(answer));
      await next;
    }
    expect(bloc.state.finished, isTrue);
    expect(bloc.state.correct, 10);
    expect(repository.results.single.correct, 10);
    await bloc.close();
  });

  test('multiplication assessment includes missing factors and divisors',
      () async {
    final bloc = PracticeBloc(ProblemGenerator(Random(1)), MemoryRepository());
    bloc.add(StartPractice(Operation.multiply, 10, table: 7, assessment: true));
    await bloc.stream.firstWhere((s) => s.current != null);
    expect(bloc.state.problems.map((p) => p.missing).toSet(),
        containsAll(MissingPart.values));
    expect(bloc.state.problems[1].question, contains('□'));
    expect(bloc.state.problems[3].question, contains('÷ □'));
    await bloc.close();
  });
}
