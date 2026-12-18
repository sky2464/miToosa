import 'persistence_provider.dart';

/// Coin balance operations for the game-mode economy. Backed by the player's
/// saved progress; faked in tests.
abstract class CoinWallet {
  Future<int> balance();
  Future<void> add(int amount);

  /// Returns false, changing nothing, when the balance is too low.
  Future<bool> spend(int amount);
}

class ProgressCoinWallet implements CoinWallet {
  ProgressCoinWallet(this._persistence, this._playerId, {this.onChanged});

  final IPersistenceProvider _persistence;
  final String _playerId;
  final void Function()? onChanged;

  @override
  Future<int> balance() async =>
      (await _persistence.loadProgress(_playerId)).coins;

  @override
  Future<void> add(int amount) async {
    await _persistence.updateProgress(_playerId, (p) => p.addCoins(amount));
    onChanged?.call();
  }

  @override
  Future<bool> spend(int amount) async {
    final ok = await _persistence.updateProgress(
      _playerId,
      (p) => p.spendCoins(amount),
    );
    if (ok) onChanged?.call();
    return ok;
  }
}
