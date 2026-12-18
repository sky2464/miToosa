import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mitoosa/core/analytics/analytics_sink.dart';
import 'package:mitoosa/core/engine/game_mode_engine.dart';
import 'package:mitoosa/data/free_game_gate.dart';
import 'package:mitoosa/data/telemetry_event.dart';
import 'package:mitoosa/features/modes/mode_play_screen.dart';
import 'package:mitoosa/features/modes/mode_select_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Gate implements FreeGameGate {
  _Gate(this.allow);
  final bool allow;
  int calls = 0;
  @override
  Future<bool> consume() async {
    calls++;
    return allow;
  }
}

class _Sink implements AnalyticsSink {
  final events = <TelemetryEvent>[];
  @override
  Future<void> track(TelemetryEvent event) async => events.add(event);
}

Future<void> _pump(WidgetTester tester, _Gate gate) async {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  await tester.pumpWidget(MaterialApp(home: ModeSelectScreen(gate: gate)));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('endless is blocked when no free games remain', (tester) async {
    final gate = _Gate(false);
    await _pump(tester, gate);
    await tester.tap(find.text(GameMode.endless.title));
    await tester.pumpAndSettle();
    expect(gate.calls, 1);
    expect(find.textContaining('No free games left'), findsOneWidget);
    expect(find.byType(ModePlayScreen), findsNothing);
  });

  testWidgets('endless starts and charges one game when allowed', (
    tester,
  ) async {
    final gate = _Gate(true);
    await _pump(tester, gate);
    await tester.tap(find.text(GameMode.endless.title));
    await tester.pumpAndSettle();
    expect(gate.calls, 1);
    expect(find.byType(ModePlayScreen), findsOneWidget);
  });

  testWidgets('daily never charges a free game', (tester) async {
    final gate = _Gate(false);
    await _pump(tester, gate);
    await tester.tap(find.text(GameMode.daily.title));
    await tester.pumpAndSettle();
    expect(gate.calls, 0);
    expect(find.byType(ModePlayScreen), findsOneWidget);
  });

  testWidgets('practice never charges a free game', (tester) async {
    final gate = _Gate(false);
    await _pump(tester, gate);
    await tester.tap(find.text(GameMode.practice.title));
    await tester.pumpAndSettle();
    await tester.tap(
      find
          .descendant(
            of: find.byType(DraggableScrollableSheet),
            matching: find.byType(ListTile),
          )
          .at(1),
    );
    await tester.pumpAndSettle();
    expect(gate.calls, 0);
    expect(find.byType(ModePlayScreen), findsOneWidget);
  });

  testWidgets('a run reports mode_start to analytics', (tester) async {
    final sink = _Sink();
    await tester.pumpWidget(
      MaterialApp(
        home: ModePlayScreen(mode: GameMode.endless, analytics: sink),
      ),
    );
    expect(sink.events.map((e) => e.name), ['mode_start']);
  });
}
