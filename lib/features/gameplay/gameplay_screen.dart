import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/dev_flags.dart';
import '../../core/models/gameplay_level.dart';
import '../../core/engine/gameplay_engine.dart';
import '../../core/engine/progression_engine.dart';
import '../../core/models/puzzle.dart';
import '../../core/models/shape_item.dart';
import '../../core/content_provider.dart';
import '../../widgets/shape_renderer.dart';
import 'game_over_overlay.dart';
import 'session_complete_overlay.dart';
import '../../core/audio_service.dart';
import '../../core/haptics_service.dart';
import '../../core/music_service.dart';
import '../../data/player_progress_provider.dart';
import '../../theme/design_system.dart';
import '../../theme/design_tokens.dart';
import '../../widgets/countdown_timer_widget.dart';
import '../../widgets/dot_progress_strip.dart';
import '../../widgets/feedback_toast.dart';
import '../../widgets/ghost_button.dart';
import '../../widgets/how_to_play_modal.dart';
import '../../widgets/tutorial/tutorial_objective_strip.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/run_timer_overlay.dart';
import '../auth/auth_provider.dart';
import '../../data/active_session_repository.dart';
import '../../widgets/free_games_depleted_sheet.dart';
import '../progression/free_games_controller.dart';
import 'gameplay_view_model.dart';

part 'gameplay_screen_timers.dart';
part 'gameplay_screen_header.dart';
part 'gameplay_screen_options.dart';
part 'gameplay_screen_footer.dart';
part 'gameplay_screen_session.dart';

class GameplayScreen extends ConsumerStatefulWidget {
  final TrackDefinition track;
  final int levelIndex;

  /// When true the screen starts a timed run covering [runTotalLevels] levels.
  final bool isRunMode;
  final int runTotalLevels;

  /// Optional difficulty tier selected by the user before entering gameplay.
  final DifficultyTier? initialDifficulty;

  const GameplayScreen({
    super.key,
    required this.track,
    required this.levelIndex,
    this.isRunMode = false,
    this.runTotalLevels = 0,
    this.initialDifficulty,
    this.sessionStartLevelIndex = -1,
    this.sessionXP = 0,
  });

  /// -1 means free-play (no session). ≥0 is the level index where the session started.
  final int sessionStartLevelIndex;

  /// Accumulated XP from earlier puzzles in the current session.
  final int sessionXP;

  @override
  ConsumerState<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends ConsumerState<GameplayScreen>
    with TickerProviderStateMixin {
  late GameplayLevel level;
  bool _animatingTransition = false;
  bool _gameOverActive = false;
  PuzzleOption? _pendingOption;
  bool _sessionCompleteActive = false;
  int _sessionCompleteXP = 0;
  late AnimationController _entryController;
  late AnimationController _feedbackController;
  late Animation<double> _feedbackScale;
  Timer? _runTimer;
  Timer? _puzzleTimer;
  Duration _runTotalTime = Duration.zero;
  DateTime _levelStartTime = DateTime.now();
  late final AppLifecycleListener _lifecycleListener;

  bool get _inSession => widget.sessionStartLevelIndex >= 0;

  /// 0-based index of the current puzzle within the session.
  int get _sessionPuzzleIndex =>
      _inSession ? widget.levelIndex - widget.sessionStartLevelIndex : 0;

  /// Total number of puzzles in this session (capped at puzzlesPerSession).
  int get _sessionTotalPuzzles => _inSession
      ? min(
          ContentProvider.puzzlesPerSession,
          widget.track.targetLevelCount - widget.sessionStartLevelIndex,
        )
      : 1;

  @override
  void initState() {
    super.initState();
    level = ContentProvider().buildLevelForTrack(
      widget.track,
      widget.levelIndex,
    );

    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _feedbackController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _feedbackScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _feedbackController, curve: Curves.elasticOut),
    );

    _lifecycleListener = AppLifecycleListener(
      onPause: _onAppPause,
      onResume: _onAppResume,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _levelStartTime = DateTime.now();
      ref.read(gameplayViewModelProvider(level).notifier).start();
      _entryController.forward();
      if (widget.initialDifficulty != null) {
        ref
            .read(gameplayViewModelProvider(level).notifier)
            .setDifficultyTier(widget.initialDifficulty!);
        _startPuzzleTimer();
      }
      if (widget.isRunMode && widget.runTotalLevels > 0) {
        _runTotalTime = Duration(minutes: widget.runTotalLevels);
        ref
            .read(gameplayViewModelProvider(level).notifier)
            .startRun(widget.runTotalLevels);
        _startRunTimer();
      }
    });
  }

  /// setState passthrough so extension parts avoid protected-member access.
  void _update(VoidCallback fn) => setState(fn);

  @override
  void dispose() {
    _runTimer?.cancel();
    _puzzleTimer?.cancel();
    _lifecycleListener.dispose();
    _entryController.dispose();
    _feedbackController.dispose();
    MusicService().stop();
    super.dispose();
  }

  Future<void> _handleOptionTap(
    PuzzleOption option,
    GameplayLevel level,
  ) async {
    final state = ref.read(gameplayViewModelProvider(level));
    if (state.phase.isCompleted || _animatingTransition) return;

    final isCorrect = option.id == level.puzzle.correctOptionId;
    if (isCorrect) {
      HapticsService().mediumImpact();
      AudioService().playSuccessPop();
    } else {
      HapticsService().heavyImpact();
      AudioService().playErrorBuzzer();
    }

    ref.read(gameplayViewModelProvider(level).notifier).selectOption(option.id);
    _feedbackController.forward(from: 0);

    if (isCorrect && mounted) {
      // Grace period: pause timer immediately to prevent ticking during transition
      if (widget.initialDifficulty != null) {
        _stopPuzzleTimer();
        ref.read(gameplayViewModelProvider(level).notifier).pausePuzzleTimer();
      }
      await _saveProgress();
      if (widget.isRunMode) {
        final bonus = ref
            .read(gameplayViewModelProvider(level).notifier)
            .completeLevel();
        if (bonus) {
          _showRunBonusBanner();
          await _awardRunBonusDiamond();
        }
      }
      setState(() => _animatingTransition = true);

      // Compute XP earned this puzzle for session accumulation
      final state2 = ref.read(gameplayViewModelProvider(level));
      final stars = level.stars(
        state2.incorrectAttempts,
        hintUsed: state2.hintUsed,
      );
      final earnedXP = ProgressionEngine.computeXP(
        stars,
        hintUsed: state2.hintUsed,
      );
      final newSessionXP = widget.sessionXP + earnedXP;

      Future.delayed(const Duration(milliseconds: 1200), () {
        if (!mounted) return;
        // Session complete: last puzzle in session
        if (_inSession && _sessionPuzzleIndex + 1 >= _sessionTotalPuzzles) {
          _clearActiveSession();
          setState(() {
            _sessionCompleteActive = true;
            _sessionCompleteXP = newSessionXP;
          });
          return;
        }
        // Track end (free-play or session end aligns with track end)
        if (widget.levelIndex + 1 >= widget.track.targetLevelCount) {
          Navigator.pop(context);
          return;
        }
        _persistSessionAdvance(widget.levelIndex + 1, newSessionXP);
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (c, a1, a2) => GameplayScreen(
              track: widget.track,
              levelIndex: widget.levelIndex + 1,
              isRunMode: widget.isRunMode,
              runTotalLevels: widget.runTotalLevels,
              initialDifficulty: widget.initialDifficulty,
              sessionStartLevelIndex: widget.sessionStartLevelIndex,
              sessionXP: newSessionXP,
            ),
            transitionsBuilder: (c, anim, a2, child) =>
                FadeTransition(opacity: anim, child: child),
            transitionDuration: const Duration(milliseconds: 400),
          ),
        );
      });
    }
  }

  Future<void> _useHint(int hearts) async {
    final used = ref
        .read(gameplayViewModelProvider(level).notifier)
        .useHint(hearts: hearts);
    if (!used) return;

    // Deduct heart in persistence
    final playerId = ref.playerId;
    if (playerId != null) {
      await ref.read(persistenceProvider).deductHeart(playerId);
      ref.invalidate(playerProgressProvider);
    }

    // Show hint in bottom sheet
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(MiToosaTheme.radiusLg),
        ),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(MiToosaTheme.spacingLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.lightbulb_rounded,
                  color: MiToosaTheme.warning,
                  size: 22,
                ),
                const SizedBox(width: 8),
                Text('Hint', style: Theme.of(context).textTheme.headlineMedium),
              ],
            ),
            const SizedBox(height: MiToosaTheme.spacingMd),
            Text(
              level.hint ?? '',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: MiToosaTheme.spacingLg),
          ],
        ),
      ),
    );
  }

  Future<void> _saveProgress() async {
    // Dev unlock must never turn into real progress or rewards (BL-57 AC-007).
    if (DevFlags.unlockAll) return;
    final playerId = ref.playerId;
    if (playerId == null) return;
    final levelId = '${widget.track.id}_${widget.levelIndex}';
    final state = ref.read(gameplayViewModelProvider(level));
    final stars = level.stars(
      state.incorrectAttempts,
      hintUsed: state.hintUsed,
    );

    await ref
        .read(persistenceProvider)
        .updateProgress(
          playerId,
          (progress) => progress.commitLevelResult(
            levelId: levelId,
            levelIndex: widget.levelIndex,
            stars: stars,
            hintUsed: state.hintUsed,
            timeSeconds: DateTime.now().difference(_levelStartTime).inSeconds,
            difficultyName: widget.initialDifficulty?.name,
          ),
        );

    // Refresh global progress provider so UI (world map / header) shows updated XP
    ref.invalidate(playerProgressProvider);
  }

  @override
  Widget build(BuildContext context) {
    // Fire dopamine toast exactly once when phase transitions to Completed.
    ref.listen(gameplayViewModelProvider(level), (prev, next) {
      final wasCompleted = prev?.phase.isCompleted ?? false;
      if (!wasCompleted && next.phase.isCompleted) {
        final stars = level.stars(
          next.incorrectAttempts,
          hintUsed: next.hintUsed,
        );
        final earnedXP = ProgressionEngine.computeXP(
          stars,
          hintUsed: next.hintUsed,
        );
        final headline = stars >= 4
            ? 'Perfect!'
            : stars >= 2
            ? 'Nice!'
            : 'Got it';
        FeedbackToast.show(
          context,
          headline: headline,
          amount: '+$earnedXP XP',
          icon: Icons.auto_awesome_rounded,
        );
      }
    });

    final state = ref.watch(gameplayViewModelProvider(level));
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  theme.scaffoldBackgroundColor,
                  theme.colorScheme.primary.withValues(alpha: 0.05),
                  theme.scaffoldBackgroundColor,
                ],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // ─── Run timer bar ─────────────────────────────
                  if (widget.isRunMode)
                    RunTimerOverlay(
                      timeRemaining: state.runTimeRemaining,
                      totalTime: _runTotalTime,
                    ),
                  // ─── Header ──────────────────────────────────
                  _buildHeader(context, level, state),
                  // ─── Scrollable Content ──────────────────────
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: MiToosaTheme.spacingLg,
                      ),
                      child: Column(
                        children: [
                          const SizedBox(height: MiToosaTheme.spacingMd),
                          if (ContentProvider().tutorials.forTrack(
                                widget.track.id,
                              ) !=
                              null)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: MiToosaTheme.spacingSm,
                              ),
                              child: TutorialObjectiveStrip(
                                objective: ContentProvider().tutorials
                                    .forTrack(widget.track.id)!
                                    .objectiveTemplate,
                                livePrompt: level.puzzle.prompt,
                              ),
                            ),
                          // Prompt
                          Text(
                            level.puzzle.prompt,
                            style: theme.textTheme.displayMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: MiToosaTheme.spacingLg),
                          // Target shapes
                          _buildTargetArea(context, level),
                          const SizedBox(height: MiToosaTheme.spacingMd),
                          // Feedback
                          if (state.feedback != null)
                            ScaleTransition(
                              scale: _feedbackScale,
                              child: _buildFeedback(context, state),
                            ),
                          const SizedBox(height: MiToosaTheme.spacingLg),
                          // Options
                          _buildOptions(context, level, state, screenWidth),
                          const SizedBox(height: MiToosaTheme.spacingXxl),
                        ],
                      ),
                    ),
                  ),
                  // ─── Bottom CTAs ─────────────────────────────
                  if (!state.phase.isCompleted)
                    _buildBottomCta(context, level, state),
                  // ─── Footer ─────────────────────────────────
                  _buildFooter(context, state),
                ],
              ),
            ),
          ),
          // ─── Game over overlay ───────────────────────────
          if (_gameOverActive)
            GameOverOverlay(
              puzzlesCompleted: _sessionPuzzleIndex,
              sessionTotalPuzzles: _sessionTotalPuzzles,
              sessionXP: widget.sessionXP,
              onRetry: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => GameplayScreen(
                      track: widget.track,
                      levelIndex: widget.sessionStartLevelIndex,
                      initialDifficulty: widget.initialDifficulty,
                      sessionStartLevelIndex: widget.sessionStartLevelIndex,
                      sessionXP: 0,
                    ),
                  ),
                );
              },
              onBackToTrack: () {
                _clearActiveSession();
                Navigator.pop(context);
              },
            ),
          // ─── Session complete overlay ─────────────────────
          if (_sessionCompleteActive)
            SessionCompleteOverlay(
              puzzlesCompleted: _sessionTotalPuzzles,
              sessionXP: _sessionCompleteXP,
              hasNextLevel:
                  widget.levelIndex + 1 < widget.track.targetLevelCount,
              onNextLevel: _startAnotherGame,
              onBackToTrack: () => Navigator.pop(context),
            ),
        ],
      ),
    );
  }
}
