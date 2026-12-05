// ignore_for_file: library_private_types_in_public_api
part of 'gameplay_screen.dart';

/// Header section builder for [GameplayScreen].
extension GameplayHeader on _GameplayScreenState {
  Widget _buildHeader(
    BuildContext context,
    GameplayLevel level,
    GameplayState eng,
  ) {
    final theme = Theme.of(context);
    final maxLevels = widget.track.targetLevelCount;
    final progress = (widget.levelIndex + 1) / maxLevels;

    // Live XP potential (decreases with wrong answers / hint)
    final liveStars = level.stars(
      eng.incorrectAttempts,
      hintUsed: eng.hintUsed,
    );
    final liveXP = ProgressionEngine.computeXP(
      liveStars,
      hintUsed: eng.hintUsed,
    ).clamp(1, 10);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        MiToosaTheme.spacingSm,
        MiToosaTheme.spacingSm,
        MiToosaTheme.spacingMd,
        0,
      ),
      child: Column(
        children: [
          Row(
            children: [
              // S2-03 AC-001: circular glass back button
              Semantics(
                button: true,
                label: 'Back',
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    key: const ValueKey('back_button_circular'),
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.04),
                      border: Border.all(color: AP.glassBorder, width: 1),
                    ),
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: AP.fgSecondary,
                      size: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      widget.track.name,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary.withValues(alpha: 0.6),
                      ),
                    ),
                    if (_inSession)
                      Text(
                        'Puzzle ${_sessionPuzzleIndex + 1} / $_sessionTotalPuzzles',
                        style: theme.textTheme.headlineMedium,
                      )
                    else
                      Text(
                        'Level ${widget.levelIndex + 1}',
                        style: theme.textTheme.headlineMedium,
                      ),
                  ],
                ),
              ),
              // Puzzle countdown timer (visible when difficulty tier is set)
              if (eng.difficultyTier != null)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: CountdownTimerWidget(
                    remainingSeconds: eng.puzzleTimeRemaining,
                    totalSeconds: eng.difficultyTier!.seconds,
                    size: 38,
                  ),
                ),
              // Live XP potential (visible when in difficulty session)
              if (eng.difficultyTier != null)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: liveXP >= 8
                          ? MiToosaTheme.success.withValues(alpha: 0.12)
                          : liveXP >= 5
                          ? MiToosaTheme.warning.withValues(alpha: 0.12)
                          : MiToosaTheme.error.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(
                        MiToosaTheme.radiusSm,
                      ),
                    ),
                    child: Text(
                      '$liveXP XP',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: liveXP >= 8
                            ? MiToosaTheme.success
                            : liveXP >= 5
                            ? MiToosaTheme.warning
                            : MiToosaTheme.error,
                      ),
                    ),
                  ),
                ),
              // Score badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(MiToosaTheme.radiusSm),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.bolt,
                      size: 18,
                      color: theme.colorScheme.secondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${eng.score}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              // Reopen how-to-play
              IconButton(
                key: const ValueKey('how_to_play_reopen'),
                onPressed: () {
                  final tutorial = ContentProvider().tutorials.forTrack(
                    widget.track.id,
                  );
                  if (tutorial == null) return;
                  HowToPlayModal.show(
                    context,
                    track: widget.track,
                    tutorial: tutorial,
                    helpMode: true,
                    onStart: () => Navigator.of(context).pop(),
                  );
                },
                icon: Icon(
                  Icons.help_outline_rounded,
                  color: theme.colorScheme.primary.withValues(alpha: 0.6),
                  size: 22,
                ),
                tooltip: 'How to play',
              ),
            ],
          ),
          const SizedBox(height: MiToosaTheme.spacingSm),
          // S2-03 AC-001: 5-dot progress strip (replaces linear bar)
          DotProgressStrip(progress: progress),
        ],
      ),
    );
  }
}
