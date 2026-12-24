import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_sprint/core/widgets/practice_result_card.dart';

void main() {
  testWidgets('result shows score accuracy time and home action',
      (tester) async {
    var home = false;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
      body: PracticeResultCard(
          correct: 8, total: 10, seconds: 75, onHome: () => home = true),
    )));
    await tester.pumpAndSettle();
    expect(find.text('8/10'), findsOneWidget);
    expect(find.text('80%'), findsOneWidget);
    expect(find.text('01:15'), findsOneWidget);
    await tester.tap(find.text('Về trang chủ'));
    expect(home, isTrue);
  });
}
