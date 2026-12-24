import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_sprint/features/practice/presentation/extra_games.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('keypad checks multiplication and counts down', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(MaterialApp(home: QuickGame(onStart: () {})));
    await tester.pumpAndSettle();
    expect(find.text('Bảng xếp hạng'), findsOneWidget);
    await tester.tap(find.text('Bắt đầu'));
    await tester.pumpAndSettle();
    expect(find.text('60'), findsOneWidget);
    final expression = tester
        .widget<Text>(find.byWidgetPredicate(
          (w) => w is Text && (w.data?.contains(' × ') ?? false),
        ))
        .data!;
    final factors = expression.split(' × ').map(int.parse).toList();
    final answer = (factors[0] * factors[1]).toString();
    for (final digit in answer.split('')) {
      await tester.tap(find
          .ancestor(of: find.text(digit).last, matching: find.byType(InkWell))
          .first);
      await tester.pump();
    }
    await tester.ensureVisible(find.byIcon(Icons.check_rounded));
    await tester.tap(find.byIcon(Icons.check_rounded));
    await tester.pump();
    expect(find.text('1'), findsWidgets);
    await tester.pump(const Duration(milliseconds: 500));
    int remaining() => int.parse(tester
        .widget<Text>(find.byWidgetPredicate(
          (w) =>
              w is Text &&
              w.style?.fontSize == 30 &&
              int.tryParse(w.data ?? '') != null,
        ))
        .data!);
    final before = remaining();
    await tester.pump(const Duration(seconds: 1));
    expect(remaining(), lessThan(before));
    await tester.pumpWidget(const SizedBox());
  });
}
