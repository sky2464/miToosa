// ignore_for_file: library_private_types_in_public_api
part of 'gameplay_screen.dart';

/// BL-42 session persistence and "play another game" flow.
extension GameplaySession on _GameplayScreenState {
  static const _sessions = ActiveSessionRepository();

  /// Persists the next puzzle index so a force-quit resumes without re-charging.
  Future<void> _persistSessionAdvance(int nextLevelIndex, int sessionXP) async {
    if (!_inSession) return;
    final tier = widget.initialDifficulty ?? DifficultyTier.easy;
    await _sessions.save(
      ActiveSession(
        trackId: widget.track.id,
        startLevelIndex: widget.sessionStartLevelIndex,
        currentLevelIndex: nextLevelIndex,
        difficultyName: tier.name,
        sessionXP: sessionXP,
      ),
    );
  }

  Future<void> _clearActiveSession() => _sessions.clear();

  /// Session summary choice: start another game (consumes one free game).
  Future<void> _startAnotherGame() async {
    final nextIndex = widget.levelIndex + 1;
    final result = await ref
        .read(freeGamesControllerProvider)
        .consumeGameForStart(DateTime.now());
    if (!mounted) return;
    switch (result) {
      case GameStartResult.started:
        final tier = widget.initialDifficulty ?? DifficultyTier.easy;
        await _sessions.save(
          ActiveSession(
            trackId: widget.track.id,
            startLevelIndex: nextIndex,
            currentLevelIndex: nextIndex,
            difficultyName: tier.name,
            sessionXP: 0,
          ),
        );
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => GameplayScreen(
              track: widget.track,
              levelIndex: nextIndex,
              initialDifficulty: tier,
              sessionStartLevelIndex: nextIndex,
              sessionXP: 0,
            ),
          ),
        );
      case GameStartResult.noAllowance:
        final progress = await ref.read(playerProgressProvider.future);
        if (!mounted) return;
        await showFreeGamesDepletedSheet(context, ref: ref, progress: progress);
      case GameStartResult.failed:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not start game. Try again.')),
        );
    }
  }
}
