import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../domain/models.dart';
import 'game_artwork.dart';

const _ink = Color(0xff193442);
const _muted = Color(0xff536f7b);
const _teal = Color(0xff087e94);
const _line = Color(0xffd5e6e1);

class _HomeGreeting extends StatelessWidget {
  final String name;
  final int xp, streak;
  final VoidCallback onProfile;
  const _HomeGreeting({
    required this.name,
    required this.xp,
    required this.streak,
    required this.onProfile,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xffffffff), Color(0xfff0faf7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: _line),
          boxShadow: const [
            BoxShadow(
                color: Color(0x10265348), blurRadius: 14, offset: Offset(0, 5)),
          ],
        ),
        child: LayoutBuilder(builder: (context, constraints) {
          final stacked = constraints.maxWidth <
              300 * MediaQuery.textScalerOf(context).scale(1);
          final profile = InkWell(
            onTap: onProfile,
            borderRadius: BorderRadius.circular(18),
            child: Row(children: [
              Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                      colors: [Color(0xffffe9b7), Color(0xffffcf75)]),
                ),
                child: const Icon(Icons.sentiment_very_satisfied_rounded,
                    color: Color(0xff805015), size: 30),
              ),
              const SizedBox(width: 10),
              Expanded(
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(L10n.of(context)!.hello,
                      style: TextStyle(color: _muted, fontSize: 13)),
                  Text(name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: _ink,
                          fontSize: 21,
                          fontWeight: FontWeight.normal)),
                ],
              )),
            ]),
          );
          final stats = Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xffeaf6f3),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.local_fire_department_rounded,
                    color: Color(0xffce7130), size: 16),
                const SizedBox(width: 3),
                Text('${streak} ${L10n.of(context)!.timeUnitDay}',
                    style: const TextStyle(
                        color: _ink,
                        fontSize: 12,
                        fontWeight: FontWeight.normal)),
              ]),
              Container(
                width: 1,
                height: 18,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                color: const Color(0xffc9e2db),
              ),
              Text('$xp XP',
                  style: const TextStyle(
                      color: _teal,
                      fontSize: 15,
                      fontWeight: FontWeight.normal)),
            ]),
          );
          if (stacked) {
            return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  profile,
                  const SizedBox(height: 10),
                  Align(alignment: Alignment.centerLeft, child: stats),
                ]);
          }
          return Row(children: [
            Expanded(child: profile),
            const SizedBox(width: 12),
            stats,
          ]);
        }),
      );
}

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
      onCrossword;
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
    required this.onCrossword,
  });

  @override
  Widget build(BuildContext context) {
    final tasks = [lessonDone, dailyDone, gameOpened].where((v) => v).length;
    final sections = <Widget>[
      _HomeGreeting(name: name, xp: xp, streak: streak, onProfile: onProfile),
      const SizedBox(height: 24),
      _section(L10n.of(context)!.chooseOperation),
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
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      color: op == operation ? _teal : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border:
                          Border.all(color: op == operation ? _teal : _line),
                      boxShadow: [
                        if (op == operation)
                          const BoxShadow(
                              color: Color(0x33087e94),
                              blurRadius: 10,
                              offset: Offset(0, 4)),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          op.symbol,
                          style: TextStyle(
                            fontSize: 24,
                            height: 1.1,
                            fontWeight: FontWeight.normal,
                            color: op == operation ? Colors.white : _teal,
                          ),
                        ),
                        Text(
                          switch (op) {
                            Operation.add => L10n.of(context)!.addition,
                            Operation.subtract => L10n.of(context)!.subtraction,
                            Operation.multiply =>
                              L10n.of(context)!.multiplication,
                            Operation.divide => L10n.of(context)!.division,
                          },
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.normal,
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
              colors: [Color(0xffffedc1), Color(0xffffd5a7)],
            ),
          ),
          child: CustomPaint(
              painter: const _LessonDecor(),
              child: Padding(
                padding: EdgeInsets.all(
                    MediaQuery.sizeOf(context).width < 370 ? 14 : 18),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.auto_awesome_rounded,
                                  size: 13, color: Color(0xff895526)),
                              SizedBox(width: 5),
                              Text(L10n.of(context)!.suggestedLesson,
                                  style: TextStyle(
                                    color: Color(0xff895526),
                                    fontSize: 12,
                                    fontWeight: FontWeight.normal,
                                  )),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(
                            L10n.of(context)!.operationTableTitle(
                              switch (operation) {
                                Operation.add => L10n.of(context)!.addition,
                                Operation.subtract =>
                                  L10n.of(context)!.subtraction,
                                Operation.multiply =>
                                  L10n.of(context)!.multiplication,
                                Operation.divide => L10n.of(context)!.division,
                              },
                              '$current',
                            ),
                            style: const TextStyle(
                              color: _ink,
                              fontSize: 23,
                              height: 1.15,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            L10n.of(context)!.tablePracticeTen,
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
                            icon:
                                const Icon(Icons.play_arrow_rounded, size: 20),
                            label: Text(L10n.of(context)!.learnNow),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 5),
                    SizedBox(
                      width: MediaQuery.sizeOf(context).width < 370 ? 52 : 112,
                      height: MediaQuery.sizeOf(context).width < 370 ? 90 : 125,
                      child: const CustomPaint(painter: _BuddyPainter()),
                    ),
                  ],
                ),
              )),
        ),
      ),
      const SizedBox(height: 24),
      Row(
        children: [
          Expanded(child: _section(L10n.of(context)!.learningPath)),
          TextButton(onPressed: onAll, child: Text(L10n.of(context)!.seeAll)),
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
                decoration: BoxDecoration(
                  color: n == current ? const Color(0xffd6f1e9) : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: n == current ? _teal : _line),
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
                        fontWeight: FontWeight.normal,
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
      const SizedBox(height: 24),
      KeyedSubtree(
          key: const ValueKey('daily-section'),
          child: _section(L10n.of(context)!.dailyTasks)),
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
                Expanded(
                  child: Text(
                    L10n.of(context)!.dailyGoal,
                    style: TextStyle(
                      color: _ink,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ),
                Text(
                  '$tasks/3',
                  style: const TextStyle(
                    color: _teal,
                    fontWeight: FontWeight.normal,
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
              L10n.of(context)!.learnTableTask,
              lessonDone,
              onContinue,
            ),
            _Task(Icons.bolt_rounded, L10n.of(context)!.challengeTenTask,
                dailyDone, onDaily),
            _Task(
              Icons.sports_esports_rounded,
              L10n.of(context)!.openGameTask,
              gameOpened,
              onGames,
            ),
          ],
        ),
      ),
      const SizedBox(height: 22),
      Row(
        children: [
          Expanded(child: _section(L10n.of(context)!.yourProgress)),
          TextButton(onPressed: onStats, child: Text(L10n.of(context)!.seeAll)),
        ],
      ),
      Row(
        children: [
          Expanded(
            child: _Stat('$sessions', L10n.of(context)!.sessionCount,
                Icons.school_rounded),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _Stat(
              '$accuracy%',
              L10n.of(context)!.accuracy,
              Icons.track_changes_rounded,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _Stat(
                '${minutes}p', L10n.of(context)!.today, Icons.schedule_rounded),
          ),
        ],
      ),
      const SizedBox(height: 22),
      Row(
        children: [
          Expanded(child: _section(L10n.of(context)!.playMath)),
          TextButton(
              onPressed: onGames, child: Text(L10n.of(context)!.gamesLink)),
        ],
      ),
      InkWell(
        onTap: onCrossword,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: _card(const Color(0xffe7e2fb)),
          child: Row(
            children: [
              SizedBox(
                  width: 76, height: 60, child: GameArtwork(GameArt.crossword)),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      L10n.of(context)!.mathCrossword,
                      style: TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.normal,
                        fontSize: 17,
                      ),
                    ),
                    Text(
                      L10n.of(context)!.crosswordDescription,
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
    ];
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth < 700 ||
          MediaQuery.textScalerOf(context).scale(1) > 1.3) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
          children: sections,
        );
      }
      final split = sections.indexWhere(
          (widget) => widget.key == const ValueKey('daily-section'));
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          sections.first,
          const SizedBox(height: 24),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
                child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: sections.sublist(2, split),
            )),
            const SizedBox(width: 24),
            Expanded(
                child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: sections.sublist(split),
            )),
          ]),
        ]),
      );
    });
  }

  Widget _section(String text) => Text(
        text,
        style: const TextStyle(
          color: _ink,
          fontSize: 21,
          fontWeight: FontWeight.normal,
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
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: const Color(0xffe7f4f1),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: _teal, size: 19),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(
                      color: _ink, fontWeight: FontWeight.normal),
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
                fontWeight: FontWeight.normal,
              ),
            ),
            Text(label, style: const TextStyle(color: _muted, fontSize: 11)),
          ],
        ),
      );
}

class _LessonDecor extends CustomPainter {
  const _LessonDecor();
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = const Color(0x33ffffff);
    canvas.drawCircle(Offset(size.width * .95, size.height * .08), 36, p);
    canvas.drawCircle(Offset(size.width * .78, size.height * 1.04), 30, p);
    p.color = const Color(0x22d78938);
    canvas.drawCircle(Offset(size.width * .69, size.height * .17), 4, p);
    canvas.drawCircle(Offset(size.width * .93, size.height * .86), 5, p);
  }

  @override
  bool shouldRepaint(covariant _LessonDecor oldDelegate) => false;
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
