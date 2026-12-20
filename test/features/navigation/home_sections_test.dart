import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mitoosa/core/content_provider.dart';
import 'package:mitoosa/core/models/puzzle.dart';
import 'package:mitoosa/data/player_progress.dart';
import 'package:mitoosa/features/navigation/widgets/home_sections.dart';

TrackDefinition _track(String id, {int levels = 3}) => TrackDefinition(
  id: id,
  name: id,
  subtitle: '',
  rule: PuzzleRule.values.first,
  targetLevelCount: levels,
);

void main() {
  final now = DateTime(2026, 12, 20, 9);

  group('xpToday', () {
    test('counts only same-day XP', () {
      final p = PlayerProgress(playerId: 'p')
        ..dailyXP = 40
        ..dailyXPDate = DateTime(2026, 12, 20);
      expect(xpToday(p, now), 40);
      p.dailyXPDate = DateTime(2026, 12, 19);
      expect(xpToday(p, now), 0);
      p.dailyXPDate = null;
      expect(xpToday(p, now), 0);
    });
  });

  group('playedLastSevenDays', () {
    test('marks played days oldest first, today last', () {
      final p = PlayerProgress(
        playerId: 'p',
        playHistory: [DateTime(2026, 12, 20, 8), DateTime(2026, 12, 18)],
      );
      expect(playedLastSevenDays(p, now), [
        false,
        false,
        false,
        false,
        true,
        false,
        true,
      ]);
    });
  });

  group('recommendedTrack', () {
    final tracks = [_track('a'), _track('b'), _track('c')];

    test('prefers the in-progress track with most levels cleared', () {
      final p = PlayerProgress(
        playerId: 'p',
        levelStars: {'a_1': 3, 'b_1': 2, 'b_2': 1},
      );
      expect(recommendedTrack(p, tracks)?.id, 'b');
    });

    test('falls back to first unplayed track', () {
      final p = PlayerProgress(playerId: 'p', levelStars: {'a_1': 3});
      expect(recommendedTrack(p, tracks)?.id, 'a');
      final fresh = PlayerProgress(playerId: 'p');
      expect(recommendedTrack(fresh, tracks)?.id, 'a');
    });

    test('null when every track is complete', () {
      final p = PlayerProgress(
        playerId: 'p',
        levelStars: {
          for (final t in ['a', 'b', 'c'])
            for (var i = 1; i <= 3; i++) '${t}_$i': 3,
        },
      );
      expect(recommendedTrack(p, tracks), isNull);
    });
  });

  test('skillBreakdown averages cleared levels per category', () {
    final tracks = [
      TrackDefinition(
        id: 'a',
        name: 'a',
        subtitle: '',
        rule: PuzzleRule.values.first,
        category: 'Memory',
        targetLevelCount: 4,
      ),
      TrackDefinition(
        id: 'b',
        name: 'b',
        subtitle: '',
        rule: PuzzleRule.values.first,
        category: 'logic',
        targetLevelCount: 4,
      ),
    ];
    final p = PlayerProgress(playerId: 'p', levelStars: {'a_1': 3, 'a_2': 1});
    final data = skillBreakdown(p, tracks);
    expect(data['memory'], 0.5);
    expect(data['logic'], 0.0);
  });

  testWidgets('goal card and week strip render without overflow', (
    tester,
  ) async {
    final p = PlayerProgress(playerId: 'p')
      ..dailyXP = 100
      ..dailyXPDate = now
      ..playHistory = [now];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              DailyGoalCard(progress: p, now: now),
              WeekStrip(progress: p, now: now),
            ],
          ),
        ),
      ),
    );
    expect(find.text('Daily goal reached'), findsOneWidget);
    expect(find.text('1/7 days'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
