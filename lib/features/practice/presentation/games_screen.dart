export 'crossword_game.dart' show CrosswordScreen, CrosswordLevelsScreen;

import 'package:flutter/material.dart';
import '../../../l10n/generated/app_localizations.dart';

import 'crossword_game.dart';
import 'bingo_game.dart';
import 'arcade_games.dart';
export 'bingo_game.dart' show BingoScreen;

class GamesScreen extends StatelessWidget {
  const GamesScreen({super.key});
  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            L10n.of(context)!.games,
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.normal),
          ),
          const SizedBox(height: 16),
          for (final game in [
            (
              L10n.of(context)!.bingo,
              L10n.of(context)!.bingoGameDescription,
              Icons.grid_3x3,
              const BingoScreen(),
            ),
            (
              L10n.of(context)!.crossword,
              L10n.of(context)!.crosswordGameDescription,
              Icons.apps,
              const CrosswordLevelsScreen(),
            ),
            (
              L10n.of(context)!.mathMaze,
              L10n.of(context)!.mazeDescription,
              Icons.route_rounded,
              const MazeGame(),
            ),
            (
              L10n.of(context)!.answerSnake,
              L10n.of(context)!.snakeDescription,
              Icons.route_rounded,
              const SnakeAnswerGame(),
            ),
          ])
            Card(
              child: ListTile(
                leading: CircleAvatar(child: Icon(game.$3)),
                title: Text(game.$1),
                subtitle: Text(game.$2),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: (_) => game.$4)),
              ),
            ),
        ],
      );
}
