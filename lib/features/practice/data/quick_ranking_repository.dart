import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class QuickRankingEntry {
  final String name;
  final int correct, total;
  final DateTime date;
  const QuickRankingEntry(this.name, this.correct, this.total, this.date);

  double get accuracy => total == 0 ? 0 : correct / total;
  Map<String, dynamic> toJson() => {
        'name': name,
        'correct': correct,
        'total': total,
        'date': date.toIso8601String(),
      };

  factory QuickRankingEntry.fromJson(Map<String, dynamic> json) =>
      QuickRankingEntry(json['name'] as String, json['correct'] as int,
          json['total'] as int, DateTime.parse(json['date'] as String));
}

class QuickRankingRepository {
  static const _key = 'quick_ranking_v1';

  Future<List<QuickRankingEntry>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final entries = <QuickRankingEntry>[];
    for (final raw in prefs.getStringList(_key) ?? <String>[]) {
      try {
        entries.add(QuickRankingEntry.fromJson(
            jsonDecode(raw) as Map<String, dynamic>));
      } on FormatException {
        continue;
      } on TypeError {
        continue;
      }
    }
    entries.sort((a, b) {
      final score = b.correct.compareTo(a.correct);
      return score != 0 ? score : b.accuracy.compareTo(a.accuracy);
    });
    return entries;
  }

  Future<void> save(int correct, int total) async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('profile_name')?.trim();
    final entries = await load();
    entries.add(QuickRankingEntry(
        name ?? '',
        correct,
        total,
        DateTime.now()));
    entries.sort((a, b) {
      final score = b.correct.compareTo(a.correct);
      return score != 0 ? score : b.accuracy.compareTo(a.accuracy);
    });
    await prefs.setStringList(
        _key, entries.take(50).map((e) => jsonEncode(e.toJson())).toList());
  }
}
