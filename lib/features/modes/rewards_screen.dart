import 'package:flutter/material.dart';

import '../../data/billing_config.dart';
import '../../data/billing_service.dart';
import '../../data/coin_wallet.dart';
import '../../data/cosmetics_store.dart';
import '../../data/season_store.dart';

/// Season reward track and the coin store.
class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key, required this.wallet});
  final CoinWallet wallet;

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  SeasonStore? _season;
  CosmeticsStore? _cosmetics;
  int _coins = 0;
  int _xp = 0;
  final BillingService _billing = buildBillingService();

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final season = await SeasonStore.load();
    final cosmetics = await CosmeticsStore.load();
    final xp = await season.xp();
    final coins = await widget.wallet.balance();
    if (!mounted) return;
    setState(() {
      _season = season;
      _cosmetics = cosmetics;
      _xp = xp;
      _coins = coins;
    });
  }

  Future<void> _claim(int tier) async {
    final coins = await _season!.claim(tier);
    if (coins > 0) await widget.wallet.add(coins);
    await _reload();
  }

  Future<void> _claimPremium(int tier) async {
    final coins = await _season!.claimPremium(tier);
    if (coins > 0) await widget.wallet.add(coins);
    await _reload();
  }

  Future<void> _unlockPremium({bool restore = false}) async {
    final result = restore
        ? await _billing.restore()
        : await _billing.buyPremium();
    if (result == BillingResult.purchased ||
        result == BillingResult.restored) {
      await _season!.setPremium(true);
    }
    if (!mounted) return;
    if (result == BillingResult.unavailable || result == BillingResult.error) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Purchase is not available right now.')),
      );
    }
    await _reload();
  }

  Future<void> _select(Cosmetic item) async {
    final store = _cosmetics!;
    if (!await store.buy(item, widget.wallet)) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Not enough coins.')));
      return;
    }
    await store.equip(item);
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final season = _season;
    final cosmetics = _cosmetics;
    final titles = Theme.of(context).textTheme.titleMedium;
    return Scaffold(
      appBar: AppBar(title: const Text('Rewards')),
      body: season == null || cosmetics == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('🪙 $_coins coins', style: titles),
                const SizedBox(height: 16),
                Text('Season track · $_xp XP this month', style: titles),
                for (var t = 1; t <= SeasonStore.tierCount; t++)
                  ListTile(
                    title: Text('Tier $t · ${t * SeasonStore.xpPerTier} XP'),
                    subtitle: Text('${SeasonStore.rewardForTier(t)} coins'),
                    trailing: season.claimed.contains(t)
                        ? const Text('Claimed')
                        : FilledButton(
                            onPressed: _xp >= t * SeasonStore.xpPerTier
                                ? () => _claim(t)
                                : null,
                            child: const Text('Claim'),
                          ),
                  ),
                if (kPaidSeasonEnabled) ..._premiumSection(season, titles),
                const SizedBox(height: 16),
                Text('Store', style: titles),
                for (final c in CosmeticsStore.catalogue)
                  ListTile(
                    title: Text(c.name),
                    subtitle: Text(
                      cosmetics.owned.contains(c.id)
                          ? 'Owned'
                          : '${c.price} coins',
                    ),
                    trailing: cosmetics.equippedId == c.id
                        ? const Icon(Icons.check_circle)
                        : TextButton(
                            onPressed: () => _select(c),
                            child: Text(
                              cosmetics.owned.contains(c.id) ? 'Use' : 'Buy',
                            ),
                          ),
                  ),
              ],
            ),
    );
  }

  List<Widget> _premiumSection(SeasonStore season, TextStyle? titles) {
    return [
      const SizedBox(height: 16),
      Text('Premium track', style: titles),
      if (!season.isPremium) ...[
        const Text('Double coins on every tier. Free play is never gated.'),
        Row(
          children: [
            FilledButton(
              onPressed: _unlockPremium,
              child: const Text('Unlock premium'),
            ),
            TextButton(
              onPressed: () => _unlockPremium(restore: true),
              child: const Text('Restore purchase'),
            ),
          ],
        ),
      ] else
        for (var t = 1; t <= SeasonStore.tierCount; t++)
          ListTile(
            title: Text('Premium tier $t'),
            subtitle: Text('${SeasonStore.premiumRewardForTier(t)} coins'),
            trailing: season.premiumClaimed.contains(t)
                ? const Icon(Icons.check_circle)
                : TextButton(
                    onPressed: _xp >= t * SeasonStore.xpPerTier
                        ? () => _claimPremium(t)
                        : null,
                    child: const Text('Claim'),
                  ),
          ),
    ];
  }
}
