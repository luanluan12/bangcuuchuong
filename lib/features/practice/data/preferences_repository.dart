import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/models.dart';

class PreferencesRepository implements ProgressRepository {
  final SharedPreferences preferences;
  PreferencesRepository(this.preferences);
  static const key = 'practice_history_v1';
  @override
  Future<List<SessionResult>> load() async {
    final entries = preferences.getStringList(key) ?? [];
    return entries
        .map(
          (e) => SessionResult.fromJson(jsonDecode(e) as Map<String, dynamic>),
        )
        .toList();
  }

  @override
  Future<void> save(SessionResult result) async {
    final entries = preferences.getStringList(key) ?? [];
    entries.insert(0, jsonEncode(result.toJson()));
    final ok = await preferences.setStringList(key, entries.take(200).toList());
    if (!ok) throw StateError('Không lưu được kết quả');
  }
}
