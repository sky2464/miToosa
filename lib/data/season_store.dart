import 'package:shared_preferences/shared_preferences.dart';

/// Monthly free reward track (the free half of iToosa's season pass, #89).
/// Game-mode points become season XP; each tier pays coins once. A paid tier
/// needs in-app purchases and is not built.
class SeasonStore {
  SeasonStore(this._prefs);
  final SharedPreferences _prefs;

  static const int tierCount = 10;
  static const int xpPerTier = 100;

  static int rewardForTier(int tier) => 20 * tier;

  static Future<SeasonStore> load() async =>
      SeasonStore(await SharedPreferences.getInstance());

  static String seasonId(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}';

  Future<void> _roll(DateTime now) async {
    final id = seasonId(now);
    if (_prefs.getString('season_id') == id) return;
    await _prefs.setString('season_id', id);
    await _prefs.setInt('season_xp', 0);
    await _prefs.setStringList('season_claimed', const []);
  }

  Future<int> xp({DateTime? now}) async {
    await _roll(now ?? DateTime.now());
    return _prefs.getInt('season_xp') ?? 0;
  }

  Future<void> addXp(int amount, {DateTime? now}) async {
    final current = await xp(now: now);
    await _prefs.setInt('season_xp', current + amount);
  }

  Set<int> get claimed => {
    for (final s in _prefs.getStringList('season_claimed') ?? const <String>[])
      int.parse(s),
  };

  /// Marks [tier] claimed and returns its coins, or 0 when not yet earned or
  /// already claimed.
  Future<int> claim(int tier, {DateTime? now}) async {
    final earned = await xp(now: now) >= tier * xpPerTier;
    if (tier < 1 || tier > tierCount || !earned || claimed.contains(tier)) {
      return 0;
    }
    await _prefs.setStringList('season_claimed', [
      for (final t in {...claimed, tier}) '$t',
    ]);
    return rewardForTier(tier);
  }
}
