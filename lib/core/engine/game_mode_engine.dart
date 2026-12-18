import 'dart:math';

import 'adaptive_difficulty_engine.dart';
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

/// Per-run helpers (iToosa power-ups, #84). Each run grants one of each;
/// more can be bought with coins.
enum PowerUp { fiftyFifty, secondChance, timeFreeze }

extension PowerUpInfo on PowerUp {
  int get cost => switch (this) {
    PowerUp.fiftyFifty => 20,
    PowerUp.secondChance => 25,
    PowerUp.timeFreeze => 15,
  };

  String get title => switch (this) {
    PowerUp.fiftyFifty => '50/50',
    PowerUp.secondChance => 'Second chance',
    PowerUp.timeFreeze => 'Time freeze',
  };
}

/// Per-run adaptive difficulty (#86). Collects a window of attempts and asks
/// [AdaptiveDifficultyEngine] how to move the difficulty offset.
class AdaptiveDifficulty {
  AdaptiveDifficulty({this.window = AdaptiveDifficultyEngine.minAttempts});

  final int window;
  final List<Attempt> _recent = [];
  int offset = 0;

  void record({
    required bool firstTryCorrect,
    Duration? answerTime,
    Duration? timeLimit,
  }) {
    _recent.add(
      Attempt(
        firstTryCorrect: firstTryCorrect,
        answerTime: answerTime,
        timeLimit: timeLimit,
      ),
    );
    if (_recent.length < window) return;
    offset = (offset + AdaptiveDifficultyEngine.delta(_recent)).clamp(-3, 6);
    _recent.clear();
  }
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

  final Map<PowerUp, int> powerUps = {
    PowerUp.fiftyFifty: 1,
    PowerUp.secondChance: 1,
    PowerUp.timeFreeze: 1,
  };
  bool secondChanceArmed = false;
  Duration freezeRemaining = Duration.zero;
  int powerUpsUsed = 0;

  /// Correct/incorrect per answered puzzle, in order (daily share text).
  final List<bool> results = [];
  int bestStreak = 0;
  int correctWithoutPowerUps = 0;
  bool _usedPowerUpThisPuzzle = false;
  final AdaptiveDifficulty adaptive = AdaptiveDifficulty();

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
    GameMode.practice => max(0, correctCount ~/ 5 + adaptive.offset),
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

  /// Adds one [p] after it has been paid for.
  void grant(PowerUp p) => powerUps[p] = (powerUps[p] ?? 0) + 1;

  /// Whether [p] can be used right now.
  bool canUse(PowerUp p) {
    if ((powerUps[p] ?? 0) <= 0 || isOver) return false;
    return switch (p) {
      PowerUp.fiftyFifty => _current.options.length > 2,
      PowerUp.secondChance => !secondChanceArmed,
      PowerUp.timeFreeze =>
        timeRemaining != null && freezeRemaining == Duration.zero,
    };
  }

  /// Spends [p]; returns false when it is unavailable.
  bool use(PowerUp p) {
    if (!canUse(p)) return false;
    powerUps[p] = powerUps[p]! - 1;
    powerUpsUsed++;
    _usedPowerUpThisPuzzle = true;
    switch (p) {
      case PowerUp.fiftyFifty:
        final wrong =
            _current.options
                .where((o) => o.id != _current.correctOptionId)
                .toList()
              ..shuffle(_random);
        final drop = wrong.take(wrong.length ~/ 2).map((o) => o.id).toSet();
        _current = Puzzle(
          id: _current.id,
          prompt: _current.prompt,
          rule: _current.rule,
          targetItems: _current.targetItems,
          options: [
            for (final o in _current.options)
              if (!drop.contains(o.id)) o,
          ],
          correctOptionId: _current.correctOptionId,
        );
      case PowerUp.secondChance:
        secondChanceArmed = true;
      case PowerUp.timeFreeze:
        freezeRemaining = const Duration(seconds: 5);
    }
    return true;
  }

  /// Records the player's answer. Returns true when it was correct.
  bool submit(String optionId, {Duration? answerTime, Duration? timeLimit}) {
    if (isOver) return false;
    final correct = _current.validateAnswer(optionId);
    if (!correct && secondChanceArmed) {
      // Second chance: retry the same puzzle with no penalty.
      secondChanceArmed = false;
      return false;
    }
    answeredCount++;
    results.add(correct);
    adaptive.record(
      firstTryCorrect: correct && !_usedPowerUpThisPuzzle,
      answerTime: answerTime,
      timeLimit: timeLimit,
    );
    if (correct) {
      correctCount++;
      if (!_usedPowerUpThisPuzzle) correctWithoutPowerUps++;
      streak++;
      bestStreak = max(bestStreak, streak);
      score += (10 * combo).round();
      if (mode == GameMode.sprint) {
        combo = min(maxCombo, 1.0 + streak * 0.1);
      }
    } else {
      streak = 0;
      combo = 1.0;
      if (livesRemaining != null) livesRemaining = livesRemaining! - 1;
    }
    secondChanceArmed = false;
    _usedPowerUpThisPuzzle = false;
    if (!isOver) _current = _next();
    return correct;
  }

  /// Advances the sprint clock. No-op for modes without a timer.
  void tick(Duration elapsed) {
    final t = timeRemaining;
    if (t == null) return;
    if (freezeRemaining > Duration.zero) {
      final rest = freezeRemaining - elapsed;
      freezeRemaining = rest < Duration.zero ? Duration.zero : rest;
      return;
    }
    final left = t - elapsed;
    timeRemaining = left < Duration.zero ? Duration.zero : left;
  }
}
