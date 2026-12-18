import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mitoosa/core/engine/game_mode_engine.dart';
import 'package:mitoosa/core/models/puzzle.dart';
import 'package:mitoosa/data/coin_wallet.dart';
import 'package:mitoosa/data/cosmetics_store.dart';
import 'package:mitoosa/data/season_store.dart';
import 'package:mitoosa/features/modes/mode_play_screen.dart';
import 'package:mitoosa/features/modes/rewards_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeWallet implements CoinWallet {
  FakeWallet(this.coins);
  int coins;

  @override
  Future<int> balance() async => coins;

  @override
  Future<void> add(int amount) async => coins += amount;

  @override
  Future<bool> spend(int amount) async {
    if (coins < amount) return false;
    coins -= amount;
    return true;
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  final dec = DateTime(2026, 12, 17);

  test('season tiers pay once and only when earned', () async {
    final s = await SeasonStore.load();
    expect(await s.claim(1, now: dec), 0);
    await s.addXp(150, now: dec);
    expect(await s.claim(1, now: dec), SeasonStore.rewardForTier(1));
    expect(await s.claim(1, now: dec), 0);
    expect(await s.claim(2, now: dec), 0);
  });

  test('a new month resets season XP and claims', () async {
    final s = await SeasonStore.load();
    await s.addXp(150, now: dec);
    await s.claim(1, now: dec);
    final jan = DateTime(2027, 1, 1);
    expect(await s.xp(now: jan), 0);
    expect(s.claimed, isEmpty);
  });

  test('cosmetics cost coins once and can be equipped', () async {
    final store = await CosmeticsStore.load();
    final ocean = CosmeticsStore.catalogue[2];
    final wallet = FakeWallet(100);
    expect(await store.buy(ocean, wallet), isFalse);
    await store.equip(ocean);
    expect(store.equippedId, 'classic');
    wallet.coins = 200;
    expect(await store.buy(ocean, wallet), isTrue);
    expect(await store.buy(ocean, wallet), isTrue);
    expect(wallet.coins, 50);
    await store.equip(ocean);
    expect(store.equipped.id, 'ocean');
  });

  testWidgets('a used power-up can be bought again with coins', (tester) async {
    final wallet = FakeWallet(30);
    await tester.pumpWidget(
      MaterialApp(
        home: ModePlayScreen(
          mode: GameMode.practice,
          practiceRule: PuzzleRule.mathAddSub,
          wallet: wallet,
        ),
      ),
    );
    await tester.tap(find.text('50/50 ×1'));
    await tester.pump();
    await tester.tap(find.text('50/50 · 20 coins'));
    await tester.pump();
    expect(wallet.coins, 10);
    expect(find.text('50/50 ×1'), findsOneWidget);
  });

  testWidgets('rewards screen lists the track and store', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: RewardsScreen(wallet: FakeWallet(5))),
    );
    await tester.pumpAndSettle();
    expect(find.text('🪙 5 coins'), findsOneWidget);
    expect(find.textContaining('Tier 1'), findsOneWidget);
  });
}
