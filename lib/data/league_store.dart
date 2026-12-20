import 'package:shared_preferences/shared_preferences.dart';

import '../core/engine/league_engine.dart';

/// Persists the player's league tier and weekly XP. Rolls the week over,
/// applying promotion or demotion, the first time it is touched in a new week.
class LeagueStore {
  LeagueStore(this._prefs);
  final SharedPreferences _prefs;

  static Future<LeagueStore> load() async =>
      LeagueStore(await SharedPreferences.getInstance());

  LeagueTier get tier {
    final i = _prefs.getInt('league_tier') ?? 0;
    return LeagueTier.values[i.clamp(0, LeagueTier.values.length - 1)];
  }

  int get weeklyXp => _prefs.getInt('league_xp') ?? 0;

  /// Applies week-end results if the week changed. Returns the outcome, or
  /// null when still in the same week (or on first use).
  Future<LeagueOutcome?> roll({DateTime? now}) async {
    final week = LeagueEngine.weekId(now ?? DateTime.now());
    final stored = _prefs.getString('league_week');
    if (stored == week) return null;
    LeagueOutcome? result;
    if (stored != null) {
      result = LeagueEngine.outcome(tier, stored, weeklyXp);
      await _prefs.setInt(
        'league_tier',
        LeagueEngine.next(tier, result).index,
      );
    }
    await _prefs.setString('league_week', week);
    await _prefs.setInt('league_xp', 0);
    return result;
  }

  Future<void> addXp(int amount, {DateTime? now}) async {
    await roll(now: now);
    await _prefs.setInt('league_xp', weeklyXp + amount);
  }
}
