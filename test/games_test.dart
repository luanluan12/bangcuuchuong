import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:math_sprint/features/practice/presentation/answer_field.dart';
import 'package:math_sprint/features/practice/presentation/crossword_game.dart';
import 'package:math_sprint/features/practice/presentation/caro_game.dart';

void main() {
  test('handwriting templates recognize their own strokes', () {
    for (final entry in DigitRecognizer.templates.entries) {
      final strokes = entry.value
          .map(
            (s) =>
                s.map((p) => Offset(p[0] * 100 + 20, p[1] * 100 + 20)).toList(),
          )
          .toList();
      expect(DigitRecognizer.recognize(strokes), entry.key);
    }
    expect(DigitRecognizer.recognize([]), isNull);
  });

  test('all 50 crossword levels have valid connected equations and tiles', () {
    for (int level = 1; level <= 50; level++) {
      final puzzle = MathCrossword(level);
      expect(puzzle.valid(puzzle.numbers), isTrue, reason: 'Level $level');
      final expected = [for (final i in puzzle.blanks) puzzle.numbers[i]]
        ..sort();
      expect([...puzzle.tiles]..sort(), expected);
    }
  });

  testWidgets('crossword has no auxiliary controls', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MaterialApp(home: CrosswordScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Cấp 1 / 50'), findsOneWidget);
    expect(find.byTooltip('Lộ trình 50 màn'), findsNothing);
    expect(find.text('Gợi ý (3)'), findsNothing);
    expect(find.text('Hoàn tác'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Caro opens a move question', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CaroGame()));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Về giữa'));
    await tester.tap(find.text('Về giữa'));
    await tester.pumpAndSettle();
    final board = find.byWidgetPredicate(
      (w) =>
          w is CustomPaint &&
          w.painter.runtimeType.toString() == '_BoardPainter',
    );
    await tester.tap(board);
    await tester.pumpAndSettle();
    expect(find.text('Đặt X'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('level road selects a level before playing', (tester) async {
    SharedPreferences.setMockInitialValues({'crossword_unlocked': 2});
    await tester.pumpWidget(const MaterialApp(home: CrosswordLevelsScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2'));
    await tester.pumpAndSettle();
    expect(find.text('CHƠI VÒNG 2'), findsOneWidget);
    await tester.tap(find.text('CHƠI VÒNG 2'));
    await tester.pumpAndSettle();
    expect(find.text('Cấp 2 / 50'), findsOneWidget);
  });

  testWidgets('dragging all number tiles checks automatically', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MaterialApp(home: CrosswordScreen()));
    await tester.pumpAndSettle();
    final puzzle = MathCrossword(1);
    final used = <int>{};
    for (final cell in puzzle.blanks) {
      final tile = puzzle.tiles
          .asMap()
          .entries
          .firstWhere(
              (e) => e.value == puzzle.numbers[cell] && !used.contains(e.key))
          .key;
      used.add(tile);
      final source = find.byKey(ValueKey('crossword-tile-$tile'));
      final target = find.byKey(ValueKey(
          'crossword-cell-$cell-${cell % puzzle.count * 2}-${cell ~/ puzzle.count * 2}'));
      final gesture = await tester.startGesture(tester.getCenter(source));
      await gesture.moveTo(tester.getCenter(source) - const Offset(0, 30));
      await tester.pump();
      await gesture.moveTo(tester.getCenter(target));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
    }
    expect(find.text('Xuất sắc! Mọi phép tính đều đúng.'), findsOneWidget);
    expect(find.text('Cấp tiếp theo'), findsOneWidget);
    expect(find.text('Kiểm tra'), findsNothing);
    expect(find.text('Viết số bằng tay'), findsNothing);
  });
}
