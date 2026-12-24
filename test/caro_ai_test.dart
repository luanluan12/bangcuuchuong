import 'package:flutter_test/flutter_test.dart';
import 'package:math_sprint/features/practice/domain/caro_ai.dart';

void main() {
  const ai = CaroAi();

  test('takes a winning move before defending', () {
    final board = <CaroPoint, bool>{
      for (int x = 0; x < 4; x++) (x, 0): false,
      for (int x = 0; x < 4; x++) (x, 2): true,
      (-1, 0): true,
      (-1, 2): false,
    };
    final before = Map.of(board);
    expect(ai.chooseMove(board), (4, 0));
    expect(board, before);
  });

  test('blocks an immediate opponent win', () {
    final board = <CaroPoint, bool>{
      for (int x = 0; x < 4; x++) (x, x): true,
      (-1, -1): false,
      (2, 0): false,
    };
    expect(ai.chooseMove(board), (4, 4));
  });

  test('handles an empty board and searches a midgame', () {
    expect(ai.chooseMove({}), (0, 0));
    final board = <CaroPoint, bool>{
      (0, 0): true,
      (1, 0): false,
      (0, 1): true,
      (1, 1): false,
      (2, 1): true,
      (-1, 0): false,
      (2, 2): true,
    };
    expect(board.containsKey(ai.chooseMove(board)), isFalse);
  });
}
