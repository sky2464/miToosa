import 'package:flutter_test/flutter_test.dart';
import 'package:mitoosa/core/engine/mission_engine.dart';
import 'package:mitoosa/data/mission_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final day = DateTime(2026, 12, 17);

  test(
    'daily missions are deterministic, three, and use distinct categories',
    () {
      final a = MissionEngine.dailyMissions(day);
      final b = MissionEngine.dailyMissions(day);
      expect([for (final m in a) m.id], [for (final m in b) m.id]);
      expect(a.map((m) => m.title), b.map((m) => m.title));
      expect(a, hasLength(3));
      expect(a.map((m) => m.category).toSet(), hasLength(3));
    },
  );

  test('apply accumulates solves, takes max streak, caps at target', () {
    const m = [
      Mission(
        id: 'a',
        title: '',
        description: '',
        target: 5,
        category: MissionCategory.solvePuzzles,
      ),
      Mission(
        id: 'b',
        title: '',
        description: '',
        target: 3,
        category: MissionCategory.getStreak,
      ),
    ];
    const run = RunSummary(
      correct: 4,
      bestStreak: 2,
      correctWithoutPowerUps: 4,
      perfect: false,
    );
    var out = MissionEngine.apply(m, run);
    expect(out[0].progress, 4);
    expect(out[1].progress, 2);
    out = MissionEngine.apply(out, run);
    expect(out[0].progress, 5);
    expect(out[0].isComplete, isTrue);
    expect(out[1].progress, 2);
  });

  test('isCurrent detects stale missions', () {
    final today = MissionEngine.dailyMissions(day);
    expect(MissionEngine.isCurrent(today, day), isTrue);
    expect(
      MissionEngine.isCurrent(today, day.add(const Duration(days: 1))),
      isFalse,
    );
    expect(MissionEngine.isCurrent(const [], day), isFalse);
  });

  test('json round trip', () {
    final m = MissionEngine.weeklyMission(day).copyWith(progress: 2);
    final back = Mission.fromJson(m.toJson());
    expect(back.progress, 2);
    expect(back.weekly, isTrue);
    expect(back.id, m.id);
  });

  test('store persists progress and rolls over to a new day', () async {
    SharedPreferences.setMockInitialValues({});
    final store = await MissionStore.load();
    const run = RunSummary(
      correct: 10,
      bestStreak: 5,
      correctWithoutPowerUps: 10,
      perfect: true,
    );
    final after = await store.recordRun(run, now: day);
    expect(after.any((m) => m.progress > 0), isTrue);
    final again = await store.current(now: day);
    expect(
      [for (final m in again) m.progress],
      [for (final m in after) m.progress],
    );
    final next = await store.current(now: day.add(const Duration(days: 1)));
    expect(next.where((m) => !m.weekly).every((m) => m.progress == 0), isTrue);
  });
}
