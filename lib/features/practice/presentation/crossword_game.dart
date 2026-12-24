import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/widgets/common_app_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/widgets/game_motion.dart';
import '../../../l10n/generated/app_localizations.dart';

/// Two additive chains form a connected grid through their outer product.
/// Every crossing therefore satisfies both its horizontal and vertical equation.
class MathCrossword {
  final int level;
  late final List<int> rows, columns;
  late final List<String> rowOps, colOps;
  late final List<int> numbers;
  late final Set<int> blanks;
  late final List<int> tiles;
  MathCrossword(this.level, {Random? random}) {
    final rng = random ?? Random();
    final count = level <= 10 ? 3 : 5;
    final range = level <= 5
        ? 3
        : level <= 20
            ? 5
            : 9;
    (List<int>, List<String>) chain() {
      final a = 1 + rng.nextInt(range);
      final b = 1 + rng.nextInt(range);
      final values = [a, b, a + b];
      final ops = ['+'];
      while (values.length < count) {
        final last = values.last;
        final term = 1 + rng.nextInt(range);
        final subtract = level > 20 && last > term && rng.nextBool();
        values.addAll([term, subtract ? last - term : last + term]);
        ops.add(subtract ? '−' : '+');
      }
      return (values, ops);
    }

    final vertical = chain();
    final horizontal = chain();
    rows = vertical.$1;
    rowOps = vertical.$2;
    columns = horizontal.$1;
    colOps = horizontal.$2;
    numbers = [
      for (final r in rows)
        for (final c in columns) r * c,
    ];
    final order = List.generate(numbers.length, (i) => i)..shuffle(rng);
    final fraction = level <= 10
        ? .35
        : level <= 30
            ? .42
            : .55;
    blanks = order.take(max(2, (numbers.length * fraction).round())).toSet();
    tiles = [for (final i in blanks) numbers[i]]..shuffle(rng);
  }
  int get count => rows.length;

  bool valid(List<int?> values) {
    if (values.any((v) => v == null)) return false;
    bool matches(int a, int b, int c, String op) =>
        (op == '+' ? a + b : a - b) == c;
    for (int start = 0; start < count - 2; start += 2) {
      for (int i = 0; i < count; i++) {
        if (!matches(values[i * count + start]!, values[i * count + start + 1]!,
            values[i * count + start + 2]!, colOps[start ~/ 2])) return false;
        if (!matches(
            values[start * count + i]!,
            values[(start + 1) * count + i]!,
            values[(start + 2) * count + i]!,
            rowOps[start ~/ 2])) return false;
      }
    }
    return true;
  }
}

class CrosswordScreen extends StatefulWidget {
  final int initialLevel;
  final int? randomSeed;
  const CrosswordScreen({super.key, this.initialLevel = 1, this.randomSeed});
  @override
  State<CrosswordScreen> createState() => _CrosswordState();
}

class _CrosswordState extends State<CrosswordScreen> {
  static const accent = Color(0xff6551a8);
  int level = 1, unlocked = 1, completed = 0, attempts = 9, hints = 3;
  late MathCrossword puzzle;
  late List<int?> values;
  late List<int?> placed;
  final history = <(int, int?)>[];
  int? selected;
  bool solved = false;
  String message = '';
  late final Random random = Random(widget.randomSeed);

  @override
  void initState() {
    super.initState();
    load(widget.initialLevel.clamp(1, 50));
    restore();
  }

  Future<void> restore() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      unlocked = (prefs.getInt('crossword_unlocked') ?? 1).clamp(1, 50);
      completed = prefs.getInt('crossword_completed') ?? unlocked - 1;
      final next = min(50, completed + 1);
      if (level < next && !solved) load(next);
    });
  }

  void load(int next) {
    level = next;
    final previous = _lastNumbers;
    do {
      puzzle = MathCrossword(next, random: random);
    } while (previous != null && _sameNumbers(previous, puzzle.numbers));
    _lastNumbers = List.of(puzzle.numbers);
    values = [
      for (int i = 0; i < puzzle.numbers.length; i++)
        if (puzzle.blanks.contains(i)) null else puzzle.numbers[i],
    ];
    placed = List.filled(values.length, null);
    selected = puzzle.blanks.first;
    attempts = 9;
    hints = 3;
    solved = false;
    message = '';
    history.clear();
  }

  List<int>? _lastNumbers;
  bool _sameNumbers(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void assign(int tile, [int? target]) {
    final i = target ?? selected;
    if (solved ||
        attempts == 0 ||
        i == null ||
        !puzzle.blanks.contains(i) ||
        placed.contains(tile)) return;
    setState(() {
      history.add((i, placed[i]));
      placed[i] = tile;
      values[i] = puzzle.tiles[tile];
      message = '';
      selected = puzzle.blanks.where((b) => placed[b] == null).firstOrNull ?? i;
    });
    if (!values.contains(null)) check();
  }

  void removeTile(int i) {
    if (solved || attempts == 0) return;
    setState(() {
      if (placed[i] != null) {
        history.add((i, placed[i]));
        placed[i] = null;
        values[i] = null;
      }
      selected = i;
      message = '';
    });
  }

  void undo() {
    if (history.isEmpty || solved) return;
    setState(() {
      final (i, previous) = history.removeLast();
      placed[i] = previous;
      values[i] = previous == null ? null : puzzle.tiles[previous];
      selected = i;
      message = '';
    });
  }

  void hint() {
    if (solved || hints == 0) return;
    // Clear conflicting placements before revealing a cell.
    final i =
        puzzle.blanks.where((b) => values[b] != puzzle.numbers[b]).firstOrNull;
    if (i == null) return;
    setState(() {
      final tile = puzzle.tiles
          .asMap()
          .entries
          .where((e) => e.value == puzzle.numbers[i] && !placed.contains(e.key))
          .map((e) => e.key)
          .firstOrNull;
      if (tile == null) {
        final owner = puzzle.blanks.firstWhere((b) =>
            values[b] == puzzle.numbers[i] && values[b] != puzzle.numbers[b]);
        final t = placed[owner]!;
        history.add((owner, t));
        placed[owner] = null;
        values[owner] = null;
      }
      final available = puzzle.tiles.asMap().entries.firstWhere(
          (e) => e.value == puzzle.numbers[i] && !placed.contains(e.key));
      history.add((i, placed[i]));
      placed[i] = available.key;
      values[i] = available.value;
      selected = i;
      hints--;
      message = L10n.of(context)!.crosswordHintUsed;
    });
    if (!values.contains(null)) check();
  }

  Future<void> check() async {
    if (values.contains(null)) {
      setState(() => message = L10n.of(context)!.fillPurpleCells);
      return;
    }
    if (!puzzle.valid(values)) {
      setState(() {
        attempts--;
        message = attempts == 0
            ? L10n.of(context)!.crosswordNoAttempts
            : L10n.of(context)!.crosswordEquationIncorrect;
      });
      return;
    }
    final next = min(50, level + 1);
    setState(() {
      solved = true;
      completed = max(completed, level);
      message = L10n.of(context)!.crosswordAllCorrect;
      unlocked = max(unlocked, next);
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('crossword_unlocked', unlocked);
    await prefs.setInt('crossword_completed', completed);
  }

  Future<void> showPath() async {
    final next = await Navigator.of(context).push<int>(MaterialPageRoute(
      builder: (_) =>
          _LevelPath(unlocked: unlocked, current: level, completed: completed),
    ));
    if (next != null && mounted && completed < 50) {
      setState(() => load(max(next, completed + 1)));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: const CommonAppBar(),
        backgroundColor: const Color(0xffedf4fb),
        body: SafeArea(
            child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 8),
                          Row(children: [
                            Expanded(
                                child: _pill(
                                    L10n.of(context)!
                                        .levelCount('$level', '50'),
                                    Icons.flag_rounded)),
                            const SizedBox(width: 8),
                            _pill(L10n.of(context)!.attemptCount('$attempts'),
                                Icons.favorite_rounded),
                            const SizedBox(width: 8),
                            _pill(
                                '${values.where((v) => v != null).length - (values.length - puzzle.blanks.length)}/${puzzle.blanks.length}',
                                Icons.check_rounded),
                          ]),
                          const SizedBox(height: 16),
                          Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              alignment: WrapAlignment.center,
                              children: [
                                for (int t = 0; t < puzzle.tiles.length; t++)
                                  if (!placed.contains(t)) _tile(t)
                              ]),
                          const SizedBox(height: 16),
                          Stack(clipBehavior: Clip.none, children: [
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 22),
                              decoration: BoxDecoration(
                                  color: const Color(0xfffbfdff),
                                  border: Border.all(
                                      color: const Color(0xffd8e5f2)),
                                  borderRadius: BorderRadius.circular(28),
                                  boxShadow: [
                                    BoxShadow(
                                        color: accent.withValues(alpha: .09),
                                        blurRadius: 18,
                                        offset: const Offset(0, 6))
                                  ]),
                              child: LayoutBuilder(builder: (context, c) {
                                final side = min(
                                    80.0, c.maxWidth / (puzzle.count * 2 - 1));
                                final width = puzzle.count * 2 - 1;
                                return Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      for (int y = 0; y < width; y++)
                                        Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              for (int x = 0; x < width; x++)
                                                _cell(x, y, side),
                                            ]),
                                    ]);
                              }),
                            ),
                            CompletionCelebration(active: solved),
                          ]),
                          const SizedBox(height: 14),
                          if (message.isNotEmpty && !solved)
                            Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Text(message,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.normal,
                                        color: accent))),
                          if (solved)
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xffe2f4eb),
                                borderRadius: BorderRadius.circular(22),
                                border:
                                    Border.all(color: const Color(0xffb4dfc8)),
                              ),
                              child: Row(children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: const BoxDecoration(
                                    color: Color(0xffc2ead5),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.emoji_events_rounded,
                                      color: Color(0xff237c58), size: 26),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                    child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(L10n.of(context)!.completed,
                                        style: TextStyle(
                                            color: Color(0xff205d47),
                                            fontSize: 18,
                                            fontWeight: FontWeight.normal)),
                                    Text(message,
                                        style: const TextStyle(
                                            color: Color(0xff416f5c))),
                                  ],
                                )),
                              ]),
                            ),
                          if (solved) const SizedBox(height: 12),
                          if (solved || attempts == 0)
                            FilledButton.icon(
                              onPressed: solved
                                  ? () => level < 50
                                      ? setState(() => load(level + 1))
                                      : showPath()
                                  : () => setState(() => load(level)),
                              icon: Icon(solved
                                  ? Icons.arrow_forward
                                  : Icons.refresh_rounded),
                              label: Text(solved
                                  ? (level < 50
                                      ? L10n.of(context)!.nextLevel
                                      : L10n.of(context)!.viewPath)
                                  : L10n.of(context)!.playAgain),
                            ),
                        ]),
                  ),
                ))),
      );

  Widget _tile(int tile) {
    final unavailable = placed.contains(tile) || solved || attempts == 0;
    Widget face(Color color) => Container(
          width: 48,
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
              color: color, borderRadius: BorderRadius.circular(13)),
          child: Text('${puzzle.tiles[tile]}',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.normal)),
        );
    if (unavailable)
      return face(placed.contains(tile)
          ? const Color(0xff20a386)
          : const Color(0xffcbd5e1));
    return Draggable<int>(
      key: ValueKey('crossword-tile-$tile'),
      data: tile,
      feedback: Material(
          color: Colors.transparent,
          elevation: 6,
          borderRadius: BorderRadius.circular(13),
          child: face(const Color(0xff397ed9))),
      childWhenDragging: face(const Color(0xffcbd5e1)),
      child: GestureDetector(
          onTap: () => assign(tile), child: face(const Color(0xff397ed9))),
    );
  }

  Widget _pill(String text, IconData icon) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
            color: const Color(0xfff8fbff),
            border: Border.all(color: const Color(0xffd8e5f2)),
            borderRadius: BorderRadius.circular(22)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: accent, size: 18),
          const SizedBox(width: 4),
          Flexible(
              child: Text(text,
                  style: const TextStyle(
                      fontWeight: FontWeight.normal, fontSize: 13))),
        ]),
      );

  Widget _cell(int x, int y, double side) {
    String? label;
    int? index;
    if (x.isEven && y.isEven) {
      index = (y ~/ 2) * puzzle.count + x ~/ 2;
      label = values[index]?.toString() ?? '?';
    } else if (y.isEven && x.isOdd) {
      final segment = (x - 1) ~/ 4;
      label = x % 4 == 1 ? puzzle.colOps[segment] : '=';
    } else if (x.isEven && y.isOdd) {
      final segment = (y - 1) ~/ 4;
      label = y % 4 == 1 ? puzzle.rowOps[segment] : '=';
    }
    final editable = index != null && puzzle.blanks.contains(index);
    final active = editable && index == selected && !solved;
    return SizedBox(
        width: side,
        height: side,
        child: label == null
            ? null
            : Padding(
                padding: const EdgeInsets.all(2),
                child: DragTarget<int>(
                    key: ValueKey('crossword-cell-$index-$x-$y'),
                    onWillAcceptWithDetails: (details) =>
                        editable &&
                        !solved &&
                        attempts > 0 &&
                        !placed.contains(details.data),
                    onAcceptWithDetails: (details) {
                      if (index != null) assign(details.data, index);
                    },
                    builder: (context, candidates, rejected) => CorrectPulse(
                        correct: editable &&
                            index != null &&
                            values[index] == puzzle.numbers[index],
                        child: Material(
                          color: candidates.isNotEmpty
                              ? const Color(0xffa9e8c9)
                              : active
                                  ? const Color(0xffcbbaff)
                                  : editable
                                      ? const Color(0xffeae3ff)
                                      : index != null
                                          ? const Color(0xffe3f2f0)
                                          : const Color(0xfff2f5fa),
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: editable && !solved && attempts > 0
                                ? () => removeTile(index!)
                                : null,
                            child: Center(
                                child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(label!,
                                        style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.normal,
                                            color: editable
                                                ? accent
                                                : const Color(0xff254460))))),
                          ),
                        ))),
              ));
  }
}

class CrosswordLevelsScreen extends StatefulWidget {
  const CrosswordLevelsScreen({super.key});
  @override
  State<CrosswordLevelsScreen> createState() => _CrosswordLevelsState();
}

class _CrosswordLevelsState extends State<CrosswordLevelsScreen> {
  int unlocked = 1, current = 1, completed = 0;
  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        unlocked = (prefs.getInt('crossword_unlocked') ?? 1).clamp(1, 50);
        completed = prefs.getInt('crossword_completed') ?? unlocked - 1;
        current = min(50, completed + 1);
      });
    }
  }

  Future<void> open(int level) async {
    if (completed >= 50) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(L10n.of(context)!.levelsCompleteTitle),
          content: Text(L10n.of(context)!.levelsCompleteBody),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(L10n.of(context)!.close)),
          ],
        ),
      );
      return;
    }
    level = max(level, completed + 1);
    current = level;
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => CrosswordScreen(initialLevel: level),
    ));
    await refresh();
  }

  @override
  Widget build(BuildContext context) => _LevelPath(
      unlocked: unlocked,
      current: current,
      completed: completed,
      onSelect: open);
}

class _LevelPath extends StatefulWidget {
  final int unlocked, current;
  final int completed;
  final ValueChanged<int>? onSelect;
  const _LevelPath(
      {required this.unlocked,
      required this.current,
      this.completed = 0,
      this.onSelect});
  @override
  State<_LevelPath> createState() => _LevelPathState();
}

class _LevelPathState extends State<_LevelPath> {
  late int selected = widget.current;
  late final ScrollController scroll = ScrollController(
    initialScrollOffset:
        max(0, ((widget.current - 1) ~/ 3 - 1) * 160).toDouble(),
  );

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  void play() {
    if (widget.onSelect != null) {
      widget.onSelect!(selected);
    } else {
      Navigator.pop(context, selected);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xffc9f2e9),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: LayoutBuilder(builder: (context, viewport) {
            final width = viewport.maxWidth;
            const rowHeight = 160.0;
            const top = 100.0;
            Offset position(int index) {
              final row = index ~/ 3;
              final col = row.isEven ? index % 3 : 2 - index % 3;
              return Offset(
                  width * [0.22, 0.5, 0.78][col], top + row * rowHeight + 65);
            }

            final points = List.generate(50, position);
            return Stack(children: [
              Positioned.fill(
                  child: SingleChildScrollView(
                controller: scroll,
                child: SizedBox(
                  width: width,
                  height: top + 17 * rowHeight + 100,
                  child: Stack(children: [
                    Positioned.fill(
                        child: CustomPaint(painter: _RoadPainter(points))),
                    for (int i = 0; i < 50; i++)
                      Positioned(
                        left: points[i].dx - 34,
                        top: points[i].dy - 29,
                        width: 68,
                        height: 78,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: i < widget.unlocked && i + 1 > widget.completed
                              ? () => setState(() => selected = i + 1)
                              : null,
                          child: Column(children: [
                            Container(
                              width: 52,
                              height: 52,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: selected == i + 1
                                        ? const [
                                            Color(0xffffe37c),
                                            Color(0xffffa322)
                                          ]
                                        : i < widget.unlocked
                                            ? const [
                                                Color(0xff70d8b3),
                                                Color(0xff24a784)
                                              ]
                                            : const [
                                                Color(0xffb0b8bd),
                                                Color(0xff77848c)
                                              ]),
                                border: Border.all(
                                    color: Colors.white.withValues(alpha: .7),
                                    width: 2.5),
                                boxShadow: [
                                  BoxShadow(
                                      color: selected == i + 1
                                          ? const Color(0xffc56a16)
                                          : const Color(0xff52606a),
                                      offset: const Offset(0, 5)),
                                  const BoxShadow(
                                      color: Color(0x33000000),
                                      blurRadius: 6,
                                      offset: Offset(0, 7))
                                ],
                              ),
                              child: Text('${i + 1}',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 21,
                                      fontWeight: FontWeight.normal,
                                      shadows: [
                                        Shadow(
                                            color: Color(0x66000000),
                                            offset: Offset(0, 2))
                                      ])),
                            ),
                            const SizedBox(height: 4),
                            Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  for (int s = 0; s < 3; s++)
                                    Icon(
                                        i + 1 < widget.unlocked
                                            ? Icons.star_rounded
                                            : Icons.star_border_rounded,
                                        size: 16,
                                        color: i + 1 < widget.unlocked
                                            ? const Color(0xffffae20)
                                            : const Color(0xfffff5dc)),
                                ]),
                          ]),
                        ),
                      ),
                  ]),
                ),
              )),
              Positioned(
                  top: 12, left: 12, right: 12, child: const CommonHeader()),
              Positioned(
                  left: 26,
                  right: 26,
                  bottom: 18,
                  child: Center(
                      child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(36),
                          boxShadow: const [
                            BoxShadow(
                                color: Color(0xffe36c0a), offset: Offset(0, 5)),
                            BoxShadow(
                                color: Color(0x33000000),
                                blurRadius: 10,
                                offset: Offset(0, 8))
                          ]),
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(36),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(36),
                          onTap: play,
                          child: Ink(
                            decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Color(0xffffd94b),
                                      Color(0xffff8c0a)
                                    ]),
                                borderRadius: BorderRadius.circular(36),
                                border: Border.all(
                                    color: const Color(0xffffe9a2), width: 2)),
                            child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 14, horizontal: 16),
                                child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.play_arrow_rounded,
                                          color: Colors.white, size: 28),
                                      const SizedBox(width: 8),
                                      Text(
                                          L10n.of(context)!
                                              .playLevel('$selected'),
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 19,
                                              fontWeight: FontWeight.normal,
                                              letterSpacing: 1)),
                                    ])),
                          ),
                        ),
                      ),
                    ),
                  ))),
            ]);
          }),
        ))),
      );
}

class _RoadPainter extends CustomPainter {
  final List<Offset> points;
  _RoadPainter(this.points);
  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xffe2f8e6), Color(0xffb6eee5), Color(0xffddf7ef)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, background);
    const symbols = ['+', '×', '÷', '−', '3', '5', '1', '2'];
    for (int i = 0; i < size.height ~/ 65; i++) {
      final x = ((i * 73 + 19) % 97) / 97 * size.width;
      final y = i * 65.0 + 15;
      final text = TextPainter(
          text: TextSpan(
              text: symbols[i % symbols.length],
              style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 23 + i % 4 * 5.0,
                  fontWeight: FontWeight.normal,
                  color: const Color(0xff65b9a9).withValues(alpha: .20))),
          textDirection: TextDirection.ltr)
        ..layout();
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate((i.isEven ? 1 : -1) * .23);
      text.paint(canvas, Offset.zero);
      canvas.restore();
      text.dispose();
    }
    final road = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      final a = points[i - 1], b = points[i];
      if (a.dx == b.dx) {
        final bend = (a.dx < size.width / 2 ? -1 : 1) * size.width * .13;
        road.cubicTo(a.dx + bend, a.dy, b.dx + bend, b.dy, b.dx, b.dy);
      } else {
        road.lineTo(b.dx, b.dy);
      }
    }
    final roadWidth = min(72.0, size.width * .19);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = roadWidth + 7
      ..color = const Color(0xffce9c60);
    canvas.drawPath(road, paint);
    paint
      ..strokeWidth = roadWidth
      ..color = const Color(0xffefd5a2);
    canvas.drawPath(road, paint);
  }

  @override
  bool shouldRepaint(covariant _RoadPainter oldDelegate) =>
      oldDelegate.points != points;
}
