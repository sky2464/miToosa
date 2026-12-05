// ignore_for_file: library_private_types_in_public_api
part of 'gameplay_screen.dart';

/// Run/puzzle timer, banners and bonus handling for [GameplayScreen].
extension GameplayTimers on _GameplayScreenState {
  void _startRunTimer() {
    _runTimer?.cancel();
    _runTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final notifier = ref.read(gameplayViewModelProvider(level).notifier);
      notifier.tickTimer(const Duration(seconds: 1));
      final state = ref.read(gameplayViewModelProvider(level));
      if (!state.isRunActive && state.runTimeRemaining == Duration.zero) {
        _runTimer?.cancel();
        _showTimeUpBanner();
      }
    });
  }

  void _pauseTimer() {
    _runTimer?.cancel();
    ref.read(gameplayViewModelProvider(level).notifier).pausePuzzleTimer();
    _puzzleTimer?.cancel();
  }

  void _resumeTimer() {
    final state = ref.read(gameplayViewModelProvider(level));
    if (state.isRunActive) _startRunTimer();
    if (state.difficultyTier != null) {
      ref.read(gameplayViewModelProvider(level).notifier).resumePuzzleTimer();
      _startPuzzleTimer();
    }
  }

  void _startPuzzleTimer() {
    _puzzleTimer?.cancel();
    _puzzleTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final notifier = ref.read(gameplayViewModelProvider(level).notifier);
      final expired = notifier.tickPuzzleTimer();
      if (expired) {
        _puzzleTimer?.cancel();
        HapticsService().heavyImpact();
        AudioService().playErrorBuzzer();
        _feedbackController.forward(from: 0);
        if (_inSession) _handleTimerExpiry();
      }
    });
  }

  Future<void> _handleTimerExpiry() async {
    final playerId = ref.playerId;
    if (playerId == null) return;
    await ref.read(persistenceProvider).deductHeart(playerId);
    ref.invalidate(playerProgressProvider);
    if (!mounted) return;
    final progress = await ref.read(persistenceProvider).loadProgress(playerId);
    if (progress.hearts <= 0) {
      _update(() => _gameOverActive = true);
    } else {
      Future.delayed(const Duration(milliseconds: 900), () {
        if (!mounted || _gameOverActive) return;
        final notifier = ref.read(gameplayViewModelProvider(level).notifier);
        notifier.resetPuzzleTimer();
        _startPuzzleTimer();
      });
    }
  }

  void _stopPuzzleTimer() {
    _puzzleTimer?.cancel();
  }

  void _onAppPause() {
    _pauseTimer();
    MusicService().pause();
  }

  void _onAppResume() {
    _resumeTimer();
    MusicService().resume();
  }

  void _showTimeUpBanner() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showMaterialBanner(
      MaterialBanner(
        content: const Text("⏰ Time's up!"),
        actions: [
          TextButton(
            onPressed: () =>
                ScaffoldMessenger.of(context).hideCurrentMaterialBanner(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showRunBonusBanner() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('FULL RUN! 🔥 +1 💎'),
        backgroundColor: MiToosaTheme.success,
        duration: Duration(seconds: 4),
      ),
    );
  }

  Future<void> _awardRunBonusDiamond() async {
    final playerId = ref.playerId;
    if (playerId == null) return;
    await ref.read(persistenceProvider).addDiamond(playerId);
    ref.invalidate(playerProgressProvider);
  }
}
