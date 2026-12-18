import 'package:flutter_test/flutter_test.dart';
import 'package:mitoosa/core/engine/game_mode_engine.dart';
import 'package:mitoosa/core/engine/mode_analytics.dart';

void main() {
  test('mode events carry names and counts only', () {
    final start = ModeAnalytics.modeStart(GameMode.sprint);
    expect(start.name, 'mode_start');
    expect(start.properties, {'mode': 'sprint'});
    final end = ModeAnalytics.modeEnd(
      GameMode.daily,
      score: 40,
      correct: 4,
      answered: 5,
    );
    expect(end.name, 'mode_end');
    expect(end.properties, {
      'mode': 'daily',
      'score': 40,
      'correct': 4,
      'answered': 5,
    });
    final mission = ModeAnalytics.missionComplete(missionId: 'x', coins: 20);
    expect(mission.name, 'mission_complete');
    expect(mission.properties, {'mission_id': 'x', 'coins': 20});
  });
}
