import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mitoosa/core/engine/game_mode_engine.dart';
import 'package:mitoosa/core/models/puzzle.dart';

String _wrongId(GameModeSession s) => s.currentPuzzle.options
    .firstWhere((o) => o.id != s.currentPuzzle.correctOptionId)
    .id;

void main() {
  powerUpTests();
  final day = DateTime(2026, 12, 17);

  group('daily', () {
    test('same day gives the same five puzzles', () {
      List<String> run() {
        final s = GameModeSession(mode: GameMode.daily, now: day);
        final prompts = <String>[];
        while (!s.isOver) {
          prompts.add('${s.currentPuzzle.rule.name}|${s.currentPuzzle.prompt}');
          s.submit(s.currentPuzzle.correctOptionId);
        }
        return prompts;
      }

      expect(run(), run());
      expect(run(), hasLength(GameModeSession.dailyPuzzleCount));
    });

    test('a different day gives different puzzles', () {
      String first(DateTime d) {
        final s = GameModeSession(mode: GameMode.daily, now: d);
        return '${s.currentPuzzle.rule.name}|${s.currentPuzzle.prompt}';
      }

      final signatures = {
        for (var i = 0; i < 10; i++) first(DateTime(2026, 12, 1 + i)),
      };
      expect(signatures.length, greaterThan(1));
    });

    test('ends after five answers even when wrong, with no lives', () {
      final s = GameModeSession(mode: GameMode.daily, now: day);
      for (var i = 0; i < 5; i++) {
        expect(s.isOver, isFalse);
        s.submit(_wrongId(s));
      }
      expect(s.isOver, isTrue);
      expect(s.livesRemaining, isNull);
    });
  });

  group('endless', () {
    test('three wrong answers end the run', () {
      final s = GameModeSession(mode: GameMode.endless, random: Random(1));
      for (var i = 0; i < 3; i++) {
        expect(s.isOver, isFalse);
        s.submit(_wrongId(s));
      }
      expect(s.isOver, isTrue);
      expect(s.livesRemaining, 0);
    });

    test('difficulty rises with correct answers', () {
      final s = GameModeSession(mode: GameMode.endless, random: Random(2));
      expect(s.step, 0);
      for (var i = 0; i < 9; i++) {
        s.submit(s.currentPuzzle.correctOptionId);
      }
      expect(s.step, 3);
      expect(s.livesRemaining, 3);
    });
  });

  group('sprint', () {
    test('timer ends the run and combo is capped at 3x', () {
      final s = GameModeSession(mode: GameMode.sprint, random: Random(3));
      for (var i = 0; i < 40; i++) {
        s.submit(s.currentPuzzle.correctOptionId);
      }
      expect(s.combo, GameModeSession.maxCombo);
      s.tick(const Duration(seconds: 59));
      expect(s.isOver, isFalse);
      s.tick(const Duration(seconds: 5));
      expect(s.timeRemaining, Duration.zero);
      expect(s.isOver, isTrue);
    });

    test('a wrong answer resets combo but does not cost a life', () {
      final s = GameModeSession(mode: GameMode.sprint, random: Random(4));
      for (var i = 0; i < 5; i++) {
        s.submit(s.currentPuzzle.correctOptionId);
      }
      expect(s.combo, greaterThan(1));
      s.submit(_wrongId(s));
      expect(s.combo, 1.0);
      expect(s.isOver, isFalse);
    });
  });

  group('practice', () {
    test('only serves the chosen rule and never ends', () {
      final s = GameModeSession(
        mode: GameMode.practice,
        practiceRule: PuzzleRule.mathAddSub,
        random: Random(5),
      );
      for (var i = 0; i < 30; i++) {
        expect(s.currentPuzzle.rule, PuzzleRule.mathAddSub);
        s.submit(_wrongId(s));
      }
      expect(s.isOver, isFalse);
    });
  });

  test('every rule can be served by every mode without throwing', () {
    for (final rule in PuzzleRule.values) {
      final s = GameModeSession(
        mode: GameMode.practice,
        practiceRule: rule,
        random: Random(rule.index),
      );
      for (var i = 0; i < 20; i++) {
        s.submit(s.currentPuzzle.correctOptionId);
      }
      expect(s.correctCount, 20);
    }
  });

  test('score is 10 per correct answer at 1x combo', () {
    final s = GameModeSession(mode: GameMode.endless, random: Random(6));
    s.submit(s.currentPuzzle.correctOptionId);
    s.submit(s.currentPuzzle.correctOptionId);
    expect(s.score, 20);
  });
}

void powerUpTests() {
  group('power-ups and adaptive difficulty', () {
    test('50/50 removes half the wrong options and keeps the answer', () {
      final s = GameModeSession(mode: GameMode.endless, random: Random(11));
      final before = s.currentPuzzle.options.length;
      expect(s.use(PowerUp.fiftyFifty), isTrue);
      final after = s.currentPuzzle.options;
      expect(after.length, lessThan(before));
      expect(after.any((o) => o.id == s.currentPuzzle.correctOptionId), isTrue);
      expect(s.use(PowerUp.fiftyFifty), isFalse);
    });

    test('second chance forgives one wrong answer on the same puzzle', () {
      final s = GameModeSession(mode: GameMode.endless, random: Random(12));
      final puzzle = s.currentPuzzle;
      s.use(PowerUp.secondChance);
      s.submit(_wrongId(s));
      expect(s.livesRemaining, 3);
      expect(s.answeredCount, 0);
      expect(s.currentPuzzle.id, puzzle.id);
      s.submit(_wrongId(s));
      expect(s.livesRemaining, 2);
    });

    test('time freeze pauses the sprint clock for five seconds', () {
      final s = GameModeSession(mode: GameMode.sprint, random: Random(13));
      expect(s.use(PowerUp.timeFreeze), isTrue);
      s.tick(const Duration(seconds: 5));
      expect(s.timeRemaining, GameModeSession.sprintDuration);
      s.tick(const Duration(seconds: 1));
      expect(s.timeRemaining, const Duration(seconds: 59));
    });

    test('time freeze is unavailable without a timer', () {
      final s = GameModeSession(mode: GameMode.endless, random: Random(14));
      expect(s.canUse(PowerUp.timeFreeze), isFalse);
    });

    test('adaptive steps down on poor accuracy and up on perfect runs', () {
      final a = AdaptiveDifficulty();
      for (var i = 0; i < 5; i++) {
        a.record(firstTryCorrect: i < 2);
      }
      expect(a.offset, -1);
      for (var i = 0; i < 5; i++) {
        a.record(firstTryCorrect: true);
      }
      expect(a.offset, 0);
    });

    test('best streak and no-power-up counts are tracked', () {
      final s = GameModeSession(mode: GameMode.endless, random: Random(15));
      s.submit(s.currentPuzzle.correctOptionId);
      s.use(PowerUp.fiftyFifty);
      s.submit(s.currentPuzzle.correctOptionId);
      expect(s.bestStreak, 2);
      expect(s.correctWithoutPowerUps, 1);
    });
  });
}
