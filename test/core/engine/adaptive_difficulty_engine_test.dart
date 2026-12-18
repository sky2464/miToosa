import 'package:flutter_test/flutter_test.dart';
import 'package:mitoosa/core/engine/adaptive_difficulty_engine.dart';

List<Attempt> _attempts(int correct, int total, {double? fraction}) => [
  for (var i = 0; i < total; i++)
    Attempt(
      firstTryCorrect: i < correct,
      answerTime: fraction == null
          ? null
          : Duration(milliseconds: (fraction * 1000).round()),
      timeLimit: fraction == null ? null : const Duration(seconds: 1),
    ),
];

void main() {
  group('AdaptiveDifficultyEngine.delta', () {
    test('needs a minimum number of attempts', () {
      expect(AdaptiveDifficultyEngine.delta(_attempts(0, 4)), 0);
    });

    test('steps down below 60% accuracy', () {
      expect(AdaptiveDifficultyEngine.delta(_attempts(2, 5)), -1);
    });

    test('steps up above 95% accuracy', () {
      expect(AdaptiveDifficultyEngine.delta(_attempts(5, 5)), 1);
    });

    test('holds in the comfortable band without timing data', () {
      expect(AdaptiveDifficultyEngine.delta(_attempts(4, 5)), 0);
    });

    test('fast answers nudge up, slow answers nudge down', () {
      expect(AdaptiveDifficultyEngine.delta(_attempts(4, 5, fraction: 0.3)), 1);
      expect(
        AdaptiveDifficultyEngine.delta(_attempts(4, 5, fraction: 0.9)),
        -1,
      );
      expect(AdaptiveDifficultyEngine.delta(_attempts(4, 5, fraction: 0.6)), 0);
    });

    test('accuracy outranks timing', () {
      expect(
        AdaptiveDifficultyEngine.delta(_attempts(2, 5, fraction: 0.1)),
        -1,
      );
    });
  });
}
