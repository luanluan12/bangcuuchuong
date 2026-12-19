import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/di.dart';
import '../../../core/widgets/game_motion.dart';
import '../domain/models.dart';
import 'practice_bloc.dart';
import 'screens.dart' show PracticeScreen, TableScreen;
import 'games_screen.dart' show BingoScreen, CrosswordLevelsScreen;
import 'extra_games.dart';
import 'dashboard_home.dart';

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
  String name = 'Học viên';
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
          name = prefs.getString('profile_name') ?? 'Học viên';
          sound = prefs.getBool('sound') ?? true;
          gameToday = prefs.getString('game_date') == dateKey(DateTime.now());
          error = null;
        });
    } catch (_) {
      if (mounted) setState(() => error = 'Không đọc được dữ liệu.');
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

  Future<void> practice({int? number, bool daily = false}) async {
    final bloc = context.read<PracticeBloc>();
    bloc.add(StartPractice(op, 10, table: number, daily: daily));
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const PracticeScreen()));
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
    final controller = TextEditingController(text: name);
    final value = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Chỉnh sửa hồ sơ'),
        content: TextField(
          controller: controller,
          maxLength: 24,
          decoration: const InputDecoration(labelText: 'Tên hiển thị'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value == null || value.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_name', value);
    if (mounted) setState(() => name = value);
  }

  Widget title(String text, {Widget? trailing}) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w800,
              color: ink,
            ),
          ),
        ),
        if (trailing != null) trailing,
      ],
    ),
  );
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
    name: name,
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
    onQuick: () => game(QuickGame(onStart: () {})),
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
          'Phiên học',
          Icons.emoji_events,
          const Color(0xffe2f3e9),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: _Metric(
          '${total == 0 ? 0 : (correct * 100 / total).round()}%',
          'Đúng',
          Icons.track_changes,
          const Color(0xffede5ff),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: _Metric(
          '${secondsToday ~/ 60}p',
          'Hôm nay',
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
        title('Thống kê'),
        const Text('Tuần này', style: TextStyle(color: muted)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(colors: [blue, Color(0xff41b6ff)]),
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
                    const Text(
                      'Thời gian học',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Hôm nay: ${secondsToday ~/ 60} phút',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Tuần này: ${weekSeconds ~/ 60} phút',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.8,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          children: [
            _Metric(
              '$days/7',
              'Ngày có học',
              Icons.calendar_month,
              const Color(0xffe2effc),
            ),
            _Metric(
              '${total == 0 ? 0 : (correct * 100 / total).round()}%',
              'Tỷ lệ đúng',
              Icons.track_changes,
              const Color(0xffede5ff),
            ),
            _Metric(
              '${history.length}',
              'Phiên hoàn thành',
              Icons.emoji_events,
              const Color(0xffe2f3e9),
            ),
            _Metric(
              '$xp',
              'XP tích lũy',
              Icons.lightbulb,
              const Color(0xffffedd5),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: panel(const Color(0xffe2f3e9)),
          child: Text(
            total == 0
                ? 'Chưa có lượt luyện. Hãy bắt đầu một bài học nhé!'
                : 'Bạn đã trả lời đúng $correct/$total câu. Tiếp tục luyện tập nhé!',
            style: const TextStyle(color: Color(0xff237b4c)),
          ),
        ),
        const SizedBox(height: 20),
        title('Lịch sử luyện tập'),
        if (error != null) Text(error!),
        for (final r in history)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: const Icon(Icons.check_circle_outline, color: blue),
              title: Text('${r.correct}/${r.total} câu đúng'),
              subtitle: Text(
                '${r.date.day}/${r.date.month}/${r.date.year} • ${r.seconds} giây',
              ),
            ),
          ),
      ],
    );
  }

  Widget games() => ListView(
    padding: const EdgeInsets.all(18),
    children: [
      title('Tất cả trò chơi'),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: .83,
        children: [
          _MiniGame(
            'Tính nhanh',
            Icons.bolt,
            const Color(0xffffecd0),
            () => game(QuickGame(onStart: () {})),
            subtitle: 'Đua với thời gian',
          ),
          _MiniGame(
            'Giải Toán Ô Chữ',
            Icons.apps,
            const Color(0xffdceeff),
            () => game(const CrosswordLevelsScreen()),
            subtitle: 'Điền số theo hàng và cột',
          ),
          _MiniGame(
            'Cờ Caro',
            Icons.tag,
            const Color(0xffffe0e9),
            () => game(const CaroGame()),
            subtitle: 'Tính đúng để đánh dấu',
          ),
          _MiniGame(
            'Bingo',
            Icons.grid_view,
            const Color(0xffdef4e7),
            () => game(const BingoScreen()),
            subtitle: 'Tìm kết quả trên bảng',
          ),
          _MiniGame(
            'Thiếu số nhân',
            Icons.close,
            const Color(0xffe8e0ff),
            () => game(const MissingGame(divide: false)),
            subtitle: 'Tìm thừa số còn thiếu',
          ),
          _MiniGame(
            'Thiếu số chia',
            Icons.calculate,
            const Color(0xffd9f2ef),
            () => game(const MissingGame(divide: true)),
            subtitle: 'Tìm số chia còn thiếu',
          ),
        ],
      ),
    ],
  );
  Widget settings() => ListView(
    padding: const EdgeInsets.all(18),
    children: [
      title('Cài đặt'),
      Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: const CircleAvatar(
            backgroundColor: Color(0xffdceeff),
            child: Icon(Icons.face, color: blue),
          ),
          title: Text(
            name,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: const Text('Nhấn để chỉnh sửa hồ sơ'),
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
          secondary: const Icon(Icons.volume_up, color: blue),
          title: const Text('Âm thanh'),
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
        child: const ListTile(
          leading: Icon(Icons.language, color: blue),
          title: Text('Ngôn ngữ'),
          subtitle: Text('Tiếng Việt'),
        ),
      ),
      const SizedBox(height: 14),
      Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: const ListTile(
          leading: Icon(Icons.info_outline, color: blue),
          title: Text('Math Sprint'),
          subtitle: Text('Phiên bản 1.0'),
        ),
      ),
    ],
  );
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
        child: Row(
          children: [
            for (final entry in [
              (Icons.home, 'Trang chủ'),
              (Icons.sports_esports, 'Trò chơi'),
              (Icons.bar_chart, 'Thống kê'),
              (Icons.settings, 'Cài đặt'),
            ].indexed)
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => tab = entry.$1),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        entry.$2.$1,
                        color: tab == entry.$1 ? blue : Colors.grey,
                        size: 25,
                      ),
                      Text(
                        entry.$2.$2,
                        style: TextStyle(
                          fontSize: 12,
                          color: tab == entry.$1 ? blue : Colors.grey.shade700,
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
    decoration: panel(color),
    child: Row(
      children: [
        Icon(icon, color: blue, size: 20),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: ink,
                  fontSize: 19,
                ),
              ),
              Text(label, style: const TextStyle(color: muted, fontSize: 11)),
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
  const _MiniGame(
    this.name,
    this.icon,
    this.color,
    this.onTap, {
    this.subtitle = 'Vừa học vừa chơi',
  });
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(22),
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: panel(color),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white38,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(icon, color: blue, size: 34),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            name,
            style: const TextStyle(
              color: ink,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: muted, fontSize: 12),
          ),
        ],
      ),
    ),
  );
}

class RoadmapScreen extends StatelessWidget {
  final Operation operation;
  final int Function(int) progress;
  final int current;
  final Future<void> Function(int) onPractice, onLearn;
  const RoadmapScreen({
    super.key,
    required this.operation,
    required this.progress,
    required this.current,
    required this.onPractice,
    required this.onLearn,
  });
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: bg,
    appBar: AppBar(
      leading: const BounceBackButton(),
      backgroundColor: bg,
      title: Text('Phép tính ${operation.label.toLowerCase()}'),
    ),
    body: ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
      itemCount: 9,
      itemBuilder: (context, index) {
        final n = index + 1;
        final actions = Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _RoadAction(Icons.school, blue, 'Học', () => onLearn(n)),
            _RoadAction(
              Icons.fact_check,
              Colors.orange,
              'Kiểm tra',
              () => onPractice(n),
            ),
            _RoadAction(
              Icons.rocket_launch,
              Colors.red,
              'Luyện',
              () => onPractice(n),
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
                    color: i.isEven ? const Color(0xfff4f4f7) : Colors.white,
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
                'Phép tính ${operation.label.toLowerCase()} $n',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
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
              child: const SizedBox(
                height: 52,
                child: Center(
                  child: Text(
                    'Tiếp tục học',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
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
