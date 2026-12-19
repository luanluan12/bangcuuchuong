import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/practice/domain/models.dart';
import '../features/practice/data/preferences_repository.dart';
import '../features/practice/presentation/practice_bloc.dart';

final sl = GetIt.instance;
Future<void> configureDependencies() async {
  final prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<ProgressRepository>(PreferencesRepository(prefs));
  sl.registerFactory(() => ProblemGenerator());
  sl.registerFactory(
    () => PracticeBloc(sl<ProblemGenerator>(), sl<ProgressRepository>()),
  );
}
