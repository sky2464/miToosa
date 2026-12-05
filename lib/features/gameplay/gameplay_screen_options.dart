// ignore_for_file: library_private_types_in_public_api
part of 'gameplay_screen.dart';

/// Target area, feedback and option-card builders for [GameplayScreen].
extension GameplayOptions on _GameplayScreenState {
  /// Rules where color can carry information the player needs. For these we
  /// draw a color code on each shape and describe options to screen readers
  /// (color names + shapes: the same information sighted players see, never
  /// the correctness of an option).
  bool _colorSensitive(Puzzle puzzle) => const {
    PuzzleRule.colorPattern,
    PuzzleRule.findMissing,
    PuzzleRule.sequenceNext,
    PuzzleRule.matchIdentical,
    PuzzleRule.oddOneOut,
  }.contains(puzzle.rule);

  String _describeItems(List<ShapeItem> items) =>
      items.map((i) => i.description).join(', ');

  Widget _buildTargetArea(BuildContext context, GameplayLevel level) {
    final theme = Theme.of(context);
    return AnimatedBuilder(
      animation: _entryController,
      builder: (context, child) {
        return Transform.scale(
          scale: 0.8 + (0.2 * _entryController.value),
          child: Opacity(opacity: _entryController.value, child: child),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(MiToosaTheme.spacingLg),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(MiToosaTheme.radiusXl),
          border: Border.all(
            color: theme.colorScheme.primary.withValues(alpha: 0.1),
            width: 2,
          ),
          boxShadow: MiToosaTheme.shadowElevated,
        ),
        child: Semantics(
          container: true,
          label: _colorSensitive(level.puzzle)
              ? 'Target: ${_describeItems(level.puzzle.targetItems)}'
              : null,
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: MiToosaTheme.spacingMd,
            runSpacing: MiToosaTheme.spacingMd,
            children: level.puzzle.targetItems
                .map(
                  (item) => ShapeRenderer(
                    item: item,
                    size: 44,
                    showColorCode: _colorSensitive(level.puzzle),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildFeedback(BuildContext context, GameplayState eng) {
    final theme = Theme.of(context);
    final isCompleted = eng.phase.isCompleted;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: MiToosaTheme.spacingLg,
        vertical: MiToosaTheme.spacingMd,
      ),
      decoration: BoxDecoration(
        color: (isCompleted ? MiToosaTheme.success : MiToosaTheme.warning)
            .withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(MiToosaTheme.radiusMd),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isCompleted ? Icons.celebration_rounded : Icons.replay_rounded,
            color: isCompleted ? MiToosaTheme.success : MiToosaTheme.warning,
          ),
          const SizedBox(width: MiToosaTheme.spacingSm),
          Flexible(
            child: Text(
              eng.feedback!.message,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                color: isCompleted
                    ? MiToosaTheme.success
                    : MiToosaTheme.warning,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptions(
    BuildContext context,
    GameplayLevel level,
    GameplayState eng,
    double screenWidth,
  ) {
    final options = level.puzzle.options;
    final isTextBased = options.any((o) => o.label != null);

    if (isTextBased) {
      return _buildTextOptions(context, level, eng, options);
    }

    return Wrap(
      spacing: MiToosaTheme.spacingMd,
      runSpacing: MiToosaTheme.spacingMd,
      alignment: WrapAlignment.center,
      children: options.asMap().entries.map((entry) {
        final index = entry.key;
        final option = entry.value;
        return _buildOptionCard(
          context,
          option,
          level,
          eng,
          index,
          screenWidth,
        );
      }).toList(),
    );
  }

  Widget _buildTextOptions(
    BuildContext context,
    GameplayLevel level,
    GameplayState eng,
    List<PuzzleOption> options,
  ) {
    final theme = Theme.of(context);
    return Column(
      children: options.asMap().entries.map((entry) {
        final option = entry.value;
        final isSelected = eng.phase.isCompleted
            ? eng.selectedOptionId == option.id
            : _pendingOption?.id == option.id;
        final isCorrect = option.id == level.puzzle.correctOptionId;
        final isCompleted = eng.phase.isCompleted;

        Color bgColor = theme.colorScheme.surface;
        Color borderColor = theme.colorScheme.primary.withValues(alpha: 0.1);

        if (isCompleted && isCorrect) {
          bgColor = MiToosaTheme.success.withValues(alpha: 0.12);
          borderColor = MiToosaTheme.success;
        } else if (isCompleted && isSelected && !isCorrect) {
          bgColor = MiToosaTheme.error.withValues(alpha: 0.12);
          borderColor = MiToosaTheme.error;
        } else if (isSelected) {
          borderColor = theme.colorScheme.primary;
        }

        final hint = isCompleted
            ? (isCorrect ? 'Correct answer' : 'Incorrect answer')
            : null;
        return Padding(
          padding: const EdgeInsets.only(bottom: MiToosaTheme.spacingSm),
          child: Semantics(
            button: true,
            label: option.label ?? '',
            hint: hint,
            child: GestureDetector(
              onTap: isCompleted
                  ? null
                  : () => _update(() => _pendingOption = option),
              child: AnimatedContainer(
                duration: MiToosaAccessibility.motionDuration(
                  context,
                  const Duration(milliseconds: 250),
                ),
                width: double.infinity,
                constraints: MiToosaAccessibility.minTouchTargetConstraints,
                padding: const EdgeInsets.symmetric(
                  horizontal: MiToosaTheme.spacingLg,
                  vertical: MiToosaTheme.spacingMd,
                ),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(MiToosaTheme.radiusMd),
                  border: Border.all(color: borderColor, width: 2.5),
                ),
                child: Center(
                  child: Text(
                    option.label ?? '',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildOptionCard(
    BuildContext context,
    PuzzleOption option,
    GameplayLevel level,
    GameplayState eng,
    int index,
    double screenWidth,
  ) {
    final theme = Theme.of(context);
    final isSelected = eng.phase.isCompleted
        ? eng.selectedOptionId == option.id
        : _pendingOption?.id == option.id;
    final isCorrect = option.id == level.puzzle.correctOptionId;
    final isCompleted = eng.phase.isCompleted;

    Color borderColor = theme.colorScheme.primary.withValues(alpha: 0.08);
    Color bgColor = theme.colorScheme.surface;

    if (isCompleted && isCorrect) {
      borderColor = MiToosaTheme.success;
      bgColor = MiToosaTheme.success.withValues(alpha: 0.08);
    } else if (isCompleted && isSelected && !isCorrect) {
      borderColor = MiToosaTheme.error;
      bgColor = MiToosaTheme.error.withValues(alpha: 0.08);
    } else if (isSelected && !isCompleted) {
      borderColor = theme.colorScheme.primary;
    }

    final cardWidth =
        (screenWidth - MiToosaTheme.spacingLg * 2 - MiToosaTheme.spacingMd) / 2;
    final cardHint = isCompleted
        ? (isCorrect ? 'Correct answer' : 'Incorrect answer')
        : null;

    // S2-03 AC-003: cyan glow border + 1.02× scale on selected, glass-card recipe
    final preCompletionSelected = isSelected && !isCompleted;
    if (preCompletionSelected) {
      borderColor = AP.cyan;
    }

    return Semantics(
      button: true,
      label: _colorSensitive(level.puzzle)
          ? 'Option ${index + 1}: ${_describeItems(option.items)}'
          : 'Option ${index + 1}',
      hint: cardHint,
      child: GestureDetector(
        onTap: isCompleted
            ? null
            : () => _update(() => _pendingOption = option),
        child: AnimatedContainer(
          duration: MiToosaAccessibility.motionDuration(
            context,
            const Duration(milliseconds: 200),
          ),
          curve: Curves.easeOut,
          width: cardWidth.clamp(120.0, 200.0),
          constraints: MiToosaAccessibility.minTouchTargetConstraints,
          transform: Matrix4.diagonal3Values(
            preCompletionSelected ? 1.02 : 1.0,
            preCompletionSelected ? 1.02 : 1.0,
            1.0,
          ),
          padding: const EdgeInsets.all(MiToosaTheme.spacingMd),
          decoration: BoxDecoration(
            color: preCompletionSelected ? AP.glassFill : bgColor,
            borderRadius: BorderRadius.circular(MiToosaTheme.radiusLg),
            border: Border.all(color: borderColor, width: 3),
            boxShadow: [
              if (preCompletionSelected)
                BoxShadow(
                  color: AP.cyan.withValues(alpha: 0.45),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                )
              else if (borderColor !=
                  theme.colorScheme.primary.withValues(alpha: 0.08))
                BoxShadow(
                  color: borderColor.withValues(alpha: 0.25),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                )
              else
                ...MiToosaTheme.shadowCard,
            ],
          ),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: option.items
                .map(
                  (item) => ShapeRenderer(
                    item: item,
                    size: 28,
                    showColorCode: _colorSensitive(level.puzzle),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
}
