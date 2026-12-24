import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../l10n/generated/app_localizations.dart';

enum GameArt { quick, crossword, caro, bingo, multiply, divide, maze, snake }

extension GameArtColors on GameArt {
  Color get light => switch (this) {
        GameArt.quick => const Color(0xffffe7ad),
        GameArt.crossword => const Color(0xffc5e5ff),
        GameArt.caro => const Color(0xffffcbdc),
        GameArt.bingo => const Color(0xffbdebd4),
        GameArt.multiply => const Color(0xffded0ff),
        GameArt.divide => const Color(0xffbcece8),
        GameArt.maze => const Color(0xffc9e2ff),
        GameArt.snake => const Color(0xffc9efc9),
      };
  Color get dark => switch (this) {
        GameArt.quick => const Color(0xffe88b21),
        GameArt.crossword => const Color(0xff3485da),
        GameArt.caro => const Color(0xffd45178),
        GameArt.bingo => const Color(0xff249869),
        GameArt.multiply => const Color(0xff8055d5),
        GameArt.divide => const Color(0xff168e91),
        GameArt.maze => const Color(0xff397bc7),
        GameArt.snake => const Color(0xff29875a),
      };
}

/// Original, resolution-independent illustrations shared by the game cards.
class GameArtwork extends StatelessWidget {
  final GameArt art;
  const GameArtwork(this.art, {super.key});
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(17),
        child: Semantics(
            label: L10n.of(context)!.gameIllustration,
            image: true,
            child: CustomPaint(
                painter: _ArtworkPainter(art), child: const SizedBox.expand())),
      );
}

class _ArtworkPainter extends CustomPainter {
  final GameArt art;
  _ArtworkPainter(this.art);
  static const navy = Color(0xff203950);
  static const white = Colors.white;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
        bounds,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color.lerp(art.light, white, .35)!, art.light],
          ).createShader(bounds));
    final scale = math.min(size.width / 160, size.height / 108);
    if (scale <= 0) return;
    canvas.save();
    canvas.translate(
        (size.width - 160 * scale) / 2, (size.height - 108 * scale) / 2);
    canvas.scale(scale);
    final p = Paint()..isAntiAlias = true;
    void oval(Rect r, Color c) {
      p.color = c;
      p.shader = null;
      canvas.drawOval(r, p);
    }

    void box(Rect r, double radius, Color c) {
      p.color = c;
      p.shader = null;
      canvas.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(radius)), p);
    }

    void line(Offset a, Offset b, Color c, double width) {
      p
        ..color = c
        ..shader = null
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(a, b, p);
    }

    void polygon(List<Offset> pts, Color c) {
      final path = Path()..addPolygon(pts, true);
      p
        ..color = c
        ..shader = null;
      canvas.drawPath(path, p);
    }

    void star(double x, double y, double r, Color c) {
      polygon([
        Offset(x, y - r),
        Offset(x + r * .27, y - r * .25),
        Offset(x + r, y),
        Offset(x + r * .27, y + r * .25),
        Offset(x, y + r),
        Offset(x - r * .27, y + r * .25),
        Offset(x - r, y),
        Offset(x - r * .27, y - r * .25)
      ], c);
    }

    void at(double x, double y, double angle, VoidCallback draw) {
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle);
      draw();
      canvas.restore();
    }

    void toyBox(Rect r, double radius, Color top, Color side) {
      box(r.shift(const Offset(0, 4)), radius, side);
      box(r, radius, top);
      box(
          Rect.fromLTWH(
              r.left + radius, r.top + 2, math.max(0, r.width - radius * 2), 2),
          1,
          white.withValues(alpha: .55));
    }

    void glyph(String text, Offset center, double size, Color c) {
      final t = TextPainter(
          text: TextSpan(
              text: text,
              style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: size,
                  height: 1,
                  fontWeight: FontWeight.normal,
                  color: c)),
          textDirection: TextDirection.ltr)
        ..layout();
      t.paint(canvas, center - Offset(t.width / 2, t.height / 2));
      t.dispose();
    }

    // Small accents and a soft grounding shadow give every illustration depth.
    oval(const Rect.fromLTWH(30, 88, 102, 11), art.dark.withValues(alpha: .19));
    star(18, 24, 6, white.withValues(alpha: .85));
    star(142, 35, 5, art.dark.withValues(alpha: .55));
    oval(const Rect.fromLTWH(132, 13, 5, 5), white);
    oval(const Rect.fromLTWH(22, 72, 4, 4), art.dark.withValues(alpha: .5));
    switch (art) {
      case GameArt.maze:
        at(80, 53, -.08, () {
          toyBox(const Rect.fromLTWH(-40, -35, 80, 70), 10, white, art.dark);
          const wall = Color(0xff5595d8);
          for (final (a, b) in [
            (const Offset(-30, -24), const Offset(26, -24)),
            (const Offset(-30, -24), const Offset(-30, 23)),
            (const Offset(-19, -12), const Offset(14, -12)),
            (const Offset(-19, -12), const Offset(-19, 12)),
            (const Offset(-7, 0), const Offset(26, 0)),
            (const Offset(-7, 0), const Offset(-7, 23)),
            (const Offset(14, 12), const Offset(26, 12)),
          ]) {
            line(a, b, wall, 4);
          }
          oval(const Rect.fromLTWH(-25, 15, 10, 10), const Color(0xffffb73e));
          star(25, 22, 7, const Color(0xffe49224));
        });
      case GameArt.snake:
        at(78, 54, -.08, () {
          const green = Color(0xff32a66c);
          line(const Offset(-32, 19), const Offset(-32, -12), green, 14);
          line(const Offset(-32, -12), const Offset(2, -12), green, 14);
          line(const Offset(2, -12), const Offset(2, 19), green, 14);
          line(const Offset(2, 19), const Offset(27, 19), green, 14);
          oval(const Rect.fromLTWH(18, 6, 26, 24), const Color(0xff24885b));
          oval(const Rect.fromLTWH(29, 9, 7, 7), white);
          oval(const Rect.fromLTWH(32, 11, 3, 3), navy);
          oval(const Rect.fromLTWH(17, -31, 17, 17), const Color(0xffffb73e));
          glyph('8', const Offset(25.5, -22.5), 11, navy);
        });
      case GameArt.quick:
        at(77, 54, -.18, () {
          toyBox(const Rect.fromLTWH(-10, -42, 20, 10), 4, art.dark,
              const Color(0xffaa5a16));
          line(const Offset(24, -27), const Offset(32, -34),
              const Color(0xffbd6817), 6);
          oval(const Rect.fromLTWH(-35, -32, 70, 72), const Color(0xffb5661b));
          oval(const Rect.fromLTWH(-35, -36, 70, 70), const Color(0xffffb43e));
          oval(const Rect.fromLTWH(-29, -30, 58, 58), const Color(0xfffff6d9));
          for (int i = 0; i < 12; i++) {
            final a = i * math.pi / 6;
            line(
                Offset(math.sin(a) * 22, -1 - math.cos(a) * 22),
                Offset(math.sin(a) * 25, -1 - math.cos(a) * 25),
                const Color(0xffd89336),
                2);
          }
          polygon([
            const Offset(3, -22),
            const Offset(-13, 2),
            const Offset(-2, 2),
            const Offset(-6, 18),
            const Offset(15, -7),
            const Offset(3, -7)
          ], const Color(0xffee8120));
        });
        star(121, 65, 8, const Color(0xffffa62c));
      case GameArt.crossword:
        at(80, 53, -.10, () {
          const labels = [
            ['2', '+', '3', '=', '5'],
            ['+', '', '', '', '−'],
            ['1', '', '', '', '2'],
            ['=', '', '', '', '='],
            ['3', '+', '0', '=', '3'],
          ];
          for (int row = 0; row < 5; row++) {
            for (int col = 0; col < 5; col++) {
              if (labels[row][col].isEmpty) continue;
              final r =
                  Rect.fromLTWH(-54 + col * 22.5, -42 + row * 17.5, 19, 15);
              final special = row == 0 && col == 2;
              toyBox(r, 5, special ? const Color(0xffffc74d) : white,
                  special ? const Color(0xffd88823) : const Color(0xff86b5e1));
              glyph(labels[row][col], r.center, 11,
                  special ? const Color(0xff88501a) : const Color(0xff28679f));
            }
          }
        });
      case GameArt.caro:
        at(80, 54, .12, () {
          toyBox(const Rect.fromLTWH(-39, -35, 78, 70), 12,
              const Color(0xffffedf3), const Color(0xffbd5174));
          for (int i = 1; i < 3; i++) {
            line(Offset(-36 + i * 24.0, -31), Offset(-36 + i * 24.0, 30),
                const Color(0xffdb96ac), 2);
            line(Offset(-35, -33 + i * 22.0), Offset(35, -33 + i * 22.0),
                const Color(0xffdb96ac), 2);
          }
          void cross(double x, double y) {
            line(Offset(x - 7, y - 7), Offset(x + 7, y + 7),
                const Color(0xffe04d78), 5);
            line(Offset(x - 7, y + 7), Offset(x + 7, y - 7),
                const Color(0xffe04d78), 5);
          }

          cross(-24, -22);
          cross(0, 0);
          cross(24, 22);
          for (final c in [const Offset(24, -22), const Offset(-24, 22)]) {
            p
              ..color = const Color(0xff3d9ed7)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 4;
            canvas.drawCircle(c, 7, p);
            p.style = PaintingStyle.fill;
          }
        });
        star(128, 20, 6, const Color(0xffed6f95));
      case GameArt.bingo:
        at(77, 53, -.10, () {
          toyBox(const Rect.fromLTWH(-37, -34, 74, 68), 11,
              const Color(0xff3cab78), const Color(0xff18734e));
          glyph('BINGO', const Offset(0, -23), 12, white);
          for (int y = 0; y < 3; y++) {
            for (int x = 0; x < 3; x++) {
              final r = Rect.fromLTWH(-29 + x * 20.0, -13 + y * 14.0, 17, 12);
              box(r, 3, (x + y) % 2 == 0 ? const Color(0xffbaf0c9) : white);
              glyph('${y * 3 + x + 1}', r.center, 9, const Color(0xff28664c));
            }
          }
        });
        oval(const Rect.fromLTWH(111, 59, 25, 25), const Color(0xffdf8a1c));
        oval(const Rect.fromLTWH(111, 56, 25, 25), const Color(0xffffbf3c));
        star(123.5, 68, 8, white);
      case GameArt.multiply:
      case GameArt.divide:
        final symbol = art == GameArt.multiply ? '×' : '÷';
        at(57, 50, -.18, () {
          toyBox(const Rect.fromLTWH(-24, -23, 48, 48), 12, white, art.dark);
          glyph(symbol, Offset.zero, 34, art.dark);
        });
        at(104, 59, .15, () {
          toyBox(const Rect.fromLTWH(-24, -23, 48, 48), 12, art.dark,
              Color.lerp(art.dark, navy, .3)!);
          glyph(art == GameArt.multiply ? '3' : '6', Offset.zero, 29, white);
        });
        star(118, 22, 7, art.dark);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ArtworkPainter oldDelegate) =>
      oldDelegate.art != art;
}

class GameCatalogCard extends StatelessWidget {
  final GameArt art;
  final String title, subtitle;
  final VoidCallback onTap;
  const GameCatalogCard(
      {super.key,
      required this.art,
      required this.title,
      required this.subtitle,
      required this.onTap});
  @override
  Widget build(BuildContext context) => Material(
        color: Color.lerp(art.light, Colors.white, .73),
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                      color: art.dark.withValues(alpha: .20), width: 1.2)),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                        child: SizedBox(
                            width: double.infinity, child: GameArtwork(art))),
                    const SizedBox(height: 9),
                    Text(title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Color(0xff193442),
                            fontSize: 17,
                            fontWeight: FontWeight.normal)),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Color(0xff536f7b),
                            fontSize: 12,
                            height: 1.25)),
                  ]),
            )),
      );
}
