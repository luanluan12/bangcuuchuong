import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/widgets/common_app_bar.dart';
import '../../../core/widgets/game_result_dialog.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/models.dart';
import '../data/quick_ranking_repository.dart';

export 'caro_game.dart' show CaroGame;

class QuickGame extends StatefulWidget {
  final VoidCallback onStart;
  const QuickGame({super.key, required this.onStart});

  @override
  State<QuickGame> createState() => _QuickLobbyState();
}

class _QuickLobbyState extends State<QuickGame> {
  final _ranking = QuickRankingRepository();
  late Future<List<QuickRankingEntry>> _entries;

  @override
  void initState() {
    super.initState();
    _entries = _ranking.load();
  }

  Future<void> _play() async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => _QuickRound(onStart: widget.onStart, ranking: _ranking),
    ));
    if (mounted) setState(() => _entries = _ranking.load());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: const CommonAppBar(),
        backgroundColor: const Color(0xfff1f4fa),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [Color(0xffffe7b5), Color(0xffffcf85)]),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Column(children: [
                      const Icon(Icons.bolt_rounded,
                          size: 54, color: Color(0xffb75c0b)),
                      Text(L10n.of(context)!.quickMath,
                          style: TextStyle(
                              fontSize: 30, fontWeight: FontWeight.normal)),
                      const SizedBox(height: 6),
                      Text(L10n.of(context)!.multiplicationGameDescription,
                          textAlign: TextAlign.center),
                      const SizedBox(height: 18),
                      SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _play,
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xffb75c0b),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: Text(L10n.of(context)!.start),
                          )),
                    ]),
                  ),
                  const SizedBox(height: 24),
                  Row(children: [
                    Icon(Icons.emoji_events_rounded, color: Color(0xffb75c0b)),
                    SizedBox(width: 8),
                    Text(L10n.of(context)!.leaderboard,
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.normal)),
                  ]),
                  Text(L10n.of(context)!.localRecords,
                      style: TextStyle(color: Colors.black54)),
                  const SizedBox(height: 12),
                  FutureBuilder<List<QuickRankingEntry>>(
                    future: _entries,
                    builder: (context, snapshot) {
                      if (snapshot.hasError)
                        return Text(L10n.of(context)!.leaderboardLoadError);
                      if (!snapshot.hasData)
                        return const Center(child: CircularProgressIndicator());
                      final entries = snapshot.data!;
                      if (entries.isEmpty)
                        return Card(
                            child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Text(L10n.of(context)!.playFirstToRecord,
                              textAlign: TextAlign.center),
                        ));
                      return Column(children: [
                        for (int i = 0; i < entries.length; i++)
                          Card(
                              child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: i < 3
                                  ? const Color(0xffffdf9f)
                                  : const Color(0xffe1e7f1),
                              child: Text('${i + 1}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.normal)),
                            ),
                            title: Text(entries[i].name.isEmpty ||
                                    entries[i].name == 'Học viên'
                                ? L10n.of(context)!.learner
                                : entries[i].name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.normal)),
                            subtitle: Text(L10n.of(context)!.quickScoreRow(
                                '${entries[i].correct}',
                                '${(entries[i].accuracy * 100).toStringAsFixed(0)}')),
                          )),
                      ]);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _QuickRound extends StatefulWidget {
  final VoidCallback onStart;
  final QuickRankingRepository ranking;
  const _QuickRound({required this.onStart, required this.ranking});

  @override
  State<_QuickRound> createState() => _QuickState();
}

class _QuickState extends State<_QuickRound> {
  final _random = Random();
  Timer? _timer;
  Timer? _advance;
  late Problem _problem;
  int _seconds = 60, _score = 0, _total = 0;
  String _answer = '';
  bool? _correct;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _nextProblem() {
    Problem next;
    do {
      final a = _random.nextInt(8) + 2;
      final b = _random.nextInt(8) + 2;
      next = Problem(a, b, a * b, Operation.multiply);
    } while (_hasProblem &&
        next.left == _problem.left &&
        next.right == _problem.right);
    _problem = next;
    _hasProblem = true;
  }

  bool _hasProblem = false;

  void _start() {
    _timer?.cancel();
    _advance?.cancel();
    _seconds = 60;
    _score = 0;
    _total = 0;
    _answer = '';
    _correct = null;
    _finished = false;
    _nextProblem();
    widget.onStart();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _seconds--);
      if (_seconds <= 0) {
        timer.cancel();
        _advance?.cancel();
        _finish();
      }
    });
  }

  Future<void> _finish() async {
    setState(() => _finished = true);
    var saved = true;
    try {
      await widget.ranking.save(_score, _total);
    } catch (_) {
      saved = false;
    }
    if (!mounted) return;
    final action = await showGameResultDialog(context,
        won: _score > 0,
        title: L10n.of(context)!.timeUp,
        description: '${L10n.of(context)!.scoreSummary('$_score', '$_total')}'
            '${saved ? '' : ' ${L10n.of(context)!.scoreNotSaved}'}');
    if (!mounted) return;
    if (action == GameResultAction.replay) {
      setState(_start);
    } else {
      Navigator.of(context).pop();
    }
  }

  void _key(String key) {
    if (_finished || _correct != null) return;
    if (key == 'check') {
      final value = int.tryParse(_answer);
      if (value == null) return;
      setState(() {
        _total++;
        _correct = value == _problem.answer;
        if (_correct!) _score++;
      });
      _advance = Timer(const Duration(milliseconds: 450), () {
        if (!mounted || _finished) return;
        setState(() {
          _answer = '';
          _correct = null;
          _nextProblem();
        });
      });
    } else {
      setState(() {
        if (key == 'back') {
          if (_answer.isNotEmpty)
            _answer = _answer.substring(0, _answer.length - 1);
        } else if (_answer.length < 3) {
          _answer += key;
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _advance?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final feedback = _correct;
    return Scaffold(
      appBar: const CommonAppBar(),
      backgroundColor: const Color(0xfff1f4fa),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: LayoutBuilder(builder: (context, constraints) {
              final compact = constraints.maxHeight < 600;
              return SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                      minHeight: constraints.maxHeight > 20
                          ? constraints.maxHeight - 20
                          : 0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(height: compact ? 12 : 28),
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: const Color(0xffffd49a)),
                        ),
                        child: Row(children: [
                          Expanded(
                              child: Column(children: [
                            Text(L10n.of(context)!.correct,
                                style: TextStyle(color: Colors.black54)),
                            Text('$_score',
                                style: const TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.normal,
                                    color: Color(0xffed760e))),
                          ])),
                          Container(
                              width: 1,
                              height: 52,
                              color: const Color(0xffffd49a)),
                          Expanded(
                              child: Column(children: [
                            const Icon(Icons.timer_outlined,
                                color: Colors.black54),
                            Text('$_seconds',
                                style: const TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.normal)),
                            Text(L10n.of(context)!.timeUnitSeconds,
                                style: TextStyle(color: Colors.black54)),
                          ])),
                        ]),
                      ),
                      SizedBox(height: compact ? 8 : 22),
                      Text(_problem.text,
                          style: TextStyle(
                              fontSize: compact ? 40 : 56,
                              fontWeight: FontWeight.normal)),
                      SizedBox(height: compact ? 6 : 16),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: double.infinity,
                        padding:
                            EdgeInsets.symmetric(vertical: compact ? 8 : 18),
                        decoration: BoxDecoration(
                          color: feedback == null
                              ? const Color(0xffe7eaf1)
                              : feedback
                                  ? const Color(0xffc9efda)
                                  : const Color(0xffffd5d4),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Text(_answer.isEmpty ? '?' : _answer,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 36, fontWeight: FontWeight.normal)),
                      ),
                      SizedBox(height: compact ? 12 : 24),
                      for (final row in const [
                        ['1', '2', '3'],
                        ['4', '5', '6'],
                        ['7', '8', '9'],
                        ['back', '0', 'check'],
                      ])
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(children: [
                            for (final key in row)
                              Expanded(
                                  child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: Material(
                                  color: key == 'back' || key == 'check'
                                      ? const Color(0xfffaecd7)
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(16),
                                    onTap: () => _key(key),
                                    child: SizedBox(
                                      height: compact ? 44 : 58,
                                      child: Center(
                                          child: key == 'back'
                                              ? const Icon(
                                                  Icons.backspace_outlined)
                                              : key == 'check'
                                                  ? const Icon(
                                                      Icons.check_rounded,
                                                      color: Colors.green)
                                                  : Text(key,
                                                      style: const TextStyle(
                                                          fontSize: 25,
                                                          fontWeight: FontWeight
                                                              .w700))),
                                    ),
                                  ),
                                ),
                              )),
                          ]),
                        ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
