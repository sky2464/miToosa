import 'dart:math';

/// Daily and weekly missions ported from iToosa (#83). Progress comes from
/// finished game-mode runs; rewards are shown as completion for now because
/// miToosa has no coin economy.
enum MissionCategory {
  solvePuzzles,
  getStreak,
  completeRun,
  noPowerUps,
  perfect,
}

class Mission {
  const Mission({
    required this.id,
    required this.title,
    required this.description,
    required this.target,
    required this.category,
    this.progress = 0,
    this.weekly = false,
  });

  final String id;
  final String title;
  final String description;
  final int target;
  final MissionCategory category;
  final int progress;
  final bool weekly;

  bool get isComplete => progress >= target;

  Mission copyWith({int? progress}) => Mission(
    id: id,
    title: title,
    description: description,
    target: target,
    category: category,
    progress: progress ?? this.progress,
    weekly: weekly,
  );

  Map<String, Object> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'target': target,
    'category': category.name,
    'progress': progress,
    'weekly': weekly,
  };

  factory Mission.fromJson(Map<String, dynamic> j) => Mission(
    id: j['id'] as String,
    title: j['title'] as String,
    description: j['description'] as String,
    target: j['target'] as int,
    category: MissionCategory.values.byName(j['category'] as String),
    progress: j['progress'] as int,
    weekly: j['weekly'] as bool? ?? false,
  );
}

/// What a finished run contributes to missions.
class RunSummary {
  const RunSummary({
    required this.correct,
    required this.bestStreak,
    required this.correctWithoutPowerUps,
    required this.perfect,
  });

  final int correct;
  final int bestStreak;
  final int correctWithoutPowerUps;
  final bool perfect;
}

class MissionEngine {
  const MissionEngine._();

  static const _daily = <(String, String, MissionCategory, int)>[
    ('Puzzle Solver', 'Solve {n} puzzles', MissionCategory.solvePuzzles, 5),
    ('Hot Streak', 'Get a {n}-puzzle streak', MissionCategory.getStreak, 3),
    (
      'Run Starter',
      'Finish {n} game-mode runs',
      MissionCategory.completeRun,
      2,
    ),
    (
      'No Boosts',
      'Solve {n} puzzles with no power-ups',
      MissionCategory.noPowerUps,
      3,
    ),
    (
      'Flawless',
      'Finish {n} perfect daily challenge',
      MissionCategory.perfect,
      1,
    ),
    ('Puzzle Master', 'Solve {n} puzzles', MissionCategory.solvePuzzles, 10),
    ('Streak Builder', 'Get a {n}-puzzle streak', MissionCategory.getStreak, 5),
    (
      'Run Crusher',
      'Finish {n} game-mode runs',
      MissionCategory.completeRun,
      3,
    ),
  ];

  static const _weekly = <(String, String, MissionCategory, int)>[
    (
      'Weekly Warrior',
      'Solve {n} puzzles this week',
      MissionCategory.solvePuzzles,
      40,
    ),
    ('Weekly Streak', 'Get a {n}-puzzle streak', MissionCategory.getStreak, 10),
    (
      'Run Explorer',
      'Finish {n} runs this week',
      MissionCategory.completeRun,
      10,
    ),
    (
      'Pure Brain',
      'Solve {n} puzzles with no power-ups',
      MissionCategory.noPowerUps,
      20,
    ),
  ];

  static String dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static String weekKey(DateTime d) {
    final dayOfYear = d.difference(DateTime(d.year)).inDays;
    return '${d.year}-W${(dayOfYear ~/ 7) + 1}';
  }

  static Mission _build(
    (String, String, MissionCategory, int) t,
    String id,
    bool weekly,
  ) => Mission(
    id: id,
    title: t.$1,
    description: t.$2.replaceAll('{n}', '${t.$4}'),
    target: t.$4,
    category: t.$3,
    weekly: weekly,
  );

  /// Three distinct missions, the same for a given day.
  static List<Mission> dailyMissions(DateTime now) {
    final rng = Random(now.year * 10000 + now.month * 100 + now.day);
    final pool = List.of(_daily)..shuffle(rng);
    final picked = <(String, String, MissionCategory, int)>[];
    for (final t in pool) {
      if (picked.every((p) => p.$3 != t.$3)) picked.add(t);
      if (picked.length == 3) break;
    }
    return [
      for (var i = 0; i < picked.length; i++)
        _build(picked[i], 'daily-${dayKey(now)}-$i', false),
    ];
  }

  static Mission weeklyMission(DateTime now) {
    final rng = Random(
      now.year * 100 + (now.difference(DateTime(now.year)).inDays ~/ 7),
    );
    return _build(
      _weekly[rng.nextInt(_weekly.length)],
      'weekly-${weekKey(now)}',
      true,
    );
  }

  static bool isCurrent(List<Mission> missions, DateTime now) {
    if (missions.isEmpty) return false;
    return missions.every(
      (m) => m.weekly
          ? m.id == 'weekly-${weekKey(now)}'
          : m.id.startsWith('daily-${dayKey(now)}-'),
    );
  }

  static List<Mission> apply(List<Mission> missions, RunSummary run) => [
    for (final m in missions)
      if (m.isComplete)
        m
      else
        m.copyWith(
          progress: min(m.target, switch (m.category) {
            MissionCategory.solvePuzzles => m.progress + run.correct,
            MissionCategory.getStreak => max(m.progress, run.bestStreak),
            MissionCategory.completeRun => m.progress + 1,
            MissionCategory.noPowerUps =>
              m.progress + run.correctWithoutPowerUps,
            MissionCategory.perfect => m.progress + (run.perfect ? 1 : 0),
          }),
        ),
  ];
}
