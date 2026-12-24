import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_sprint/features/practice/domain/models.dart';
import 'package:math_sprint/features/practice/presentation/practice_bloc.dart';
import 'package:math_sprint/features/practice/presentation/screens.dart';

class _Repository implements ProgressRepository {
  @override
  Future<List<SessionResult>> load() async => [];
  @override
  Future<void> save(SessionResult result) async {}
}

void main() {
  testWidgets('completed practice renders and celebration ends',
      (tester) async {
    final bloc = PracticeBloc(ProblemGenerator(), _Repository());
    await tester.pumpWidget(MaterialApp(
      home: BlocProvider.value(value: bloc, child: const PracticeScreen()),
    ));
    bloc.add(StartPractice(Operation.multiply, 10));
    await tester.pump();
    for (int i = 0; i < 10; i++) {
      bloc.add(SubmitAnswer(bloc.state.current!.response));
      await tester.pump();
    }
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Hoàn thành!'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
    expect(find.text('Về trang chủ'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    bloc.close();
  });
}
