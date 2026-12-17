import 'dart:math';

import 'puzzle_generator.dart';
import '../models/puzzle.dart';

/// Standalone play modes ported from iToosa (#80–82, #94). They sit beside
/// the track campaign and never touch campaign progress or free games.
enum GameMode { daily, endless, sprint, practice }

extension GameModeInfo on GameMode {
  String get title => switch (this) {
    GameMode.daily => 'Daily challenge',
    GameMode.endless => 'Endless',
    GameMode.sprint => 'Timed sprint',
    GameMode.practice => 'Practice',
  };

  String get description => switch (this) {
    GameMode.daily => 'Five puzzles, the same for everyone today.',
    GameMode.endless => 'Three lives. Puzzles get harder as you go.',
    GameMode.sprint => '60 seconds. Build a combo for bonus points.',
    GameMode.practice => 'Drill one puzzle type. No lives, no timer.',
  };
}

/// Deterministic seed for a calendar day: same day, same daily puzzles.
int dailySeed(DateTime date) => date.year * 10000 + date.month * 100 + date.day;

/// One run of a [GameMode]. Pure logic: the UI feeds it answers and ticks.
class GameModeSession {
  GameModeSession({
    required this.mode,
    this.practiceRule,
    DateTime? now,
    Random? random,
  }) : assert(
         mode != GameMode.practice || practiceRule != null,
         'practice needs a rule',
       ),
       _random =
           random ??
           (mode == GameMode.daily
               ? Random(dailySeed(now ?? DateTime.now()))
               : Random()),
       livesRemaining = mode == GameMode.endless ? startingLives : null,
       timeRemaining = mode == GameMode.sprint ? sprintDuration : null {
    _generator = PuzzleGenerator(_random);
    _current = _next();
  }

  static const int startingLives = 3;
  static const int dailyPuzzleCount = 5;
  static const Duration sprintDuration = Duration(seconds: 60);
  static const double maxCombo = 3.0;

  /// Difficulty step used for each of the five daily puzzles.
  static const List<int> dailySteps = [0, 0, 2, 2, 4];

  final GameMode mode;
  final PuzzleRule? practiceRule;
  final Random _random;
  late final PuzzleGenerator _generator;

  int? livesRemaining;
  Duration? timeRemaining;
  int score = 0;
  int correctCount = 0;
  int answeredCount = 0;
  int streak = 0;
  double combo = 1.0;

  late Puzzle _current;
  Puzzle get currentPuzzle => _current;

  bool get isOver {
    if (mode == GameMode.daily && answeredCount >= dailyPuzzleCount) {
      return true;
    }
    if (livesRemaining != null && livesRemaining! <= 0) return true;
    if (timeRemaining != null && timeRemaining! <= Duration.zero) return true;
    return false;
  }

  /// Difficulty step: grows with correct answers in endless/sprint, follows
  /// the fixed ramp in daily, and a gentle ramp in practice.
  int get step => switch (mode) {
    GameMode.daily => dailySteps[answeredCount.clamp(0, dailyPuzzleCount - 1)],
    GameMode.endless => correctCount ~/ 3,
    GameMode.sprint => 2 + correctCount ~/ 4,
    GameMode.practice => correctCount ~/ 5,
  };

  static DifficultyParameters difficultyForStep(int step) =>
      DifficultyParameters(
        shapeCount: (3 + step).clamp(3, 10),
        colorCount: (2 + step ~/ 2).clamp(2, 8),
        choiceCount: (3 + step ~/ 3).clamp(3, 6),
      );

  PuzzleRule _ruleForNext() {
    if (mode == GameMode.practice) return practiceRule!;
    return PuzzleRule.values[_random.nextInt(PuzzleRule.values.length)];
  }

  Puzzle _next() => _generator.generate(
    rule: _ruleForNext(),
    difficulty: difficultyForStep(step),
  );

  /// Records the player's answer. Returns true when it was correct.
  bool submit(String optionId) {
    if (isOver) return false;
    final correct = _current.validateAnswer(optionId);
    answeredCount++;
    if (correct) {
      correctCount++;
      streak++;
      score += (10 * combo).round();
      if (mode == GameMode.sprint) {
        combo = min(maxCombo, 1.0 + streak * 0.1);
      }
    } else {
      streak = 0;
      combo = 1.0;
      if (livesRemaining != null) livesRemaining = livesRemaining! - 1;
    }
    if (!isOver) _current = _next();
    return correct;
  }

  /// Advances the sprint clock. No-op for modes without a timer.
  void tick(Duration elapsed) {
    final t = timeRemaining;
    if (t == null) return;
    final left = t - elapsed;
    timeRemaining = left < Duration.zero ? Duration.zero : left;
  }
}
