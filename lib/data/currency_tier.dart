/// Tiered currency progression: Silver → Gold → Diamond.
///
/// Tiers are purely cosmetic status indicators based on lifetime coin earnings.
enum CurrencyTier {
  silver('Silver', 0),
  gold('Gold', 1000),
  diamond('Diamond', 5000);

  const CurrencyTier(this.displayName, this.minCoins);

  final String displayName;
  final int minCoins;

  /// Returns the highest tier that [totalCoins] qualifies for.
  static CurrencyTier tierForCoins(int totalCoins) {
    if (totalCoins >= CurrencyTier.diamond.minCoins) {
      return CurrencyTier.diamond;
    }
    if (totalCoins >= CurrencyTier.gold.minCoins) return CurrencyTier.gold;
    return CurrencyTier.silver;
  }
}
