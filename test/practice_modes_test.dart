import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:math_sprint/features/practice/domain/models.dart';
import 'package:math_sprint/features/practice/presentation/practice_bloc.dart';
import 'package:math_sprint/features/practice/presentation/screens.dart';
import 'package:math_sprint/features/practice/presentation/answer_field.dart';

class _MemoryRepository implements ProgressRepository {
  @override
  Future<List<SessionResult>> load() async => [];
  @override
  Future<void> save(SessionResult result) async {}
}

void main() {
  testWidgets('wrong multiple choice shows red feedback before advancing',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final bloc = PracticeBloc(ProblemGenerator(Random(2)), _MemoryRepository());
    addTearDown(bloc.close);
    bloc.add(StartPractice(Operation.multiply, 10));
    await tester.pumpWidget(BlocProvider.value(
      value: bloc,
      child: const MaterialApp(home: PracticeScreen()),
    ));
    await tester.pumpAndSettle();
    final wrong = bloc.state.current!.response + 1;
    await tester.tap(find.text('$wrong').last);
    await tester.pump();
    expect(find.byIcon(Icons.cancel_rounded), findsOneWidget);
    expect(bloc.state.index, 0);
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump();
    expect(bloc.state.index, 1);
  });

  testWidgets('practice offers four choices and an inline drawing mode',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final bloc = PracticeBloc(ProblemGenerator(Random(2)), _MemoryRepository());
    addTearDown(bloc.close);
    bloc.add(StartPractice(Operation.multiply, 10));
    await tester.pumpWidget(BlocProvider.value(
        value: bloc,
        child: MaterialApp(
            home: PracticeScreen(
          digitPredictor: (strokes) async =>
              bloc.state.current!.response.toString(),
        ))));
    await tester.pumpAndSettle();
    expect(find.text('${bloc.state.current!.response}'), findsOneWidget);
    final answer = bloc.state.current!.response;
    await tester.tap(find.text('$answer').last);
    await tester.pump();
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    await tester.pumpAndSettle();
    expect(bloc.state.index, 1);
    await tester.tap(find.text('Vẽ'));
    await tester.pumpAndSettle();
    expect(find.text('Trả lời'), findsNothing);
    final pad = find.byWidgetPredicate((w) =>
        w is CustomPaint &&
        w.painter.runtimeType.toString() == '_RainbowPainter');
    await tester.ensureVisible(pad);
    final rect = tester.getRect(pad);
    final digits = bloc.state.current!.response.toString().split('');
    for (int d = 0; d < digits.length; d++) {
      for (final line in DigitRecognizer.templates[digits[d]]!) {
        final point = (List<double> p) => Offset(
            rect.left + 25 + d * 55 + p[0] * 36, rect.top + 35 + p[1] * 100);
        final stroke = await tester.startGesture(point(line.first));
        for (final p in line.skip(1)) {
          await stroke.moveTo(point(p));
          await tester.pump();
        }
        await stroke.up();
      }
    }
    await tester.pump(const Duration(milliseconds: 1050));
    expect(find.text('Chính xác! Câu tiếp theo…'), findsOneWidget);
    expect(bloc.state.index, 1);
    await tester.pump(const Duration(milliseconds: 850));
    await tester.pump();
    expect(bloc.state.index, 2);
  });
}
