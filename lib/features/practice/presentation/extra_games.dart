import 'dart:async';
import 'dart:math';

export 'caro_game.dart' show CaroGame;

import 'package:flutter/material.dart';

import 'answer_field.dart';
import 'game_frame.dart';
import '../../../core/widgets/game_motion.dart';

import '../domain/models.dart';

class QuickGame extends StatefulWidget {
  final VoidCallback onStart;
  const QuickGame({super.key, required this.onStart});
  @override
  State<QuickGame> createState() => _QuickState();
}

class _QuickState extends State<QuickGame> {
  final generator = ProblemGenerator();
  late Problem problem;
  Timer? timer;
  int seconds = 30, score = 0;
  bool running = false;
  final input = TextEditingController();
  @override
  void initState() {
    super.initState();
    problem = generator.generate(Operation.multiply, 10);
  }

  void start() {
    timer?.cancel();
    setState(() {
      seconds = 30;
      score = 0;
      running = true;
      problem = generator.generate(Operation.multiply, 10);
      input.clear();
    });
    widget.onStart();
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() {
        seconds--;
        if (seconds <= 0) {
          running = false;
          t.cancel();
        }
      });
    });
  }

  void submit() {
    if (!running || int.tryParse(input.text.trim()) == null) return;
    setState(() {
      if (int.parse(input.text.trim()) == problem.answer) score++;
      input.clear();
      problem = generator.generate(Operation.multiply, 10);
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GameFrame(
    title: 'Tính nhanh',
    celebrate: seconds == 0,
    subtitle: 'Đua với đồng hồ trong 30 giây.',
    icon: Icons.bolt_rounded,
    accent: const Color(0xffb76a13),
    background: const Color(0xfffff5e3),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GameCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '$seconds giây',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 20,
                    ),
                  ),
                  CorrectPulse(key: ValueKey(score), correct: score > 0, child: Text(
                    '$score điểm',
                    style: const TextStyle(
                      color: Color(0xffa45b0d),
                      fontWeight: FontWeight.w900,
                    ),
                  )),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: seconds / 30,
                color: const Color(0xffd9861c),
                backgroundColor: const Color(0xffffe4b4),
                minHeight: 8,
                borderRadius: BorderRadius.circular(8),
              ),
              const SizedBox(height: 22),
              Text(
                running
                    ? '${problem.text} = ?'
                    : seconds == 0
                    ? 'Kết quả: $score điểm'
                    : 'Sẵn sàng?',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 18),
              if (running) ...[
                AnswerField(controller: input, onSubmitted: submit),
                const SizedBox(height: 10),
                FilledButton(onPressed: submit, child: const Text('Trả lời')),
              ] else
                FilledButton(
                  onPressed: start,
                  child: Text(seconds == 0 ? 'Chơi lại' : 'Bắt đầu 30 giây'),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

class MissingGame extends StatefulWidget {
  final bool divide;
  const MissingGame({super.key, required this.divide});
  @override
  State<MissingGame> createState() => _MissingState();
}

class _MissingState extends State<MissingGame> {
  final random = Random();
  final input = TextEditingController();
  int a = 1, b = 1, score = 0;
  String message = '';
  void next() {
    a = random.nextInt(9) + 2;
    b = random.nextInt(10) + 1;
  }

  @override
  void initState() {
    super.initState();
    next();
  }

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  void check() {
    final v = int.tryParse(input.text.trim());
    if (v == null) return;
    setState(() {
      if (v == b) {
        score++;
        message = 'Chính xác!';
        next();
        input.clear();
      } else {
        message = 'Thử lại nhé!';
      }
    });
  }

  @override
  Widget build(BuildContext context) => GameFrame(
    title: widget.divide ? 'Thiếu số chia' : 'Thiếu số nhân',
    subtitle: 'Tìm chữ số còn thiếu trong phép tính.',
    icon: Icons.extension_rounded,
    accent: const Color(0xff357e82),
    background: const Color(0xffeaf6f3),
    child: GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '$score câu đúng',
            textAlign: TextAlign.end,
            style: const TextStyle(
              color: Color(0xff267768),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            widget.divide ? '${a * b} ÷ □ = $a' : '$a × □ = ${a * b}',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 18),
          AnswerField(
            controller: input,
            label: 'Số còn thiếu',
            onSubmitted: check,
          ),
          const SizedBox(height: 10),
          FilledButton(onPressed: check, child: const Text('Kiểm tra')),
          if (message.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: CorrectPulse(key: ValueKey('$score-$message'), correct: message == 'Chính xác!',
                  child: Text(message, textAlign: TextAlign.center)),
            ),
        ],
      ),
    ),
  );
}
