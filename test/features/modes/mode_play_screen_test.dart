import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mitoosa/core/engine/game_mode_engine.dart';
import 'package:mitoosa/core/models/puzzle.dart';
import 'package:mitoosa/data/mode_scores.dart';
import 'package:mitoosa/features/modes/mode_play_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  wideLayoutTests();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('practice screen shows prompt, options and counts answers', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ModePlayScreen(
          mode: GameMode.practice,
          practiceRule: PuzzleRule.mathAddSub,
        ),
      ),
    );
    expect(find.textContaining('What is'), findsOneWidget);
    expect(find.text('0 correct'), findsOneWidget);
    await tester.tap(find.byType(OutlinedButton).first);
    await tester.pump();
    expect(find.byType(OutlinedButton), findsWidgets);
  });

  testWidgets('endless run ends after three wrong answers', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ModePlayScreen(mode: GameMode.endless)),
    );
    // Wrong answers are unknowable from the UI, so tap options until the
    // results page appears (guaranteed within a bounded number of taps).
    for (var i = 0; i < 60 && find.text('Done').evaluate().isEmpty; i++) {
      await tester.tap(find.byType(OutlinedButton).first);
      await tester.pump();
    }
    expect(find.text('Done'), findsOneWidget);
  });

  testWidgets('50/50 chip removes options and is then disabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ModePlayScreen(
          mode: GameMode.practice,
          practiceRule: PuzzleRule.mathAddSub,
        ),
      ),
    );
    final before = tester.widgetList(find.byType(OutlinedButton)).length;
    await tester.tap(find.textContaining('50/50'));
    await tester.pump();
    expect(
      tester.widgetList(find.byType(OutlinedButton)).length,
      lessThan(before),
    );
    expect(find.text('50/50 ×0'), findsOneWidget);
  });

  test('ModeScores keeps the best score and daily completion', () async {
    final scores = await ModeScores.load();
    expect(await scores.record(GameMode.endless, 50), isTrue);
    expect(await scores.record(GameMode.endless, 30), isFalse);
    expect(scores.best(GameMode.endless), 50);
    final day = DateTime(2026, 12, 17);
    expect(scores.dailyDone(now: day), isFalse);
    await scores.record(GameMode.daily, 20, now: day);
    expect(scores.dailyDone(now: day), isTrue);
    expect(scores.dailyDone(now: DateTime(2026, 12, 18)), isFalse);
  });
}

void wideLayoutTests() {
  testWidgets('wide screens keep answers close to the question', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(
      const MaterialApp(
        home: ModePlayScreen(
          mode: GameMode.practice,
          practiceRule: PuzzleRule.mathAddSub,
        ),
      ),
    );
    final question = tester.getBottomLeft(find.textContaining('What is'));
    final answer = tester.getTopLeft(find.byType(OutlinedButton).first);
    expect(answer.dy - question.dy, lessThan(200));
    expect(tester.takeException(), isNull);
  });
}
