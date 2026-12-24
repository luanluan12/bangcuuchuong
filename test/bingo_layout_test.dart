import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_sprint/features/practice/presentation/bingo_game.dart';

void main() {
  testWidgets('both Bingo boards fit a phone viewport', (tester) async {
    tester.view.physicalSize = const Size(400, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: BingoScreen()));
    await tester.tap(find.text('Đấu máy'));
    await tester.pump();
    expect(find.text('Máy'), findsOneWidget);
    expect(find.text('Bạn'), findsOneWidget);
    final grids = find.byType(GridView);
    expect(grids, findsNWidgets(2));
    expect(tester.getBottomRight(grids.last).dy, lessThanOrEqualTo(700));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
