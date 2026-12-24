import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_sprint/core/recognition/angular_four.dart';
import 'package:math_sprint/core/recognition/digit_model.dart';
import 'package:math_sprint/features/practice/presentation/answer_field.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('a curved handwritten nine is not an angular four', () async {
    final nine = [
      const Offset(215, 551),
      const Offset(202, 560),
      const Offset(191, 578),
      const Offset(186, 598),
      const Offset(187, 611),
      const Offset(197, 618),
      const Offset(207, 610),
      const Offset(216, 590),
      const Offset(223, 565),
      const Offset(223, 608),
      const Offset(225, 654),
      const Offset(229, 690),
    ];
    expect(isAngularFour([nine]), isFalse);
    expect(await DigitModel.instance.predict([nine]), '9');
  });
  test('open four from the drawing is recognized', () async {
    final four = [
      const Offset(258, 650),
      const Offset(215, 685),
      const Offset(168, 730),
      const Offset(195, 735),
      const Offset(270, 735),
      const Offset(262, 690),
      const Offset(258, 650),
      const Offset(267, 860),
    ];
    expect(isAngularFour([four]), isTrue);
    expect(isAngularFour([four.reversed.toList()]), isTrue);
    expect(await DigitModel.instance.predict([four]), '4');
  });

  test('does not turn other template digits into four', () {
    for (final entry in DigitRecognizer.templates.entries) {
      if (entry.key == '4') continue;
      final strokes = entry.value
          .map((s) => s.map((p) => Offset(p[0] * 100, p[1] * 100)).toList())
          .toList();
      expect(isAngularFour(strokes), isFalse, reason: entry.key);
    }
  });
}
