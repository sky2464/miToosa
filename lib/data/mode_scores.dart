import 'package:shared_preferences/shared_preferences.dart';

import '../core/engine/game_mode_engine.dart';

/// Best scores and daily-completion date for the standalone modes.
/// Stored in SharedPreferences so `PlayerProgress` (Hive schema) is untouched.
class ModeScores {
  ModeScores(this._prefs);
  final SharedPreferences _prefs;

  static Future<ModeScores> load() async =>
      ModeScores(await SharedPreferences.getInstance());

  static String _bestKey(GameMode m) => 'mode_best_${m.name}';
  static const _dailyDoneKey = 'mode_daily_done';

  int best(GameMode m) => _prefs.getInt(_bestKey(m)) ?? 0;

  /// Records [score]; returns true when it is a new personal best.
  Future<bool> record(GameMode m, int score, {DateTime? now}) async {
    if (m == GameMode.daily) {
      await _prefs.setString(_dailyDoneKey, _dayKey(now ?? DateTime.now()));
    }
    if (m == GameMode.practice || score <= best(m)) return false;
    await _prefs.setInt(_bestKey(m), score);
    return true;
  }

  bool dailyDone({DateTime? now}) =>
      _prefs.getString(_dailyDoneKey) == _dayKey(now ?? DateTime.now());

  static String _dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';
}
