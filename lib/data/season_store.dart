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

  /// Premium track pays double the free reward for the same tier.
  static int premiumRewardForTier(int tier) => 2 * rewardForTier(tier);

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
    await _prefs.setStringList('season_premium_claimed', const []);
  }

  /// Premium is a one-time purchase that outlives seasons.
  bool get isPremium => _prefs.getBool('season_premium') ?? false;

  Future<void> setPremium(bool value) =>
      _prefs.setBool('season_premium', value);

  Set<int> get premiumClaimed => {
    for (final s
        in _prefs.getStringList('season_premium_claimed') ?? const <String>[])
      int.parse(s),
  };

  /// Premium coins for [tier], or 0 when not premium, not earned or claimed.
  Future<int> claimPremium(int tier, {DateTime? now}) async {
    final earned = await xp(now: now) >= tier * xpPerTier;
    if (!isPremium ||
        tier < 1 ||
        tier > tierCount ||
        !earned ||
        premiumClaimed.contains(tier)) {
      return 0;
    }
    await _prefs.setStringList('season_premium_claimed', [
      for (final t in {...premiumClaimed, tier}) '$t',
    ]);
    return premiumRewardForTier(tier);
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
