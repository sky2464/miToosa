import 'persistence_provider.dart';

/// Charges one free game for starting an endless or sprint run (BL-56 AC-004).
/// Practice and daily runs never use it. Faked in tests.
abstract class FreeGameGate {
  /// Takes one game from today's allowance. Returns false, changing nothing,
  /// when none are left.
  Future<bool> consume();
}

class ProgressFreeGameGate implements FreeGameGate {
  ProgressFreeGameGate(this._persistence, this._playerId, {this.onChanged});

  final IPersistenceProvider _persistence;
  final String _playerId;
  final void Function()? onChanged;

  @override
  Future<bool> consume() async {
    final ok = await _persistence.consumeFreeGame(_playerId, DateTime.now());
    if (ok) onChanged?.call();
    return ok;
  }
}
