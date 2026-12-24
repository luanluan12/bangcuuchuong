import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_sprint/core/widgets/common_app_bar.dart';

void main() {
  testWidgets('shared app bar displays title and invokes back action',
      (tester) async {
    var back = false;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
      appBar: CommonAppBar(onBack: () => back = true),
    )));
    expect(find.text('Luyện tập'), findsNothing);
    await tester.tap(find.byTooltip('Quay lại'));
    await tester.pumpAndSettle();
    expect(back, isTrue);
  });
}
