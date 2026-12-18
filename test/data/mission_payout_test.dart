import 'package:flutter_test/flutter_test.dart';
import 'package:mitoosa/core/engine/mission_engine.dart';
import 'package:mitoosa/data/mission_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _run = RunSummary(
  correct: 50,
  bestStreak: 50,
  correctWithoutPowerUps: 50,
  perfect: true,
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('a completed mission pays once', () async {
    final store = await MissionStore.load();
    final day = DateTime(2026, 12, 18);
    await store.current(now: day);
    final done = await store.recordRun(_run, now: day);
    final first = await store.claimPayouts(done);
    expect(first, greaterThan(0));
    expect(await store.claimPayouts(done), 0);
  });

  test('moving the clock back does not pay the same missions again', () async {
    final store = await MissionStore.load();
    final day = DateTime(2026, 12, 18);
    await store.current(now: day);
    final done = await store.recordRun(_run, now: day);
    final first = await store.claimPayouts(done);
    expect(first, greaterThan(0));

    // Time moves on, then the clock moves back: that day's missions
    // regenerate with fresh progress and can be finished again.
    await store.current(now: DateTime(2026, 12, 19));
    final again = await store.recordRun(_run, now: day);
    expect(await store.claimPayouts(again), 0);
  });

  test('the cap holds back missions that would exceed it', () async {
    final store = await MissionStore.load();
    final day = DateTime(2026, 12, 18);
    await store.current(now: day);
    final done = await store.recordRun(_run, now: day);
    expect(await store.claimPayouts(done, dailyCap: 0), 0);
    expect(await store.claimPayouts(done), greaterThan(0));
  });
}
