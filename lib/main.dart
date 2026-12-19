import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di.dart';
import 'features/practice/presentation/practice_bloc.dart';
import 'features/practice/presentation/dashboard.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString('assets/fonts/OFL-Nunito.txt');
    yield LicenseEntryWithLineBreaks(['Nunito'], license);
  });
  await configureDependencies();
  runApp(
    BlocProvider(
      create: (_) => sl<PracticeBloc>(),
      child: const MathSprintApp(),
    ),
  );
}

class MathSprintApp extends StatelessWidget {
  const MathSprintApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Math Sprint',
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff087e94)),
      useMaterial3: true,
      fontFamily: 'Nunito',
      scaffoldBackgroundColor: const Color(0xfff2f7f6),
    ),
    home: const Dashboard(),
  );
}
