import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_sprint/features/practice/domain/arcade_games.dart';
import 'package:math_sprint/features/practice/presentation/arcade_games.dart';

void main() {
  test('new answers spawn away from the snake head after eating', () {
    for (var seed = 0; seed < 100; seed++) {
      final snake = AnswerSnake(Random(seed));
      void checkFood() {
        final head = snake.body.first;
        expect(snake.food.length, 3);
        for (final point in snake.food.keys) {
          final distance =
              (point.$1 - head.$1).abs() + (point.$2 - head.$2).abs();
          expect(
              distance, greaterThanOrEqualTo(AnswerSnake.minimumFoodDistance));
          expect(snake.body.contains(point), isFalse);
        }
      }

      checkFood();
      snake.food = {(5, 5): snake.question.answer};
      expect(snake.step(ArcadeDirection.right), SnakeStep.correct);
      checkFood();
    }
  });
  test('generated mazes connect the start, gates and exit', () {
    for (int seed = 0; seed < 30; seed++) {
      final maze = MathMaze.generate(Random(seed));
      final visited = <ArcadePoint>{MathMaze.start};
      final queue = <ArcadePoint>[MathMaze.start];
      for (int i = 0; i < queue.length; i++) {
        for (final direction in ArcadeDirection.values) {
          final next = direction.step(queue[i]);
          if (maze.canMove(next) && visited.add(next)) queue.add(next);
        }
      }
      expect(visited, contains(maze.exit));
      expect(maze.height, inInclusiveRange(25, 29));
      expect(maze.gates.length, anyOf(6, 7));
      expect(maze.gates.every(visited.contains), isTrue);
      // Every door must block the unique route until it is opened.
      for (final door in maze.gates) {
        final reachable = <ArcadePoint>{MathMaze.start};
        final pending = <ArcadePoint>[MathMaze.start];
        for (var i = 0; i < pending.length; i++) {
          for (final direction in ArcadeDirection.values) {
            final next = direction.step(pending[i]);
            if (next != door && maze.canMove(next) && reachable.add(next)) {
              pending.add(next);
            }
          }
        }
        expect(reachable.contains(maze.exit), isFalse);
      }
    }
  });

  test('snake grows on correct food and ends on a wrong answer', () {
    final snake = AnswerSnake(Random(1));
    final answer = snake.question.answer;
    snake.food = {(5, 5): answer};
    expect(snake.step(ArcadeDirection.right), SnakeStep.correct);
    expect(snake.score, 1);
    expect(snake.body.length, 4);
    snake.food = {(6, 5): snake.question.answer + 1};
    expect(snake.step(ArcadeDirection.right), SnakeStep.wrong);
    expect(snake.lives, 0);
    expect(snake.step(ArcadeDirection.right), SnakeStep.lost);
  });

  testWidgets('wrong answer opens the loss dialog and replay resets the game',
      (tester) async {
    await tester.pumpWidget(MaterialApp(home: SnakeAnswerGame(createSnake: () {
      final snake = AnswerSnake(Random(1));
      snake.food = {(5, 5): snake.question.answer + 1};
      return snake;
    })));
    await tester.ensureVisible(find.text('Bắt đầu'));
    await tester.tap(find.text('Bắt đầu'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('Bạn đã thua!'), findsOneWidget);
    expect(find.textContaining('Rắn đã cắn nhầm đáp án.'), findsOneWidget);
    await tester.tap(find.text('Chơi lại'));
    await tester.pumpAndSettle();
    expect(find.text('Bạn đã thua!'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('both arcade screens open and snake can pause', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: MazeGame()));
    expect(find.text('Mê cung toán học'), findsOneWidget);
    expect(find.byTooltip('Lên'), findsOneWidget);
    await tester.pumpWidget(const MaterialApp(home: SnakeAnswerGame()));
    await tester.ensureVisible(find.text('Bắt đầu'));
    await tester.tap(find.text('Bắt đầu'));
    await tester.pump();
    await tester.ensureVisible(find.text('Tạm dừng'));
    await tester.tap(find.text('Tạm dừng'));
    await tester.pump();
    expect(find.text('Tiếp tục'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
