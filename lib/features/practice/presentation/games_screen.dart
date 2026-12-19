import 'dart:math';

export 'crossword_game.dart' show CrosswordScreen, CrosswordLevelsScreen;

import 'package:flutter/material.dart';

import 'answer_field.dart';
import 'game_frame.dart';
import '../../../core/widgets/game_motion.dart';
import 'crossword_game.dart';

class GamesScreen extends StatelessWidget {
  const GamesScreen({super.key});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      const Text(
        'Trò chơi toán',
        style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 16),
      for (final game in [
        (
          'Bingo',
          'Giải phép cộng để hoàn thành một hàng.',
          Icons.grid_3x3,
          const BingoScreen(),
        ),
        (
          'Ô chữ toán học',
          '50 cấp điền số vào các phép tính giao nhau.',
          Icons.apps,
          const CrosswordLevelsScreen(),
        ),
      ])
        Card(
          child: ListTile(
            leading: CircleAvatar(child: Icon(game.$3)),
            title: Text(game.$1),
            subtitle: Text(game.$2),
            trailing: const Icon(Icons.chevron_right),
            onTap: () =>
                Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: (_) => game.$4)),
          ),
        ),
    ],
  );
}

class BingoScreen extends StatefulWidget {
  const BingoScreen({super.key});
  @override
  State<BingoScreen> createState() => _BingoState();
}

class _BingoState extends State<BingoScreen> {
  final random = Random();
  final input = TextEditingController();
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  void submit() {
    final value = int.tryParse(input.text);
    if (value != null) {
      choose(value);
      input.clear();
    }
  }

  late List<int> board, questions;
  final marked = <int>{};
  int index = 0, left = 1, right = 1;
  String message = '';
  bool won = false;
  @override
  void initState() {
    super.initState();
    reset();
  }

  void reset() {
    board = List.generate(9, (i) => i + 2)..shuffle(random);
    questions = List.of(board)..shuffle(random);
    marked.clear();
    index = 0;
    won = false;
    message = '';
    nextQuestion();
  }

  void nextQuestion() {
    if (index >= questions.length) return;
    left = random.nextInt(questions[index] - 1) + 1;
    right = questions[index] - left;
  }

  void choose(int value) {
    if (won || index >= questions.length || marked.contains(value)) return;
    setState(() {
      if (value != questions[index]) {
        message = 'Chưa đúng, hãy thử lại.';
        return;
      }
      marked.add(value);
      index++;
      const lines = [
        [0, 1, 2],
        [3, 4, 5],
        [6, 7, 8],
        [0, 3, 6],
        [1, 4, 7],
        [2, 5, 8],
        [0, 4, 8],
        [2, 4, 6],
      ];
      won = lines.any((line) => line.every((i) => marked.contains(board[i])));
      message = won ? 'Bingo! Bạn đã hoàn thành một hàng.' : 'Chính xác!';
      nextQuestion();
    });
  }

  @override
  Widget build(BuildContext context) => GameFrame(
    title: 'Bingo',
    celebrate: won,
    subtitle: 'Chọn kết quả để nối ba ô thành một hàng.',
    icon: Icons.grid_view_rounded,
    accent: const Color(0xff287c5d),
    background: const Color(0xffe8f6ed),
    child: GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            won ? 'Bingo!' : '$left + $right = ?',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            children: [
              for (final value in board)
                FilledButton.tonal(
                  onPressed: marked.contains(value) || won
                      ? null
                      : () => choose(value),
                  style: FilledButton.styleFrom(
                    backgroundColor: marked.contains(value)
                        ? const Color(0xffa8dfbc)
                        : const Color(0xffdef1e5),
                    disabledBackgroundColor: marked.contains(value)
                        ? const Color(0xffa8dfbc)
                        : const Color(0xffe8efeb),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    '$value',
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
            ],
          ),
          if (!won) ...[
            const SizedBox(height: 14),
            AnswerField(controller: input, onSubmitted: submit),
            TextButton(onPressed: submit, child: const Text('Gửi đáp án')),
          ],
          if (message.isNotEmpty) CorrectPulse(key: ValueKey('$index-$message'),
              correct: message == 'Chính xác!' || won, child: Text(message, textAlign: TextAlign.center)),
          TextButton.icon(
            onPressed: () => setState(reset),
            icon: const Icon(Icons.refresh),
            label: const Text('Chơi lại'),
          ),
        ],
      ),
    ),
  );
}
