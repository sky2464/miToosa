import 'package:flutter_test/flutter_test.dart';
import 'package:mitoosa/core/engine/league_engine.dart';
import 'package:mitoosa/data/league_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const week = '2026-12-14';

  test('weekId is the Monday of the week', () {
    expect(LeagueEngine.weekId(DateTime(2026, 12, 20)), week);
    expect(LeagueEngine.weekId(DateTime(2026, 12, 14)), week);
  });

  test('huge XP promotes, zero XP in Bronze stays, zero XP in Gold demotes', () {
    expect(
      LeagueEngine.outcome(LeagueTier.bronze, week, 999999),
      LeagueOutcome.promoted,
    );
    expect(
      LeagueEngine.outcome(LeagueTier.bronze, week, 0),
      LeagueOutcome.stayed,
    );
    expect(
      LeagueEngine.outcome(LeagueTier.gold, week, 0),
      LeagueOutcome.demoted,
    );
    expect(
      LeagueEngine.outcome(LeagueTier.master, week, 999999),
      LeagueOutcome.stayed,
    );
  });

  test('next clamps at the ends', () {
    expect(
      LeagueEngine.next(LeagueTier.master, LeagueOutcome.promoted),
      LeagueTier.master,
    );
    expect(
      LeagueEngine.next(LeagueTier.bronze, LeagueOutcome.demoted),
      LeagueTier.bronze,
    );
    expect(
      LeagueEngine.next(LeagueTier.silver, LeagueOutcome.promoted),
      LeagueTier.gold,
    );
  });

  test('standings are deterministic and have ten entries', () {
    final a = LeagueEngine.standings(LeagueTier.silver, week, 500);
    final b = LeagueEngine.standings(LeagueTier.silver, week, 500);
    expect(a.length, LeagueEngine.leagueSize);
    expect([for (final s in a) s.xp], [for (final s in b) s.xp]);
  });

  test('store promotes at week rollover and resets XP', () async {
    SharedPreferences.setMockInitialValues({});
    final store = await LeagueStore.load();
    await store.addXp(999999, now: DateTime(2026, 12, 15));
    expect(store.weeklyXp, 999999);
    final result = await store.roll(now: DateTime(2026, 12, 22));
    expect(result, LeagueOutcome.promoted);
    expect(store.tier, LeagueTier.silver);
    expect(store.weeklyXp, 0);
  });
}
