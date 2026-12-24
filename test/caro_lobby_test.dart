import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_sprint/features/practice/presentation/caro_game.dart';

void main() {
  testWidgets('Caro lobby opens the selected game mode', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CaroGame()));
    expect(find.text('Chọn chế độ chơi'), findsOneWidget);
    expect(find.text('Đấu máy'), findsOneWidget);
    await tester.tap(find.text('Hai người chơi'));
    await tester.pumpAndSettle();
    expect(find.text('Bàn cờ'), findsOneWidget);
    expect(find.text('Chọn chế độ chơi'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
