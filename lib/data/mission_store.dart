import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/engine/mission_engine.dart';

/// Persists today's missions and this week's mission in SharedPreferences.
class MissionStore {
  MissionStore(this._prefs);
  final SharedPreferences _prefs;

  static const _dailyKey = 'missions_daily';
  static const _weeklyKey = 'missions_weekly';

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
}
