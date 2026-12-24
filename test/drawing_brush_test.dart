import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_sprint/features/practice/presentation/number_drawing_pad.dart';

void main() {
  testWidgets('wrong drawing turns the pad red without showing a digit',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
      body: NumberDrawingPad(
          expectedAnswer: 4, onAnswer: (_) {}, predict: (_) async => '2'),
    )));
    final pad = find.byWidgetPredicate((w) =>
        w is CustomPaint &&
        w.painter.runtimeType.toString() == '_RainbowPainter');
    final rect = tester.getRect(pad);
    final gesture =
        await tester.startGesture(rect.topLeft + const Offset(60, 30));
    await gesture.moveTo(rect.topLeft + const Offset(90, 110));
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pump();
    expect(find.textContaining('Nhận diện:'), findsNothing);
    expect(
        find.byWidgetPredicate((w) =>
            w is Container &&
            w.decoration is BoxDecoration &&
            (w.decoration as BoxDecoration).border is Border &&
            ((w.decoration as BoxDecoration).border! as Border).top.color ==
                Colors.red),
        findsOneWidget);
  });

  testWidgets('brush tips select a brush without visible labels',
      (tester) async {
    DrawingBrush selected = DrawingBrush.rainbow;
    await tester.pumpWidget(MaterialApp(
      home: StatefulBuilder(
          builder: (context, update) => Scaffold(
                body: NumberDrawingPad(
                    expectedAnswer: 4,
                    onAnswer: (_) {},
                    brush: selected,
                    onBrushChanged: (brush) => update(() => selected = brush)),
              )),
    ));
    expect(find.text('Cầu vồng'), findsNothing);
    await tester.tap(find.byTooltip('Neon'));
    await tester.pump();
    expect(selected, DrawingBrush.neon);
  });
}
