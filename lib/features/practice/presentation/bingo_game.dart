import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import '../../../l10n/generated/app_localizations.dart';

import '../../../core/widgets/common_app_bar.dart';
import '../../../core/widgets/game_result_dialog.dart';

enum BingoMode { machine, twoPlayers }

/// A shuffled card uses unique products. Both players receive the same
/// products in different positions and answer the same multiplication calls.
class BingoMatch {
  final Random random;
  late final List<List<int>> boards;
  late final List<int> calls;
  final List<Set<int>> marks = [{}, {}];
  int round = 0, turn = 0;
  int? winner;

  BingoMatch({Random? random}) : random = random ?? Random() {
    final products = {
      for (int a = 2; a <= 9; a++)
        for (int b = 2; b <= 9; b++) a * b,
    }.toList()
      ..shuffle(this.random);
    calls = products.take(25).toList();
    boards = [
      List.of(calls)..shuffle(this.random),
      List.of(calls)..shuffle(this.random)
    ];
  }

  int get answer => calls[round];
  (int, int) get factors {
    final pairs = [
      for (int a = 2; a <= 9; a++)
        for (int b = a; b <= 9; b++)
          if (a * b == answer) (a, b),
    ];
    return pairs[(round + answer) % pairs.length];
  }

  bool hasBingo(int player) {
    final cells = marks[player];
    for (int i = 0; i < 5; i++) {
      if (List.generate(5, (j) => i * 5 + j).every(cells.contains) ||
          List.generate(5, (j) => j * 5 + i).every(cells.contains)) return true;
    }
    return List.generate(5, (i) => i * 6).every(cells.contains) ||
        List.generate(5, (i) => (i + 1) * 4).every(cells.contains);
  }

  bool mark(int player, int cell) {
    if (winner != null || boards[player][cell] != answer) return false;
    marks[player].add(cell);
    if (hasBingo(player)) winner = player;
    return true;
  }

  bool advance() {
    if (round == calls.length - 1) return false;
    round++;
    turn = 1 - turn;
    return true;
  }
}

class BingoScreen extends StatefulWidget {
  const BingoScreen({super.key});
  @override
  State<BingoScreen> createState() => _BingoState();
}

class _BingoState extends State<BingoScreen> {
  final random = Random();
  BingoMode? mode;
  BingoMatch? match;
  Timer? clock, bot, scan, flash;
  int? scanCell, flashCell;
  int scanStep = 0;
  List<int> scanRoute = [];
  int seconds = 30;
  bool answered = false;
  String message = '';
  bool resultShown = false;

  void presentResult(bool won) {
    if (resultShown) return;
    resultShown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final localWinner = mode == BingoMode.twoPlayers ? match?.winner : null;
      final l10n = L10n.of(context)!;
      final action = await showGameResultDialog(
        context,
        won: won,
        title:
            localWinner != null ? l10n.playerWon('${localWinner + 1}') : null,
        description: won ? l10n.bingoFiveConnected : message,
      );
      if (mounted && action == GameResultAction.replay && mode != null) {
        ended = false;
        start(mode!);
      } else if (mounted && action == GameResultAction.close) {
        Navigator.of(context).pop();
      }
    });
  }

  void stopTimers() {
    clock?.cancel();
    bot?.cancel();
    scan?.cancel();
    flash?.cancel();
    scanCell = null;
    flashCell = null;
  }

  void startScan(BingoMatch game) {
    scan?.cancel();
    scanStep = 0;
    scanRoute = List.generate(25, (i) => i)..shuffle(random);
    final target = game.boards[1].indexOf(game.answer);
    // Keep the target for the final step so the light visibly searches.
    scanRoute.remove(target);
    scanRoute.add(target);
    scanCell = scanRoute.first;
    void tick() {
      if (!mounted || match != game || game.winner != null) return;
      if (scanStep >= scanRoute.length - 1) {
        setState(() {
          scanCell = null;
          flashCell = target;
          game.mark(1, target);
          if (game.winner == 1) message = L10n.of(context)!.machineBingo;
        });
        flash = Timer(const Duration(milliseconds: 400), () {
          if (mounted) setState(() => flashCell = null);
        });
        if (game.winner != null) {
          stopTimers();
          presentResult(mode == BingoMode.twoPlayers);
        } else if (answered) {
          bot = Timer(const Duration(milliseconds: 500), finishRound);
        }
        return;
      }
      setState(() => scanCell = scanRoute[++scanStep]);
      final delay = max(45, 145 - scanStep * 4);
      scan = Timer(Duration(milliseconds: delay), tick);
    }

    scan = Timer(const Duration(milliseconds: 145), tick);
  }

  @override
  void dispose() {
    stopTimers();
    super.dispose();
  }

  void start(BingoMode chosen) {
    stopTimers();
    setState(() {
      mode = chosen;
      resultShown = false;
      match = BingoMatch(random: random);
      answered = false;
      message = '';
    });
    startRound();
  }

  void startRound() {
    stopTimers();
    final game = match!;
    setState(() {
      seconds = 30;
      answered = false;
      message = '';
    });
    clock = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (seconds <= 1) {
        finishRound();
      } else {
        setState(() => seconds--);
      }
    });
    if (mode == BingoMode.machine) {
      bot = Timer(Duration(milliseconds: 700 + random.nextInt(900)), () {
        if (!mounted || game.winner != null) return;
        startScan(game);
      });
    }
  }

  void finishRound() {
    stopTimers();
    final game = match!;
    if (mode == BingoMode.twoPlayers && game.turn == 0) {
      game.turn = 1;
      startRound();
      return;
    }
    if (game.advance()) {
      if (mode == BingoMode.twoPlayers) game.turn = 0;
      startRound();
    } else {
      setState(() {
        ended = true;
        message = L10n.of(context)!.bingoNoQuestions;
      });
      presentResult(false);
    }
  }

  bool ended = false;

  void tapCell(int player, int cell) {
    final game = match!;
    if (game.winner != null ||
        ended ||
        answered ||
        (mode == BingoMode.machine ? player != 0 : player != game.turn) ||
        game.marks[player].contains(cell)) return;
    if (game.boards[player][cell] != game.answer) {
      setState(() => message = L10n.of(context)!.bingoWrongCell);
      return;
    }
    setState(() {
      game.mark(player, cell);
      answered = true;
      message = game.winner != null
          ? L10n.of(context)!.playerWon('${player + 1}')
          : L10n.of(context)!.correct;
    });
    if (game.winner != null) {
      stopTimers();
      presentResult(true);
    } else if (mode == BingoMode.machine) {
      clock?.cancel();
      // Let the machine finish its visible search before the next call.
      if (game.marks[1].contains(game.boards[1].indexOf(game.answer))) {
        bot?.cancel();
        bot = Timer(const Duration(milliseconds: 600), finishRound);
      }
    } else {
      // Leave time for the computer to answer this call as well.
      bot?.cancel();
      bot = Timer(const Duration(milliseconds: 700), () {
        if (!mounted) return;
        if (mode == BingoMode.machine) {
          scan?.cancel();
          setState(() {
            scanCell = null;
            game.mark(1, game.boards[1].indexOf(game.answer));
            if (game.winner == 1) message = L10n.of(context)!.machineBingo;
          });
          if (game.winner != null) {
            stopTimers();
            presentResult(false);
            return;
          }
        }
        finishRound();
      });
      clock?.cancel();
    }
  }

  @override
  Widget build(BuildContext context) {
    final game = match;
    if (game != null) {
      return Scaffold(
        appBar: const CommonAppBar(),
        backgroundColor: const Color(0xffedf6f3),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: LayoutBuilder(builder: (context, constraints) {
                final wide = constraints.maxWidth >= 650;
                final width = constraints.maxWidth - 24;
                final available = constraints.maxHeight;
                // Reserve space for the question, card headers and spacing.
                final boardSize = wide
                    ? min(260.0,
                        min((width - 12) / 2 - 16, max(150.0, available - 164)))
                    : min(230.0,
                        min(width - 16, max(130.0, (available - 232) / 2)));
                final boards = [
                  _board(
                      1,
                      mode == BingoMode.machine
                          ? L10n.of(context)!.computer
                          : L10n.of(context)!.playerNumber('2'),
                      const Color(0xffa85a20),
                      boardSize),
                  _board(
                      0,
                      mode == BingoMode.machine
                          ? L10n.of(context)!.you
                          : L10n.of(context)!.playerNumber('1'),
                      const Color(0xff247bc3),
                      boardSize),
                ];
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                  child: Column(children: [
                    if (wide) ...[
                      _questionCard(game),
                      const SizedBox(height: 10),
                      Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: boards[0]),
                            const SizedBox(width: 12),
                            Expanded(child: boards[1]),
                          ]),
                    ] else ...[
                      boards[0],
                      const SizedBox(height: 8),
                      _questionCard(game),
                      const SizedBox(height: 8),
                      boards[1],
                    ],
                    if (message.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(message,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontWeight: FontWeight.normal,
                                color: Color(0xff246754))),
                      ),
                  ]),
                );
              }),
            ),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: const CommonAppBar(),
      backgroundColor: const Color(0xffedf6f3),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                const SizedBox(height: 16),
                const Icon(Icons.grid_view_rounded,
                    size: 70, color: Color(0xff258362)),
                const SizedBox(height: 12),
                Text(L10n.of(context)!.chooseOpponent,
                    textAlign: TextAlign.center,
                    style:
                        TextStyle(fontSize: 26, fontWeight: FontWeight.normal)),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text(L10n.of(context)!.bingoInstructions,
                      textAlign: TextAlign.center),
                ),
                _modeCard(
                    BingoMode.machine,
                    Icons.smart_toy_rounded,
                    L10n.of(context)!.playAgainstMachine,
                    L10n.of(context)!.onePlayerVsComputer),
                const SizedBox(height: 12),
                _modeCard(
                    BingoMode.twoPlayers,
                    Icons.people_rounded,
                    L10n.of(context)!.twoPlayers,
                    L10n.of(context)!.takeTurnsSameDevice),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _questionCard(BingoMatch game) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xffd4eee4), Color(0xfff7fffb)]),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xffb9ddce)),
        ),
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.timer_outlined,
                size: 17, color: Color(0xff28745e)),
            const SizedBox(width: 4),
            Text(
                L10n.of(context)!
                    .bingoRoundTime('$seconds', '${game.round + 1}'),
                style: const TextStyle(
                    color: Color(0xff28745e), fontWeight: FontWeight.normal)),
          ]),
          Text('${game.factors.$1} × ${game.factors.$2} = ?',
              style: const TextStyle(
                  fontSize: 29,
                  fontWeight: FontWeight.normal,
                  color: Color(0xff183b33))),
          Text(
              mode == BingoMode.machine
                  ? L10n.of(context)!.chooseYourBoardCell
                  : L10n.of(context)!.playerTurnNumber('${game.turn + 1}'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Color(0xff48695f))),
        ]),
      );

  Widget _modeCard(
          BingoMode value, IconData icon, String title, String subtitle) =>
      Card(
          child: ListTile(
              leading: Icon(icon, color: const Color(0xff258362), size: 34),
              title: Text(title,
                  style: const TextStyle(fontWeight: FontWeight.normal)),
              subtitle: Text(subtitle),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                ended = false;
                start(value);
              }));

  Widget _board(int player, String title, Color color, [double? boardSize]) {
    final game = match!;
    final active =
        mode == BingoMode.machine ? player == 0 : game.turn == player;
    return Container(
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: .35))),
      clipBehavior: Clip.antiAlias,
      child: Column(children: [
        Container(
            width: double.infinity,
            color: color,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Text(title,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.normal))),
        Padding(
            padding: const EdgeInsets.all(10),
            child: Center(
                child: ConstrainedBox(
                    constraints: BoxConstraints(
                        maxWidth: boardSize ??
                            min(360.0,
                                MediaQuery.sizeOf(context).height * .34)),
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 5,
                              mainAxisSpacing: 5,
                              crossAxisSpacing: 5),
                      itemCount: 25,
                      itemBuilder: (context, cell) {
                        final marked = game.marks[player].contains(cell);
                        final lit = mode == BingoMode.machine &&
                            player == 1 &&
                            (scanCell == cell || flashCell == cell);
                        return AnimatedContainer(
                            duration: const Duration(milliseconds: 65),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: lit
                                  ? const [
                                      BoxShadow(
                                          color: Color(0xffffbf36),
                                          blurRadius: 12,
                                          spreadRadius: 2),
                                    ]
                                  : marked &&
                                          player == 1 &&
                                          mode == BingoMode.machine
                                      ? [
                                          BoxShadow(
                                              color:
                                                  color.withValues(alpha: .45),
                                              blurRadius: 7),
                                        ]
                                      : [],
                            ),
                            child: Material(
                              color: lit
                                  ? const Color(0xffffcf55)
                                  : marked
                                      ? color
                                      : const Color(0xfff0f4f5),
                              borderRadius: BorderRadius.circular(10),
                              child: InkWell(
                                  borderRadius: BorderRadius.circular(10),
                                  onTap: active &&
                                          !marked &&
                                          !answered &&
                                          game.winner == null &&
                                          !ended
                                      ? () => tapCell(player, cell)
                                      : null,
                                  child: Center(
                                      child: Text(
                                          '${game.boards[player][cell]}',
                                          style: TextStyle(
                                              fontSize: 19,
                                              fontWeight: FontWeight.normal,
                                              color: marked
                                                  ? Colors.white
                                                  : const Color(0xff243b42))))),
                            ));
                      },
                    )))),
      ]),
    );
  }
}
