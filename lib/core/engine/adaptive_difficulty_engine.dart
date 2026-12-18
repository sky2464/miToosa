/// Pure adaptive-difficulty rules (BL-56 task 5.1, issue #86).
///
/// No clock and no global RNG: callers pass in what happened. Every
/// threshold is a named constant so balance changes are one-line edits.
class Attempt {
  const Attempt({
    required this.firstTryCorrect,
    this.answerTime,
    this.timeLimit,
  });

  /// Whether the puzzle was solved on the first try without help.
  final bool firstTryCorrect;

  /// How long the player took. Null when the mode has no per-puzzle timer.
  final Duration? answerTime;

  /// The time allowed for the puzzle. Null when untimed.
  final Duration? timeLimit;

  /// Answer time as a fraction of the limit, or null when unknown.
  double? get timeFraction {
    final t = answerTime;
    final limit = timeLimit;
    if (t == null || limit == null || limit <= Duration.zero) return null;
    return t.inMilliseconds / limit.inMilliseconds;
  }
}

class AdaptiveDifficultyEngine {
  const AdaptiveDifficultyEngine._();

  /// Below this first-try accuracy the difficulty steps down.
  static const double lowAccuracy = 0.6;

  /// Above this first-try accuracy the difficulty steps up.
  static const double highAccuracy = 0.95;

  /// Average answer time under this share of the limit nudges up.
  static const double fastTimeFraction = 0.4;

  /// Average answer time over this share of the limit nudges down.
  static const double slowTimeFraction = 0.85;

  /// Fewest attempts needed before any change is suggested.
  static const int minAttempts = 5;

  /// Returns -1, 0 or +1: how to move the difficulty step.
  ///
  /// Accuracy decides first. When accuracy is in the comfortable band the
  /// average answer time nudges the step, so quick solvers get harder
  /// puzzles and slow ones get easier puzzles.
  static int delta(List<Attempt> attempts) {
    if (attempts.length < minAttempts) return 0;
    final correct = attempts.where((a) => a.firstTryCorrect).length;
    final accuracy = correct / attempts.length;
    if (accuracy < lowAccuracy) return -1;
    if (accuracy > highAccuracy) return 1;
    final fractions = [
      for (final a in attempts)
        if (a.timeFraction != null) a.timeFraction!,
    ];
    if (fractions.isEmpty) return 0;
    final avg = fractions.reduce((a, b) => a + b) / fractions.length;
    if (avg < fastTimeFraction) return 1;
    if (avg > slowTimeFraction) return -1;
    return 0;
  }
}
