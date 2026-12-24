import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_sprint/features/practice/presentation/bingo_game.dart';

void main() {
  test('cards contain the same unique answers and valid calls', () {
    final match = BingoMatch(random: Random(5));
    expect(match.boards[0].toSet(), match.boards[1].toSet());
    expect(match.boards[0].toSet().length, 25);
    do {
      final (a, b) = match.factors;
      expect(a * b, match.answer);
    } while (match.advance());
  });

  test('only correct cells mark and a full line wins', () {
    final match = BingoMatch(random: Random(2));
    expect(match.mark(0, (match.boards[0].indexOf(match.answer) + 1) % 25),
        isFalse);
    do {
      final cell = match.boards[0].indexOf(match.answer);
      if (cell < 5) expect(match.mark(0, cell), isTrue);
      if (match.winner != null) break;
    } while (match.advance());
    expect(match.winner, 0);
  });

  testWidgets('selecting local play displays two cards and a turn',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: BingoScreen()));
    await tester.tap(find.text('Hai người chơi'));
    await tester.pump();
    expect(find.text('Người chơi 1'), findsOneWidget);
    expect(find.text('Người chơi 2'), findsOneWidget);
    expect(find.text('Đến lượt người chơi 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
