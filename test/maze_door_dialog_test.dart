import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_sprint/features/practice/domain/arcade_games.dart';
import 'package:math_sprint/features/practice/presentation/maze_door_dialog.dart';

void main() {
  testWidgets('door accepts a correct answer after a wrong attempt', (tester) async {
    bool? result;
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Builder(
      builder: (context) => TextButton(
        onPressed: () async {
          result = await showMazeDoorDialog(context,
            question: const ArcadeQuestion(2, 2), choices: [2, 4, 1]);
        },
        child: const Text('Open'),
      ),
    ))));
    await tester.tap(find.text('Open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Cánh cửa bí mật'), findsOneWidget);
    await tester.tap(find.text('2'));
    await tester.pump();
    expect(find.text('Chưa đúng, thử lại nhé!'), findsOneWidget);
    await tester.tap(find.text('4'));
    await tester.pump();
    expect(find.text('Mở cửa thành công!'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump(const Duration(milliseconds: 350));
    expect(result, isTrue);
  });
}
