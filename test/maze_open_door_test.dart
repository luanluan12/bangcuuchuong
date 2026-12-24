import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_sprint/features/practice/domain/arcade_games.dart';
import 'package:math_sprint/features/practice/presentation/maze_art.dart';

void main() {
  testWidgets('board animates an opened door with a mutable opened set', (tester) async {
    final maze = MathMaze.generate(Random(4));
    final opened = <ArcadePoint>{};
    late StateSetter update;
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: StatefulBuilder(
      builder: (context, setState) {
        update = setState;
        return AnimatedMazeBoard(maze: maze, player: MathMaze.start,
          opened: opened, onSwipe: (_) {});
      },
    ))));
    update(() => opened.add(maze.gates.first));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
