import 'package:flutter_test/flutter_test.dart';
import 'package:math_sprint/core/recognition/portable_cnn.dart';
import 'package:math_sprint/core/recognition/digit_model.dart';
import 'package:flutter/painting.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('recognition works when native TFLite is unavailable', () async {
    final one = [
      const Offset(0, 95),
      const Offset(55, 0),
      const Offset(65, 130)
    ];
    expect(await DigitModel.instance.predict([one]), '1');
    final zero = [
      const Offset(35, 0),
      const Offset(8, 13),
      const Offset(0, 60),
      const Offset(5, 100),
      const Offset(28, 115),
      const Offset(56, 101),
      const Offset(69, 60),
      const Offset(65, 20),
      const Offset(35, 0),
    ];
    expect(await DigitModel.instance.predict([zero]), '0');
  });
  test('portable CNN matches TFLite reference outputs', () async {
    final model = await PortableDigitCnn.load();
    final blank = List.generate(28, (_) => List.generate(28, (_) => [0.0]));
    final empty = model.run(blank);
    expect(empty[1], closeTo(0.15134636, 0.0001));
    for (int n = 5; n < 23; n++) {
      blank[n][n][0] = 1;
    }
    final diagonal = model.run(blank);
    expect(diagonal[1], closeTo(0.63246703, 0.0001));
    expect(diagonal[4], closeTo(0.19305335, 0.0001));
  });
}
