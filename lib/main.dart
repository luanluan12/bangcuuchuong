import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/di.dart';
import 'core/app_theme.dart';
import 'core/firebase_service.dart';
import 'core/locale_controller.dart';
import 'l10n/generated/app_localizations.dart';
import 'features/practice/presentation/practice_bloc.dart';
import 'features/practice/presentation/dashboard.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString('assets/fonts/OFL-Nunito.txt');
    yield LicenseEntryWithLineBreaks(['Nunito'], license);
  });
  await configureDependencies();
  await FirebaseService.instance.initialize();
  await LocaleController.instance.load();
  runApp(
    BlocProvider(
      create: (_) => sl<PracticeBloc>(),
      child: const MathSprintApp(),
    ),
  );
  WidgetsBinding.instance.addPostFrameCallback((_) {
    FirebaseService.instance.showPendingMessage();
  });
}

class MathSprintApp extends StatelessWidget {
  const MathSprintApp({super.key});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: LocaleController.instance,
      builder: (context, _) => MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Math Sprint',
            locale: LocaleController.instance.locale,
            supportedLocales: L10n.supportedLocales,
            localizationsDelegates: const [
              L10n.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: SprintTheme.forLocale(LocaleController.instance.locale),
            scaffoldMessengerKey: FirebaseService.messengerKey,
            builder: (context, child) => ColoredBox(
              color: SprintTheme.canvas,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: child!,
                ),
              ),
            ),
            home: const Dashboard(),
          ));
}
