import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_sprint/core/widgets/game_result_dialog.dart';

void main() {
  for (final won in [true, false]) {
    testWidgets('result dialog returns replay for won=$won', (tester) async {
      GameResultAction? result;
      await tester.pumpWidget(MaterialApp(
        home: Builder(
            builder: (context) => Scaffold(
                  body: TextButton(
                    onPressed: () async {
                      result = await showGameResultDialog(context, won: won);
                    },
                    child: const Text('Open'),
                  ),
                )),
      ));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text(won ? 'Bạn đã thắng!' : 'Chưa thắng lần này'),
          findsOneWidget);
      await tester.tap(find.text('Chơi lại'));
      await tester.pumpAndSettle();
      expect(result, GameResultAction.replay);
    });
  }
}
