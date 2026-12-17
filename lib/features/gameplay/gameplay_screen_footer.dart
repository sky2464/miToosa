// ignore_for_file: library_private_types_in_public_api
part of 'gameplay_screen.dart';

/// Bottom CTA and footer builders for [GameplayScreen].
extension GameplayFooter on _GameplayScreenState {
  Widget _buildBottomCta(
    BuildContext context,
    GameplayLevel level,
    GameplayState eng,
  ) {
    final progressAsync = ref.watch(playerProgressProvider);
    final hearts = progressAsync.maybeWhen(
      data: (p) => p.hearts,
      orElse: () => 5,
    );
    final hintAvailable = level.hint != null && !eng.hintUsed && hearts > 0;
    final canSubmit = _pendingOption != null && !_animatingTransition;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        MiToosaTheme.spacingLg,
        0,
        MiToosaTheme.spacingLg,
        MiToosaTheme.spacingMd,
      ),
      child: Row(
        children: [
          GhostButton(
            key: const ValueKey('hint_ghost_button'),
            semanticsLabel: 'Hint',
            onPressed: () {
              if (!hintAvailable) {
                if (hearts <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Not enough hearts – use a 💎 or play a lower level',
                      ),
                    ),
                  );
                }
                return;
              }
              _useHint(hearts);
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.lightbulb_outline_rounded,
                  size: 16,
                  color: hintAvailable ? null : const Color(0xFF6B7280),
                ),
                const SizedBox(width: 6),
                const Text('Hint'),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: PrimaryButton(
              key: const ValueKey('submit_primary_button'),
              semanticsLabel: 'Submit answer',
              fullWidth: true,
              glow: canSubmit,
              onPressed: canSubmit
                  ? () => _handleOptionTap(_pendingOption!, level)
                  : null,
              child: const Text('Submit'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context, GameplayState eng) {
    final theme = Theme.of(context);
    if (!eng.phase.isCompleted) return const SizedBox.shrink();

    final stars = eng.level.stars(
      eng.incorrectAttempts,
      hintUsed: eng.hintUsed,
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(
        MiToosaTheme.spacingLg,
        MiToosaTheme.spacingMd,
        MiToosaTheme.spacingLg,
        MiToosaTheme.spacingLg,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(MiToosaTheme.radiusXl),
        ),
        boxShadow: MiToosaTheme.shadowSubtle,
      ),
      child: Row(
        children: [
          // Stars
          Row(
            children: List.generate(5, (i) {
              return Icon(
                i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
                color: i < stars
                    ? MiToosaTheme.warning
                    : theme.colorScheme.primary.withValues(alpha: 0.2),
                size: 32,
              );
            }),
          ),
          const Spacer(),
          // XP (stars-based, max 10)
          Text(
            '+${ProgressionEngine.computeXP(stars, hintUsed: eng.hintUsed)} XP',
            style: theme.textTheme.headlineMedium?.copyWith(
              color: theme.colorScheme.secondary,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}
