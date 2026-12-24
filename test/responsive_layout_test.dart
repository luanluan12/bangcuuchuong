import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:math_sprint/core/di.dart';
import 'package:math_sprint/features/practice/presentation/dashboard.dart';
import 'package:math_sprint/features/practice/presentation/practice_bloc.dart';
import 'package:math_sprint/features/practice/presentation/crossword_game.dart';

void main() {
  for (final size in const [
    Size(320, 568),
    Size(390, 844),
    Size(600, 960),
    Size(768, 1024),
    Size(1024, 768),
    Size(1366, 1024),
  ]) {
    testWidgets('dashboard and crossword fit ${size.width} x ${size.height}',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});
      await configureDependencies();
      addTearDown(() => sl.reset());
      await tester.pumpWidget(BlocProvider(
        create: (_) => sl<PracticeBloc>(),
        child: const MaterialApp(home: Dashboard()),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      for (final tab in ['Trò chơi', 'Thống kê', 'Cài đặt', 'Trang chủ']) {
        await tester.tap(find.text(tab).last);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: tab);
      }
      await tester.pumpWidget(const MaterialApp(home: CrosswordScreen()));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
