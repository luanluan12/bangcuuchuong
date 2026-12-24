import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/widgets/common_app_bar.dart';
import '../../../core/di.dart';
import '../../../core/locale_controller.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/models.dart';
import 'practice_bloc.dart';
import 'screens.dart' show PracticeScreen, TableScreen;
import 'games_screen.dart' show BingoScreen, CrosswordLevelsScreen;
import 'extra_games.dart';
import 'dashboard_home.dart';
import 'game_artwork.dart';
import 'arcade_games.dart';
import 'profile_edit_dialog.dart';
import '../../account/firebase_settings.dart';

const ink = Color(0xff193442);
const blue = Color(0xff087e94);
const bg = Color(0xfff2f7f6);
const muted = Color(0xff536f7b);

BoxDecoration panel(Color color, {Color? border, double radius = 22}) =>
    BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: border ?? const Color(0xffe3e7ee)),
    );

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});
  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  int tab = 0;
  Operation op = Operation.multiply;
  List<SessionResult> history = [];
  String name = '';
  bool sound = true;
  bool gameToday = false;
  bool expanded = true;
  String? error;
  @override
  void initState() {
    super.initState();
    load();
  }

  bool today(DateTime d) {
    final n = DateTime.now();
    return d.year == n.year && d.month == n.month && d.day == n.day;
  }

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final h = await sl<ProgressRepository>().load();
      if (mounted)
        setState(() {
          history = h;
          name = prefs.getString('profile_name') ?? '';
          sound = prefs.getBool('sound') ?? true;
          gameToday = prefs.getString('game_date') == dateKey(DateTime.now());
          error = null;
        });
    } catch (_) {
      if (mounted) setState(() => error = 'dashboard_load_failed');
    }
  }

  String dateKey(DateTime d) => '${d.year}-${d.month}-${d.day}';
  int get xp => history.fold(0, (v, r) => v + r.correct * 2);
  int get streak {
    final days = history
        .map((r) => DateTime(r.date.year, r.date.month, r.date.day))
        .toSet();
    final n = DateTime.now();
    var d = DateTime(n.year, n.month, n.day);
    if (!days.contains(d)) d = DateTime(d.year, d.month, d.day - 1);
    int count = 0;
    while (days.contains(d)) {
      count++;
      d = DateTime(d.year, d.month, d.day - 1);
    }
    return count;
  }

  int progress(Operation operation, int n) {
    final sessions = history.where(
      (r) => r.table == n && r.operation == operation.name,
    );
    if (sessions.isEmpty) return 0;
    return (sessions.map((r) => r.correct * 100 ~/ r.total).reduce(math.max))
        .clamp(0, 100);
  }

  int get current {
    for (int i = 1; i <= 9; i++) {
      if (progress(op, i) < 100) return i;
    }
    return 9;
  }

  Future<void> practice(
      {int? number, bool daily = false, bool assessment = false}) async {
    final bloc = context.read<PracticeBloc>();
    bloc.add(StartPractice(op, 10,
        table: number, daily: daily, assessment: assessment));
    await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => PracticeScreen(assessment: assessment)));
    if (!mounted) return;
    bloc.add(ExitPractice());
    await load();
  }

  Future<void> tables() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RoadmapScreen(
          operation: op,
          progress: (n) => progress(op, n),
          current: current,
          onPractice: (n) async {
            Navigator.of(context).pop();
            await practice(number: n);
          },
          onTest: (n) async {
            Navigator.of(context).pop();
            await practice(number: n, assessment: true);
          },
          onLearn: (n) async {
            await Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => TableScreen(
                  number: n,
                  operation: op,
                  onPractice: () async {
                    Navigator.of(context).pop();
                    Navigator.of(context).pop();
                    await practice(number: n);
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> game(Widget screen) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('game_date', dateKey(DateTime.now()));
    if (!mounted) return;
    setState(() => gameToday = true);
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  Future<void> editName() async {
    final value = await showProfileEditDialog(
        context, name.isEmpty ? L10n.of(context)!.learner : name);
    if (value == null || value.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_name', value);
    if (mounted) setState(() => name = value);
  }

  Widget title(String text, {Widget? trailing}) {
    final l10n = L10n.of(context)!;
    final intro = text == l10n.allGames
        ? (
            Icons.sports_esports_rounded,
            l10n.chooseGameHint,
            const Color(0xffe7e1fa)
          )
        : text == l10n.statistics
            ? (
                Icons.bar_chart_rounded,
                l10n.statisticsSubtitle,
                const Color(0xffdff2ed)
              )
            : text == l10n.settings
                ? (
                    Icons.settings_rounded,
                    l10n.settingsSubtitle,
                    const Color(0xffffe9c9)
                  )
                : null;
    if (intro != null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.white, intro.$3],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xffd5e6e1)),
          ),
          child: Row(children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                  color: intro.$3, borderRadius: BorderRadius.circular(16)),
              child: Icon(intro.$1, color: blue, size: 25),
            ),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(text, style: const TextStyle(fontSize: 23, color: ink)),
                const SizedBox(height: 3),
                Text(intro.$2,
                    style: const TextStyle(fontSize: 13, color: muted)),
              ],
            )),
          ]),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.normal,
                color: ink,
              ),
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  Future<void> learn(int number) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TableScreen(
          number: number,
          operation: op,
          onPractice: () async {
            Navigator.of(context).pop();
            await practice(number: number);
          },
        ),
      ),
    );
  }

  Widget home() => DashboardHome(
        name: name.isEmpty ? L10n.of(context)!.learner : name,
        xp: xp,
        streak: streak,
        current: current,
        sessions: history.length,
        accuracy: total == 0 ? 0 : (correct * 100 / total).round(),
        minutes: secondsToday ~/ 60,
        operation: op,
        progress: (n) => progress(op, n),
        lessonDone: history.any((r) => today(r.date) && r.table != null),
        dailyDone: history.any((r) => today(r.date) && r.daily),
        gameOpened: gameToday,
        onOperation: (value) => setState(() => op = value),
        onLearn: learn,
        onProfile: editName,
        onAll: tables,
        onContinue: () => learn(current),
        onDaily: () => practice(daily: true),
        onStats: () => setState(() => tab = 2),
        onGames: () => setState(() => tab = 1),
        onCrossword: () => game(const CrosswordLevelsScreen()),
      );

  int get total => history.fold(0, (v, r) => v + r.total);
  int get correct => history.fold(0, (v, r) => v + r.correct);
  int get secondsToday =>
      history.where((r) => today(r.date)).fold(0, (v, r) => v + r.seconds);
  Widget statsRow() => Row(
        children: [
          Expanded(
            child: _Metric(
              '${history.length}',
              L10n.of(context)!.sessionCount,
              Icons.emoji_events,
              const Color(0xffe2f3e9),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _Metric(
              '${total == 0 ? 0 : (correct * 100 / total).round()}%',
              L10n.of(context)!.accuracy,
              Icons.track_changes,
              const Color(0xffede5ff),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _Metric(
              '${secondsToday ~/ 60}${L10n.of(context)!.minutesShort}',
              L10n.of(context)!.today,
              Icons.schedule,
              const Color(0xffffedd5),
            ),
          ),
        ],
      );
  Widget statistics() {
    final n = DateTime.now();
    final weekStart = DateTime(
      n.year,
      n.month,
      n.day,
    ).subtract(Duration(days: n.weekday - 1));
    final week = history.where((r) => !r.date.isBefore(weekStart)).toList();
    final weekSeconds = week.fold<int>(0, (v, r) => v + r.seconds);
    final days = week.map((r) => dateKey(r.date)).toSet().length;
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        title(L10n.of(context)!.statistics),
        Text(L10n.of(context)!.thisWeek, style: TextStyle(color: muted)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              colors: [Color(0xff087e94), Color(0xff299e9a)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 25,
                backgroundColor: Color(0x44ffffff),
                child: Icon(Icons.schedule, color: Colors.white),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      L10n.of(context)!.learningTime,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                    Text(
                      L10n.of(context)!.timeSpentToday('${secondsToday ~/ 60}'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                    Text(
                      L10n.of(context)!.timeSpentWeek('${weekSeconds ~/ 60}'),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
            builder: (context, constraints) => GridView.count(
                  crossAxisCount: constraints.maxWidth >= 760 ? 4 : 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisExtent: MediaQuery.textScalerOf(context)
                      .scale(constraints.maxWidth < 450 ? 120 : 90),
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  children: [
                    _Metric(
                      '$days/7',
                      L10n.of(context)!.learningDays,
                      Icons.calendar_month,
                      const Color(0xffe2effc),
                    ),
                    _Metric(
                      '${total == 0 ? 0 : (correct * 100 / total).round()}%',
                      L10n.of(context)!.accuracy,
                      Icons.track_changes,
                      const Color(0xffede5ff),
                    ),
                    _Metric(
                      '${history.length}',
                      L10n.of(context)!.completedSessions,
                      Icons.emoji_events,
                      const Color(0xffe2f3e9),
                    ),
                    _Metric(
                      '$xp',
                      L10n.of(context)!.totalXp,
                      Icons.lightbulb,
                      const Color(0xffffedd5),
                    ),
                  ],
                )),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: panel(const Color(0xffe2f3e9)),
          child: Text(
            total == 0
                ? L10n.of(context)!.noPracticeYet
                : L10n.of(context)!.practiceSummary('$correct', '$total'),
            style: const TextStyle(color: Color(0xff237b4c)),
          ),
        ),
        const SizedBox(height: 20),
        title(L10n.of(context)!.practiceHistory),
        if (history.isEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: panel(Colors.white, border: const Color(0xffd5e6e1)),
            child: Row(children: [
              _SettingsIcon(Icons.history_rounded, Color(0xffdff2ed)),
              SizedBox(width: 12),
              Expanded(
                  child: Text(L10n.of(context)!.practiceHistoryEmpty,
                      style: TextStyle(color: muted, fontSize: 14))),
            ]),
          ),
        if (error != null)
          Text(error == 'dashboard_load_failed'
              ? L10n.of(context)!.dashboardLoadFailed
              : error!),
        for (final r in history)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: const Icon(Icons.check_circle_outline, color: blue),
              title: Text(L10n.of(context)!
                  .historyCorrectCount('${r.correct}', '${r.total}')),
              subtitle: Text(L10n.of(context)!.historyDateDuration(
                MaterialLocalizations.of(context).formatCompactDate(r.date),
                '${r.seconds}',
              )),
            ),
          ),
      ],
    );
  }

  Widget games() => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          title(L10n.of(context)!.allGames),
          LayoutBuilder(
              builder: (context, constraints) => GridView.count(
                    crossAxisCount: constraints.maxWidth >= 900
                        ? 4
                        : constraints.maxWidth >= 600
                            ? 3
                            : 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: .74,
                    children: [
                      _MiniGame(
                        L10n.of(context)!.quickMath,
                        Icons.bolt,
                        const Color(0xffffecd0),
                        () => game(QuickGame(onStart: () {})),
                        subtitle: L10n.of(context)!.quickRace,
                      ),
                      _MiniGame(
                        L10n.of(context)!.mathCrossword,
                        Icons.apps,
                        const Color(0xffdceeff),
                        () => game(const CrosswordLevelsScreen()),
                        art: GameArt.crossword,
                        subtitle: L10n.of(context)!.crosswordDescription,
                      ),
                      _MiniGame(
                        L10n.of(context)!.gomoku,
                        Icons.tag,
                        const Color(0xffffe0e9),
                        () => game(const CaroGame()),
                        art: GameArt.caro,
                        subtitle: L10n.of(context)!.gomokuDescription,
                      ),
                      _MiniGame(
                        L10n.of(context)!.bingo,
                        Icons.grid_view,
                        const Color(0xffdef4e7),
                        () => game(const BingoScreen()),
                        art: GameArt.bingo,
                        subtitle: L10n.of(context)!.bingoDescription,
                      ),
                      _MiniGame(
                        L10n.of(context)!.mathMaze,
                        Icons.route_rounded,
                        const Color(0xffdceeff),
                        () => game(const MazeGame()),
                        art: GameArt.maze,
                        subtitle: L10n.of(context)!.mazeDescription,
                      ),
                      _MiniGame(
                        L10n.of(context)!.answerSnake,
                        Icons.route_rounded,
                        const Color(0xffdef4e7),
                        () => game(const SnakeAnswerGame()),
                        art: GameArt.snake,
                        subtitle: L10n.of(context)!.snakeDescription,
                      ),
                    ],
                  )),
        ],
      );
  Widget settings() => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          title(L10n.of(context)!.settings),
          const FirebaseSettings(),
          const SizedBox(height: 14),
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading:
                  const _SettingsIcon(Icons.face_rounded, Color(0xffffe9c9)),
              title: Text(
                name.isEmpty ? L10n.of(context)!.learner : name,
                style: const TextStyle(fontWeight: FontWeight.normal),
              ),
              subtitle: Text(L10n.of(context)!.editProfileHint),
              trailing: const Icon(Icons.edit, color: muted),
              onTap: editName,
            ),
          ),
          const SizedBox(height: 14),
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            clipBehavior: Clip.antiAlias,
            child: SwitchListTile(
              secondary: const _SettingsIcon(
                  Icons.volume_up_rounded, Color(0xffdff2ed)),
              title: Text(L10n.of(context)!.sound),
              value: sound,
              onChanged: (v) async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setBool('sound', v);
                if (mounted) setState(() => sound = v);
              },
            ),
          ),
          const SizedBox(height: 14),
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: _SettingsIcon(Icons.language_rounded, Color(0xffe7e1fa)),
              title: Text(L10n.of(context)!.language),
              subtitle: Text(_localeLabel(context)),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _chooseLanguage(context),
            ),
          ),
          const SizedBox(height: 14),
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading:
                  _SettingsIcon(Icons.info_outline_rounded, Color(0xffe0eefb)),
              title: Text('Math Sprint'),
              subtitle: Text(L10n.of(context)!.version),
            ),
          ),
        ],
      );

  String _localeLabel(BuildContext context) {
    final l10n = L10n.of(context)!;
    switch (LocaleController.instance.locale.languageCode) {
      case 'en':
        return l10n.languageEnglish;
      case 'ja':
        return l10n.languageJapanese;
      case 'zh':
        return l10n.languageChinese;
      default:
        return l10n.languageVietnamese;
    }
  }

  Future<void> _chooseLanguage(BuildContext context) async {
    final l10n = L10n.of(context)!;
    final labels = <String, String>{
      'vi': l10n.languageVietnamese,
      'en': l10n.languageEnglish,
      'ja': l10n.languageJapanese,
      'zh': l10n.languageChinese,
    };
    final selected = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(l10n.chooseLanguage),
        children: [
          for (final entry in labels.entries)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, entry.key),
              child: Row(children: [
                Expanded(child: Text(entry.value)),
                if (LocaleController.instance.locale.languageCode == entry.key)
                  const Icon(Icons.check_rounded, color: blue),
              ]),
            ),
        ],
      ),
    );
    if (selected != null) {
      await LocaleController.instance.setLocale(Locale(selected));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: bg,
        body: SafeArea(
          child: IndexedStack(
            index: tab,
            children: [home(), games(), statistics(), settings()],
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Row(
                  children: [
                    for (final entry in [
                      (Icons.home, L10n.of(context)!.home),
                      (Icons.sports_esports, L10n.of(context)!.games),
                      (Icons.bar_chart, L10n.of(context)!.statistics),
                      (Icons.settings, L10n.of(context)!.settings),
                    ].indexed)
                      Expanded(
                        child: InkWell(
                          onTap: () => setState(() => tab = entry.$1),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                width: 48,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: tab == entry.$1
                                      ? const Color(0xffdff2ed)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  entry.$2.$1,
                                  color: tab == entry.$1 ? blue : Colors.grey,
                                  size: 23,
                                ),
                              ),
                              Text(
                                entry.$2.$2,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: tab == entry.$1
                                      ? blue
                                      : Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class _SettingsIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _SettingsIcon(this.icon, this.color);
  @override
  Widget build(BuildContext context) => Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
            color: color, borderRadius: BorderRadius.circular(15)),
        child: Icon(icon, color: blue, size: 23),
      );
}

class _Metric extends StatelessWidget {
  final String value, label;
  final IconData icon;
  final Color color;
  const _Metric(this.value, this.label, this.icon, this.color);
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(10),
        decoration: panel(Colors.white, border: const Color(0xffd5e6e1)),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                  color: color, borderRadius: BorderRadius.circular(11)),
              child: Icon(icon, color: blue, size: 20),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontWeight: FontWeight.normal,
                      color: ink,
                      fontSize: 19,
                    ),
                  ),
                  Text(label,
                      style: const TextStyle(color: muted, fontSize: 11)),
                ],
              ),
            ),
          ],
        ),
      );
}

class _MiniGame extends StatelessWidget {
  final String name, subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final GameArt art;
  const _MiniGame(
    this.name,
    this.icon,
    this.color,
    this.onTap, {
    this.art = GameArt.quick,
    required this.subtitle,
  });
  @override
  Widget build(BuildContext context) => GameCatalogCard(
        art: art,
        title: name,
        subtitle: subtitle,
        onTap: onTap,
      );
}

class RoadmapScreen extends StatelessWidget {
  final Operation operation;
  final int Function(int) progress;
  final int current;
  final Future<void> Function(int) onPractice, onLearn, onTest;
  const RoadmapScreen({
    super.key,
    required this.operation,
    required this.progress,
    required this.current,
    required this.onPractice,
    required this.onLearn,
    required this.onTest,
  });
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: bg,
        appBar: const CommonAppBar(),
        body: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
          itemCount: 9,
          itemBuilder: (context, index) {
            final n = index + 1;
            final l10n = L10n.of(context)!;
            final operationName = switch (operation) {
              Operation.add => l10n.addition,
              Operation.subtract => l10n.subtraction,
              Operation.multiply => l10n.multiplication,
              Operation.divide => l10n.division,
            };
            final actions = Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _RoadAction(
                    Icons.school, blue, l10n.learnAction, () => onLearn(n)),
                _RoadAction(
                  Icons.fact_check,
                  Colors.orange,
                  l10n.assessmentAction,
                  () => onTest(n),
                ),
              ],
            );
            final rows = Expanded(
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: panel(Colors.white),
                child: Column(
                  children: [
                    for (int i = 1; i <= 10; i++)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        color:
                            i.isEven ? const Color(0xfff4f4f7) : Colors.white,
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _equation(n, i),
                              style: const TextStyle(fontSize: 17, color: ink),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
            return Container(
              margin: const EdgeInsets.only(bottom: 18),
              padding: const EdgeInsets.all(16),
              decoration: panel(
                const Color(0xffe6f1ee),
                border: const Color(0xffd2e5df),
                radius: 24,
              ),
              child: Column(
                children: [
                  Text(
                    l10n.operationTableTitle(operationName, '$n'),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.normal,
                      color: muted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (index.isOdd) ...[actions, const SizedBox(width: 12)],
                      rows,
                      if (index.isEven) ...[const SizedBox(width: 12), actions],
                    ],
                  ),
                  Text('${progress(n)}%', style: const TextStyle(color: muted)),
                ],
              ),
            );
          },
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(30),
              clipBehavior: Clip.antiAlias,
              child: Ink(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  gradient: const LinearGradient(
                    colors: [Color(0xff176b83), Color(0xff159e96)],
                  ),
                ),
                child: InkWell(
                  onTap: () => onPractice(current),
                  child: SizedBox(
                    height: 52,
                    child: Center(
                      child: Text(
                        L10n.of(context)!.continueLearning,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
  String _equation(int n, int i) => switch (operation) {
        Operation.multiply => '$n × $i = ${n * i}',
        Operation.add => '$n + $i = ${n + i}',
        Operation.subtract => '${n + i} − $n = $i',
        Operation.divide => '${n * i} ÷ $n = $i',
      };
}

class _RoadAction extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;
  const _RoadAction(this.icon, this.color, this.label, this.onTap);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: IconButton(
          tooltip: label,
          onPressed: onTap,
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: color,
            side: BorderSide(color: color, width: 2),
          ),
          icon: Icon(icon),
        ),
      );
}
