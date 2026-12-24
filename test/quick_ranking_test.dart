import 'package:flutter_test/flutter_test.dart';
import 'package:math_sprint/features/practice/data/quick_ranking_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('ranking persists profile name, correct count and accuracy', () async {
    SharedPreferences.setMockInitialValues({'profile_name': 'An'});
    final ranking = QuickRankingRepository();
    await ranking.save(3, 4);
    await ranking.save(5, 10);
    final entries = await ranking.load();
    expect(entries.first.name, 'An');
    expect(entries.first.correct, 5);
    expect(entries.first.accuracy, .5);
    expect(entries.last.accuracy, .75);
  });
}
