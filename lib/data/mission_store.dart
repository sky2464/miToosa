import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/engine/mission_engine.dart';

/// Persists today's missions and this week's mission in SharedPreferences.
class MissionStore {
  MissionStore(this._prefs);
  final SharedPreferences _prefs;

  static const _dailyKey = 'missions_daily';
  static const _weeklyKey = 'missions_weekly';
  static const _paidKey = 'missions_paid';
  static const _paidCap = 60;

  static Future<MissionStore> load() async =>
      MissionStore(await SharedPreferences.getInstance());

  List<Mission> _read(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return const [];
    try {
      return [
        for (final e in jsonDecode(raw) as List)
          Mission.fromJson(e as Map<String, dynamic>),
      ];
    } on Object {
      return const [];
    }
  }

  Future<void> _write(String key, List<Mission> m) =>
      _prefs.setString(key, jsonEncode([for (final x in m) x.toJson()]));

  /// Current missions, regenerating stale daily or weekly ones.
  Future<List<Mission>> current({DateTime? now}) async {
    final t = now ?? DateTime.now();
    var daily = _read(_dailyKey);
    if (!MissionEngine.isCurrent(daily, t)) {
      daily = MissionEngine.dailyMissions(t);
      await _write(_dailyKey, daily);
    }
    var weekly = _read(_weeklyKey);
    if (!MissionEngine.isCurrent(weekly, t)) {
      weekly = [MissionEngine.weeklyMission(t)];
      await _write(_weeklyKey, weekly);
    }
    return [...daily, ...weekly];
  }

  Future<List<Mission>> recordRun(RunSummary run, {DateTime? now}) async {
    final all = await current(now: now);
    final updated = MissionEngine.apply(all, run);
    await _write(_dailyKey, updated.where((m) => !m.weekly).toList());
    await _write(_weeklyKey, updated.where((m) => m.weekly).toList());
    return updated;
  }

  /// Coins owed for completed missions in [missions] that were never paid.
  ///
  /// Each mission id is paid at most once, even when the device clock moves
  /// back and regenerates an earlier day's missions (BL-56 AC-002/AC-006).
  /// [dailyCap] limits the coins paid per call; unpaid missions stay unpaid.
  Future<int> claimPayouts(List<Mission> missions, {int? dailyCap}) async {
    final paid = (_prefs.getStringList(_paidKey) ?? const <String>[]).toList();
    var total = 0;
    for (final m in missions) {
      if (!m.isComplete || paid.contains(m.id)) continue;
      if (dailyCap != null && total + m.coinReward > dailyCap) continue;
      total += m.coinReward;
      paid.add(m.id);
    }
    if (paid.length > _paidCap) paid.removeRange(0, paid.length - _paidCap);
    await _prefs.setStringList(_paidKey, paid);
    return total;
  }
}
