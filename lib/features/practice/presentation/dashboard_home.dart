import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../domain/models.dart';

const _ink = Color(0xff193442);
const _muted = Color(0xff536f7b);
const _teal = Color(0xff087e94);
const _line = Color(0xffd5e6e1);

class DashboardHome extends StatelessWidget {
  final String name;
  final int xp, streak, current, sessions, accuracy, minutes;
  final Operation operation;
  final int Function(int) progress;
  final bool lessonDone, dailyDone, gameOpened;
  final ValueChanged<Operation> onOperation;
  final ValueChanged<int> onLearn;
  final VoidCallback onProfile,
      onAll,
      onContinue,
      onDaily,
      onStats,
      onGames,
      onQuick;
  const DashboardHome({
    super.key,
    required this.name,
    required this.xp,
    required this.streak,
    required this.current,
    required this.sessions,
    required this.accuracy,
    required this.minutes,
    required this.operation,
    required this.progress,
    required this.lessonDone,
    required this.dailyDone,
    required this.gameOpened,
    required this.onOperation,
    required this.onLearn,
    required this.onProfile,
    required this.onAll,
    required this.onContinue,
    required this.onDaily,
    required this.onStats,
    required this.onGames,
    required this.onQuick,
  });

  @override
  Widget build(BuildContext context) {
    final tasks = [lessonDone, dailyDone, gameOpened].where((v) => v).length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
      children: [
        Row(
          children: [
            InkWell(
              onTap: onProfile,
              borderRadius: BorderRadius.circular(40),
              child: const CircleAvatar(
                radius: 26,
                backgroundColor: Color(0xffffdf9b),
                child: Icon(
                  Icons.sentiment_very_satisfied_rounded,
                  color: Color(0xff805015),
                  size: 34,
                ),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: InkWell(
                onTap: onProfile,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Xin chào,',
                      style: TextStyle(color: _muted, fontSize: 13),
                    ),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _ink,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
              decoration: _card(Colors.white),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.local_fire_department_rounded,
                        color: Color(0xffdf8240),
                        size: 16,
                      ),
                      Text(
                        ' $streak ngày',
                        style: const TextStyle(
                          color: _ink,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '$xp XP',
                    style: const TextStyle(
                      color: _teal,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        _section('Chọn phép tính'),
        const SizedBox(height: 9),
        Row(
          children: [
            for (final op in [
              Operation.add,
              Operation.subtract,
              Operation.multiply,
              Operation.divide,
            ])
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => onOperation(op),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: _card(op == operation ? _teal : Colors.white),
                      child: Column(
                        children: [
                          Text(
                            op.symbol,
                            style: TextStyle(
                              fontSize: 24,
                              height: 1.1,
                              fontWeight: FontWeight.w900,
                              color: op == operation ? Colors.white : _teal,
                            ),
                          ),
                          Text(
                            op.label,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: op == operation ? Colors.white : _ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 18),
        ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xffffedbc), Color(0xffffd9ae)],
              ),
            ),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'BÀI HỌC GỢI Ý',
                        style: TextStyle(
                          color: Color(0xff895526),
                          fontSize: 10,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Phép ${operation.label.toLowerCase()} $current',
                        style: const TextStyle(
                          color: _ink,
                          fontSize: 23,
                          height: 1.15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Học bảng và luyện 10 câu',
                        style: TextStyle(color: _muted, fontSize: 12),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: _teal,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 9,
                          ),
                        ),
                        onPressed: onContinue,
                        icon: const Icon(Icons.play_arrow_rounded, size: 20),
                        label: const Text('Học ngay'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 5),
                const SizedBox(
                  width: 112,
                  height: 125,
                  child: CustomPaint(painter: _BuddyPainter()),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(child: _section('Hành trình học')),
            TextButton(onPressed: onAll, child: const Text('Tất cả ›')),
          ],
        ),
        const SizedBox(height: 5),
        SizedBox(
          height: 82,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 9,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final n = i + 1, value = progress(n);
              return InkWell(
                onTap: () => onLearn(n),
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  width: 66,
                  decoration: _card(
                    n == current ? const Color(0xffd6f1e9) : Colors.white,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        value == 100
                            ? Icons.check_circle_rounded
                            : Icons.auto_stories_rounded,
                        size: 20,
                        color: n == current ? _teal : _muted,
                      ),
                      Text(
                        '${operation.symbol}$n',
                        style: const TextStyle(
                          color: _ink,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        '$value%',
                        style: const TextStyle(color: _muted, fontSize: 10),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 22),
        _section('Việc nhỏ hôm nay'),
        const SizedBox(height: 9),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: _card(Colors.white),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.flag_rounded, color: Color(0xffe79a42)),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Mục tiêu trong ngày',
                      style: TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    '$tasks/3',
                    style: const TextStyle(
                      color: _teal,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: tasks / 3,
                minHeight: 6,
                borderRadius: BorderRadius.circular(8),
              ),
              _Task(
                Icons.menu_book_rounded,
                'Học một bảng',
                lessonDone,
                onContinue,
              ),
              _Task(Icons.bolt_rounded, 'Thử thách 10 câu', dailyDone, onDaily),
              _Task(
                Icons.sports_esports_rounded,
                'Mở một trò chơi',
                gameOpened,
                onGames,
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(child: _section('Tiến độ của bạn')),
            TextButton(onPressed: onStats, child: const Text('Chi tiết ›')),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: _Stat('$sessions', 'Phiên học', Icons.school_rounded),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _Stat(
                '$accuracy%',
                'Chính xác',
                Icons.track_changes_rounded,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _Stat('${minutes}p', 'Hôm nay', Icons.schedule_rounded),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(child: _section('Chơi cùng toán')),
            TextButton(onPressed: onGames, child: const Text('Trò chơi ›')),
          ],
        ),
        InkWell(
          onTap: onQuick,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: _card(const Color(0xffe7e2fb)),
            child: const Row(
              children: [
                CircleAvatar(
                  backgroundColor: Color(0xffd4c8f7),
                  child: Icon(Icons.bolt_rounded, color: Color(0xff6243aa)),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tính nhanh',
                        style: TextStyle(
                          color: _ink,
                          fontWeight: FontWeight.w900,
                          fontSize: 17,
                        ),
                      ),
                      Text(
                        '30 giây thử sức',
                        style: TextStyle(color: _muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_rounded, color: Color(0xff6243aa)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _section(String text) => Text(
    text,
    style: const TextStyle(
      color: _ink,
      fontSize: 21,
      fontWeight: FontWeight.w900,
    ),
  );
}

BoxDecoration _card(Color color) => BoxDecoration(
  color: color,
  border: Border.all(color: _line),
  borderRadius: BorderRadius.circular(18),
);

class _Task extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool done;
  final VoidCallback onTap;
  const _Task(this.icon, this.text, this.done, this.onTap);
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, color: _teal, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: _ink, fontWeight: FontWeight.w700),
            ),
          ),
          Icon(
            done ? Icons.check_circle_rounded : Icons.chevron_right_rounded,
            color: done ? Colors.green : _muted,
          ),
        ],
      ),
    ),
  );
}

class _Stat extends StatelessWidget {
  final String value, label;
  final IconData icon;
  const _Stat(this.value, this.label, this.icon);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
    decoration: _card(Colors.white),
    child: Column(
      children: [
        Icon(icon, color: _teal, size: 20),
        Text(
          value,
          style: const TextStyle(
            color: _ink,
            fontSize: 20,
            fontWeight: FontWeight.w900,
          ),
        ),
        Text(label, style: const TextStyle(color: _muted, fontSize: 11)),
      ],
    ),
  );
}

// Original vector mascot drawn at a fixed logical size and scaled to fit.
class _BuddyPainter extends CustomPainter {
  const _BuddyPainter();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 112, size.height / 125);
    final p = Paint()..isAntiAlias = true;
    void circle(double x, double y, double r, Color c) {
      p.color = c;
      canvas.drawCircle(Offset(x, y), r, p);
    }

    void rounded(Rect r, double radius, Color c) {
      p.color = c;
      canvas.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(radius)), p);
    }

    circle(55, 111, 36, const Color(0x334b6f62));
    circle(10, 24, 3, const Color(0xffefad43));
    circle(99, 15, 4, const Color(0xfff3a452));
    circle(101, 44, 2.5, const Color(0xffffffff));
    // Arms and shoes.
    rounded(const Rect.fromLTWH(10, 65, 19, 10), 5, const Color(0xff187d80));
    rounded(const Rect.fromLTWH(83, 63, 20, 10), 5, const Color(0xff187d80));
    rounded(const Rect.fromLTWH(29, 95, 20, 13), 6, const Color(0xff29576a));
    rounded(const Rect.fromLTWH(63, 95, 20, 13), 6, const Color(0xff29576a));
    rounded(const Rect.fromLTWH(19, 34, 74, 68), 20, const Color(0xff187d80));
    p.shader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xffa3ead1), Color(0xff45baa6)],
    ).createShader(const Rect.fromLTWH(21, 31, 70, 67));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(21, 31, 70, 67),
        const Radius.circular(19),
      ),
      p,
    );
    p.shader = null;
    circle(37, 65, 4.5, const Color(0xff193442));
    circle(74, 65, 4.5, const Color(0xff193442));
    circle(36, 63.5, 1.4, Colors.white);
    circle(73, 63.5, 1.4, Colors.white);
    circle(30, 73, 4, const Color(0xffffa59c));
    circle(81, 73, 4, const Color(0xffffa59c));
    p.color = const Color(0xff193442);
    p.style = PaintingStyle.stroke;
    p.strokeWidth = 2.6;
    p.strokeCap = StrokeCap.round;
    canvas.drawArc(
      const Rect.fromLTWH(47, 65, 18, 15),
      .15,
      math.pi - .3,
      false,
      p,
    );
    p.style = PaintingStyle.fill;
    // A tilted little cap.
    canvas.save();
    canvas.rotate(-.12);
    rounded(const Rect.fromLTWH(32, 24, 45, 12), 5, const Color(0xfff59e42));
    final cap = Path()
      ..moveTo(22, 24)
      ..lineTo(55, 13)
      ..lineTo(88, 24)
      ..lineTo(55, 35)
      ..close();
    p.color = const Color(0xffffb94f);
    canvas.drawPath(cap, p);
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BuddyPainter oldDelegate) => false;
}
