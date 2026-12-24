import 'package:flutter/material.dart';
import 'dart:math';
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

  test('a level generates different valid equations on each visit', () {
    final random = Random(42);
    final first = MathCrossword(1, random: random);
    final second = MathCrossword(1, random: random);
    expect(second.numbers, isNot(first.numbers));
    expect(first.valid(first.numbers), isTrue);
    expect(second.valid(second.numbers), isTrue);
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

  testWidgets('Caro offers two modes and places marks without math',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CaroGame()));
    await tester.pumpAndSettle();
    expect(find.text('Đấu máy'), findsOneWidget);
    await tester.tap(find.text('Hai người chơi'));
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
    expect(find.text('Lượt người chơi O'), findsOneWidget);
    expect(find.text('Đặt X'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Caro computer replies automatically', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CaroGame()));
    await tester.tap(find.text('Đấu máy'));
    await tester.pumpAndSettle();
    final board = find.byWidgetPredicate((w) =>
        w is CustomPaint &&
        w.painter.runtimeType.toString() == '_BoardPainter');
    await tester.tap(board);
    await tester.pump();
    expect(find.text('Máy đang chọn ô…'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('2 quân'), findsOneWidget);
    expect(find.text('Lượt của bạn'), findsOneWidget);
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

  testWidgets('completed levels resume at the next level', (tester) async {
    SharedPreferences.setMockInitialValues({
      'crossword_unlocked': 4,
      'crossword_completed': 3,
    });
    await tester.pumpWidget(const MaterialApp(home: CrosswordScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Cấp 4 / 50'), findsOneWidget);
  });

  testWidgets('placed tiles disappear and return when removed', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester
        .pumpWidget(const MaterialApp(home: CrosswordScreen(randomSeed: 42)));
    await tester.pumpAndSettle();
    final puzzle = MathCrossword(1, random: Random(42));
    final cell = puzzle.blanks.first;
    final tile = puzzle.tiles.indexOf(puzzle.numbers[cell]);
    final source = find.byKey(ValueKey('crossword-tile-$tile'));
    final target = find.byKey(ValueKey(
        'crossword-cell-$cell-${cell % puzzle.count * 2}-${cell ~/ puzzle.count * 2}'));
    await tester.tap(source);
    await tester.pumpAndSettle();
    expect(source, findsNothing);
    await tester.tap(target);
    await tester.pumpAndSettle();
    expect(source, findsOneWidget);
  });

  testWidgets('dragging all number tiles checks automatically', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester
        .pumpWidget(const MaterialApp(home: CrosswordScreen(randomSeed: 42)));
    await tester.pumpAndSettle();
    final puzzle = MathCrossword(1, random: Random(42));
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
      expect(source, findsNothing);
    }
    expect(find.text('Xuất sắc! Mọi phép tính đều đúng.'), findsOneWidget);
    expect(find.text('Cấp tiếp theo'), findsOneWidget);
    expect(find.text('Kiểm tra'), findsNothing);
    expect(find.text('Viết số bằng tay'), findsNothing);
  });
}
