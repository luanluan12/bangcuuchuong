import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:math_sprint/core/di.dart';
import 'package:math_sprint/features/practice/presentation/dashboard.dart';
import 'package:math_sprint/features/practice/presentation/practice_bloc.dart';

void main() {
  testWidgets('long profile name fits a narrow home screen', (tester) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues(
        {'profile_name': 'Nguyễn Minh Anh Học Viên'});
    await configureDependencies();
    addTearDown(() => sl.reset());
    await tester.pumpWidget(BlocProvider(
      create: (_) => sl<PracticeBloc>(),
      child: const MaterialApp(home: Dashboard()),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Nguyễn Minh Anh Học Viên'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Dashboard tabs and roadmap open', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await configureDependencies();
    addTearDown(() => sl.reset());
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => sl<PracticeBloc>(),
        child: const MaterialApp(home: Dashboard()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Chọn phép tính'), findsOneWidget);
    for (final tab in ['Trò chơi', 'Thống kê', 'Cài đặt', 'Trang chủ']) {
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    await tester.tap(find.text('Tất cả ›').first);
    await tester.pumpAndSettle();
    expect(find.text('Phép tính nhân 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
