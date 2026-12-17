part of '../puzzle_generator.dart';

/// Rules ported from the retired iToosa app (BL-85): rotation, rule
/// discovery, analogies, number sequences, projectile angles, waves and
/// pendulums. All use label-based options so every distractor is distinct.
mixin PuzzleGeneratorIqRules on PuzzleGeneratorSupport {
  Puzzle _buildLabelPuzzle({
    required PuzzleRule rule,
    required String prompt,
    required String answer,
    required List<String> distractorPool,
    required DifficultyParameters difficulty,
    List<ShapeItem> targetItems = const [],
  }) {
    final pool = distractorPool.toSet()..remove(answer);
    final wrong = pool.toList()..shuffle(random);
    final take = min(max(1, difficulty.choiceCount - 1), wrong.length);
    final correctId = _uuid();
    final options = <PuzzleOption>[
      PuzzleOption(id: correctId, items: const [], label: answer),
      for (final label in wrong.take(take))
        PuzzleOption(id: _uuid(), items: const [], label: label),
    ]..shuffle(random);
    return Puzzle(
      id: _uuid(),
      prompt: prompt,
      rule: rule,
      targetItems: targetItems,
      options: options,
      correctOptionId: correctId,
    );
  }

  // ─── rotationMatch ────────────────────────────────────────

  static const _compass = ['↑', '↗', '→', '↘', '↓', '↙', '←', '↖'];

  Puzzle _generateRotationMatch(DifficultyParameters difficulty) {
    final hard = difficulty.shapeCount > 4;
    final step = hard ? 45 : 90;
    final turns = 1 + random.nextInt(hard ? 7 : 3);
    final clockwise = random.nextBool();
    final startIndex = random.nextInt(8 ~/ (step ~/ 45)) * (step ~/ 45);
    final delta = (turns * (step ~/ 45)) * (clockwise ? 1 : -1);
    final endIndex = (startIndex + delta) % 8;
    final shape = [
      Shape.triangle,
      Shape.star,
      Shape.hexagon,
    ][random.nextInt(3)];
    return _buildLabelPuzzle(
      rule: PuzzleRule.rotationMatch,
      prompt:
          'The arrow ${_compass[startIndex]} turns ${turns * step}° '
          '${clockwise ? 'clockwise' : 'counter-clockwise'}. Where does it point?',
      answer: _compass[endIndex],
      distractorPool: hard
          ? _compass
          : [for (var i = 0; i < 8; i += 2) _compass[i]],
      difficulty: difficulty,
      targetItems: [ShapeItem(shape: shape, color: ShapeColor.teal)],
    );
  }

  // ─── ruleDiscovery ────────────────────────────────────────

  Puzzle _generateRuleDiscovery(DifficultyParameters difficulty) {
    final hard = difficulty.shapeCount > 4;
    final kind = random.nextInt(hard ? 4 : 2);
    late int Function(int) f;
    switch (kind) {
      case 0:
        final k = 2 + random.nextInt(6);
        f = (x) => x + k;
      case 1:
        final k = 2 + random.nextInt(3);
        f = (x) => x * k;
      case 2:
        final k = 2 + random.nextInt(3);
        final c = 1 + random.nextInt(4);
        f = (x) => x * k + c;
      default:
        f = (x) => x * x;
    }
    final inputs = <int>{};
    while (inputs.length < 4) {
      inputs.add(2 + random.nextInt(8));
    }
    final xs = inputs.toList();
    final examples = [for (final x in xs.take(3)) '$x → ${f(x)}'].join(',  ');
    return _buildMathPuzzle(
      prompt: 'Find the hidden rule:\n$examples\n${xs[3]} → ?',
      answer: f(xs[3]),
      difficulty: difficulty,
      rule: PuzzleRule.ruleDiscovery,
    );
  }

  // ─── analogyComplete ──────────────────────────────────────

  static const _analogies = <(String, String, String, String)>[
    ('Hot', 'Cold', 'Up', 'Down'),
    ('Day', 'Night', 'Light', 'Dark'),
    ('Bird', 'Fly', 'Fish', 'Swim'),
    ('Eye', 'See', 'Ear', 'Hear'),
    ('Hand', 'Glove', 'Foot', 'Sock'),
    ('Puppy', 'Dog', 'Kitten', 'Cat'),
    ('Three', 'Triangle', 'Four', 'Square'),
    ('Pen', 'Write', 'Knife', 'Cut'),
    ('Seed', 'Tree', 'Egg', 'Bird'),
    ('Sun', 'Day', 'Moon', 'Night'),
    ('Big', 'Small', 'Fast', 'Slow'),
    ('Book', 'Read', 'Song', 'Listen'),
  ];

  Puzzle _generateAnalogyComplete(DifficultyParameters difficulty) {
    final pick = _analogies[random.nextInt(_analogies.length)];
    return _buildLabelPuzzle(
      rule: PuzzleRule.analogyComplete,
      prompt: '${pick.$1} is to ${pick.$2} as ${pick.$3} is to…?',
      answer: pick.$4,
      distractorPool: [for (final a in _analogies) a.$4],
      difficulty: difficulty,
    );
  }

  // ─── numberSequence ───────────────────────────────────────

  Puzzle _generateNumberSequence(DifficultyParameters difficulty) {
    final length = max(4, min(6, difficulty.shapeCount + 1));
    final kinds = difficulty.shapeCount > 4 ? 5 : 2;
    final kind = random.nextInt(kinds);
    final seq = <int>[];
    switch (kind) {
      case 0:
        final start = 1 + random.nextInt(8);
        final step = 2 + random.nextInt(4);
        for (var i = 0; i <= length; i++) {
          seq.add(start + i * step);
        }
      case 1:
        final start = 1 + random.nextInt(3);
        for (var i = 0; i <= length; i++) {
          seq.add(start * (1 << i));
        }
      case 2:
        final offset = random.nextInt(3);
        for (var i = 1; i <= length + 1; i++) {
          seq.add((i + offset) * (i + offset));
        }
      case 3:
        seq.addAll([1, 1]);
        while (seq.length <= length) {
          seq.add(seq[seq.length - 1] + seq[seq.length - 2]);
        }
      default:
        var v = 1 + random.nextInt(3);
        for (var i = 0; i <= length; i++) {
          seq.add(v);
          v += i + 2;
        }
    }
    final answer = seq.last;
    final shown = seq.sublist(0, seq.length - 1).join(', ');
    return _buildMathPuzzle(
      prompt: 'What comes next?\n$shown, ?',
      answer: answer,
      difficulty: difficulty,
      rule: PuzzleRule.numberSequence,
    );
  }

  // ─── trajectoryPredict ────────────────────────────────────

  Puzzle _generateTrajectoryPredict(DifficultyParameters difficulty) {
    final hard = difficulty.shapeCount > 4;
    final angles = [for (var a = 10; a <= 80; a += 5) a];
    final String prompt;
    final int answer;
    if (hard) {
      final a = [15, 20, 25, 30, 35, 40][random.nextInt(6)];
      answer = 90 - a;
      prompt =
          'A ball launched at $a° lands a certain distance away. '
          'Which other angle (same speed) lands it equally far?';
    } else {
      answer = 45;
      prompt =
          'Same launch speed, no air resistance. '
          'Which angle sends the ball farthest?';
    }
    return _buildLabelPuzzle(
      rule: PuzzleRule.trajectoryPredict,
      prompt: prompt,
      answer: '$answer°',
      distractorPool: [for (final a in angles) '$a°'],
      difficulty: difficulty,
      targetItems: const [
        ShapeItem(shape: Shape.circle, color: ShapeColor.orange),
      ],
    );
  }

  // ─── wavePattern ──────────────────────────────────────────

  static const _bars = ['▁', '▂', '▃', '▄', '▅', '▆', '▇', '█'];

  Puzzle _generateWavePattern(DifficultyParameters difficulty) {
    final period = difficulty.shapeCount > 4 ? 6 : 4;
    final low = random.nextInt(2);
    final high = low + (period == 6 ? 4 : 3) + random.nextInt(2);
    // Triangle wave: up to the peak then back down.
    final half = period ~/ 2;
    final cycle = <int>[
      for (var i = 0; i < period; i++)
        i <= half
            ? low + ((high - low) * i / half).round()
            : low + ((high - low) * (period - i) / half).round(),
    ];
    final cycles = 2;
    final seq = [for (var c = 0; c < cycles; c++) ...cycle];
    final shownCount = seq.length + random.nextInt(period - 1);
    final full = [for (var i = 0; i <= shownCount; i++) cycle[i % period]];
    final answer = full.last;
    final shown = full
        .sublist(0, full.length - 1)
        .map((v) => _bars[v])
        .join(' ');
    return _buildLabelPuzzle(
      rule: PuzzleRule.wavePattern,
      prompt: 'The wave repeats. What bar comes next?\n$shown  ?',
      answer: _bars[answer],
      distractorPool: [for (var v = low; v <= high; v++) _bars[v]],
      difficulty: difficulty,
    );
  }

  // ─── pendulumSwing ────────────────────────────────────────

  Puzzle _generatePendulumSwing(DifficultyParameters difficulty) {
    // Period scales with √length: ×4 length → ×2 period.
    final base = 1 + random.nextInt(3); // seconds
    final factor = [2, 3, 4][random.nextInt(difficulty.shapeCount > 4 ? 3 : 1)];
    final answer = base * factor;
    return _buildMathPuzzle(
      prompt:
          'A pendulum swings with a period of $base s. '
          'A string ${factor * factor}× as long gives a period of how many seconds?',
      answer: answer,
      difficulty: difficulty,
      rule: PuzzleRule.pendulumSwing,
      targetOverride: const [
        ShapeItem(shape: Shape.circle, color: ShapeColor.pink),
      ],
    );
  }
}
