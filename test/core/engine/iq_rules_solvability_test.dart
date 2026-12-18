import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mitoosa/core/engine/puzzle_generator.dart';
import 'package:mitoosa/core/models/puzzle.dart';

/// BL-57 task 2.1: an independent solvability check for the seven rules
/// ported from iToosa. Each solver re-derives the answer from the puzzle
/// text alone and shares no code with the generators.
const _seeds = 1000;

const _compass = ['↑', '↗', '→', '↘', '↓', '↙', '←', '↖'];
const _bars = ['▁', '▂', '▃', '▄', '▅', '▆', '▇', '█'];

const _analogies = {
  'Hot|Cold|Up': 'Down',
  'Day|Night|Light': 'Dark',
  'Bird|Fly|Fish': 'Swim',
  'Eye|See|Ear': 'Hear',
  'Hand|Glove|Foot': 'Sock',
  'Puppy|Dog|Kitten': 'Cat',
  'Three|Triangle|Four': 'Square',
  'Pen|Write|Knife': 'Cut',
  'Seed|Tree|Egg': 'Bird',
  'Sun|Day|Moon': 'Night',
  'Big|Small|Fast': 'Slow',
  'Book|Read|Song': 'Listen',
};

String _label(Puzzle p, String id) =>
    p.options.firstWhere((o) => o.id == id).label!;

/// Returns the answer label an independent solver derives, or throws when
/// the puzzle is ambiguous or unparseable.
String _solve(Puzzle p) {
  switch (p.rule) {
    case PuzzleRule.rotationMatch:
      final m = RegExp(
        r'The arrow (\S) turns (\d+)° (counter-clockwise|clockwise)',
      ).firstMatch(p.prompt)!;
      final start = _compass.indexOf(m.group(1)!);
      final steps = int.parse(m.group(2)!) ~/ 45;
      final sign = m.group(3) == 'clockwise' ? 1 : -1;
      return _compass[(start + sign * steps) % 8];
    case PuzzleRule.ruleDiscovery:
      final pairs = RegExp(r'(\d+) → (\d+)')
          .allMatches(p.prompt)
          .map((m) => (int.parse(m.group(1)!), int.parse(m.group(2)!)))
          .toList();
      final query = int.parse(
        RegExp(r'(\d+) → \?').firstMatch(p.prompt)!.group(1)!,
      );
      final known = pairs.take(3).toList();
      final candidates = <int Function(int)>[
        for (var k = 1; k <= 9; k++) (x) => x + k,
        for (var k = 2; k <= 9; k++) (x) => x * k,
        for (var k = 2; k <= 4; k++)
          for (var c = 1; c <= 4; c++) (x) => x * k + c,
        (x) => x * x,
      ];
      final answers = {
        for (final f in candidates)
          if (known.every((e) => f(e.$1) == e.$2)) f(query),
      };
      if (answers.length != 1) throw StateError('ambiguous rule: $answers');
      return '${answers.single}';
    case PuzzleRule.analogyComplete:
      final m = RegExp(
        r'(\w+) is to (\w+) as (\w+) is to',
      ).firstMatch(p.prompt)!;
      return _analogies['${m.group(1)}|${m.group(2)}|${m.group(3)}']!;
    case PuzzleRule.numberSequence:
      final seq = RegExp(r'\d+')
          .allMatches(p.prompt.split('\n').last)
          .map((m) => int.parse(m.group(0)!))
          .toList();
      final d = [for (var i = 1; i < seq.length; i++) seq[i] - seq[i - 1]];
      final nexts = <int>{};
      if (d.toSet().length == 1) nexts.add(seq.last + d.first); // arithmetic
      if (seq.every((v) => v > 0) &&
          [
                for (var i = 1; i < seq.length; i++) seq[i] / seq[i - 1],
              ].toSet().length ==
              1) {
        nexts.add((seq.last * (seq[1] / seq[0])).round()); // geometric
      }
      final roots = seq.map((v) => sqrt(v)).toList();
      if (roots.every((r) => r == r.roundToDouble())) {
        nexts.add(pow(roots.last + 1, 2).toInt()); // squares
      }
      if (seq.length > 2 &&
          [
            for (var i = 2; i < seq.length; i++)
              seq[i] == seq[i - 1] + seq[i - 2],
          ].every((x) => x)) {
        nexts.add(seq.last + seq[seq.length - 2]); // fibonacci
      }
      final d2 = [for (var i = 1; i < d.length; i++) d[i] - d[i - 1]];
      if (d2.isNotEmpty && d2.toSet().length == 1) {
        nexts.add(seq.last + d.last + d2.first); // growing gaps
      }
      if (nexts.length != 1) throw StateError('ambiguous sequence: $nexts');
      return '${nexts.single}';
    case PuzzleRule.trajectoryPredict:
      final angle = RegExp(r'launched at (\d+)°').firstMatch(p.prompt);
      return angle == null ? '45°' : '${90 - int.parse(angle.group(1)!)}°';
    case PuzzleRule.wavePattern:
      final shown = p.prompt
          .split('\n')
          .last
          .replaceAll('?', '')
          .split(' ')
          .where((s) => s.isNotEmpty)
          .map(_bars.indexOf)
          .toList();
      for (var period = 2; period <= shown.length ~/ 2; period++) {
        var ok = true;
        for (var i = period; i < shown.length; i++) {
          if (shown[i] != shown[i - period]) ok = false;
        }
        if (ok) return _bars[shown[shown.length - period]];
      }
      throw StateError('no period found');
    case PuzzleRule.pendulumSwing:
      final m = RegExp(
        r'period of (\d+) s\. A string (\d+)×',
      ).firstMatch(p.prompt)!;
      final ratio = sqrt(int.parse(m.group(2)!));
      return '${int.parse(m.group(1)!) * ratio.round()}';
    default:
      throw ArgumentError('not an iToosa rule: ${p.rule}');
  }
}

void main() {
  const rules = [
    PuzzleRule.rotationMatch,
    PuzzleRule.ruleDiscovery,
    PuzzleRule.analogyComplete,
    PuzzleRule.numberSequence,
    PuzzleRule.trajectoryPredict,
    PuzzleRule.wavePattern,
    PuzzleRule.pendulumSwing,
  ];

  for (final rule in rules) {
    test('$rule is solvable and unambiguous for $_seeds seeds', () {
      for (var seed = 0; seed < _seeds; seed++) {
        for (final shapeCount in [3, 6]) {
          final p = PuzzleGenerator(Random(seed)).generate(
            rule: rule,
            difficulty: DifficultyParameters(shapeCount: shapeCount),
          );
          // Non-color cue (BL-47): every answer carries text, none rely on
          // color, and these rules have no animation to reduce.
          expect(
            p.options.every((o) => (o.label ?? '').isNotEmpty),
            isTrue,
            reason: 'option without a text label, seed $seed',
          );
          final labels = [for (final o in p.options) o.label];
          expect(
            labels.toSet().length,
            labels.length,
            reason: 'duplicate options, seed $seed',
          );
          expect(
            _label(p, p.correctOptionId),
            _solve(p),
            reason: '$rule seed $seed shapeCount $shapeCount\n${p.prompt}',
          );
        }
      }
    });
  }
}
