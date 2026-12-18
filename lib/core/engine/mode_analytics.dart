import '../../data/telemetry_event.dart';
import 'game_mode_engine.dart';

/// BL-43 event builders for the game-mode layer (BL-56 task 6.1).
///
/// Pure functions so event names and properties are tested in one place.
/// Properties never include puzzle content or personal data.
class ModeAnalytics {
  const ModeAnalytics._();

  static TelemetryEvent modeStart(GameMode mode, {DateTime? at}) =>
      TelemetryEvent(
        name: 'mode_start',
        timestamp: (at ?? DateTime.now()).toUtc(),
        properties: {'mode': mode.name},
      );

  static TelemetryEvent modeEnd(
    GameMode mode, {
    required int score,
    required int correct,
    required int answered,
    DateTime? at,
  }) => TelemetryEvent(
    name: 'mode_end',
    timestamp: (at ?? DateTime.now()).toUtc(),
    properties: {
      'mode': mode.name,
      'score': score,
      'correct': correct,
      'answered': answered,
    },
  );

  static TelemetryEvent missionComplete({
    required String missionId,
    required int coins,
    DateTime? at,
  }) => TelemetryEvent(
    name: 'mission_complete',
    timestamp: (at ?? DateTime.now()).toUtc(),
    properties: {'mission_id': missionId, 'coins': coins},
  );
}
