import 'package:shared_preferences/shared_preferences.dart';

/// Snapshot of an in-progress five-puzzle session (BL-42).
///
/// Persisted so a force-quit mid-session can resume without charging a second
/// free game. Cleared when the session completes or ends in game over.
class ActiveSession {
  const ActiveSession({
    required this.trackId,
    required this.startLevelIndex,
    required this.currentLevelIndex,
    required this.difficultyName,
    required this.sessionXP,
  });

  final String trackId;
  final int startLevelIndex;
  final int currentLevelIndex;
  final String difficultyName;
  final int sessionXP;
}

/// SharedPreferences-backed store for the single active session.
class ActiveSessionRepository {
  const ActiveSessionRepository();

  static const _keyTrack = 'active_session_track';
  static const _keyStart = 'active_session_start';
  static const _keyCurrent = 'active_session_current';
  static const _keyDifficulty = 'active_session_difficulty';
  static const _keyXp = 'active_session_xp';

  Future<ActiveSession?> load() async {
    final p = await SharedPreferences.getInstance();
    final track = p.getString(_keyTrack);
    final start = p.getInt(_keyStart);
    final current = p.getInt(_keyCurrent);
    final difficulty = p.getString(_keyDifficulty);
    if (track == null ||
        start == null ||
        current == null ||
        difficulty == null) {
      return null;
    }
    return ActiveSession(
      trackId: track,
      startLevelIndex: start,
      currentLevelIndex: current,
      difficultyName: difficulty,
      sessionXP: p.getInt(_keyXp) ?? 0,
    );
  }

  Future<void> save(ActiveSession s) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_keyTrack, s.trackId);
    await p.setInt(_keyStart, s.startLevelIndex);
    await p.setInt(_keyCurrent, s.currentLevelIndex);
    await p.setString(_keyDifficulty, s.difficultyName);
    await p.setInt(_keyXp, s.sessionXP);
  }

  Future<void> clear() async {
    final p = await SharedPreferences.getInstance();
    for (final k in [
      _keyTrack,
      _keyStart,
      _keyCurrent,
      _keyDifficulty,
      _keyXp,
    ]) {
      await p.remove(k);
    }
  }
}
