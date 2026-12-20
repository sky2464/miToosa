import 'package:flutter_test/flutter_test.dart';
import 'package:mitoosa/data/billing_config.dart';
import 'package:mitoosa/data/billing_service.dart';
import 'package:mitoosa/data/season_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final now = DateTime(2026, 12, 20);

  test('paid season flag is off by default', () {
    expect(kPaidSeasonEnabled, isFalse);
  });

  test('disabled billing is unavailable', () async {
    final b = buildBillingService(enabled: false);
    expect(await b.isAvailable(), isFalse);
    expect(await b.buyPremium(), BillingResult.unavailable);
  });

  test('premium claim needs premium, XP, and pays once', () async {
    SharedPreferences.setMockInitialValues({});
    final s = await SeasonStore.load();
    await s.addXp(100, now: now);
    expect(await s.claimPremium(1, now: now), 0);
    await s.setPremium(true);
    expect(await s.claimPremium(2, now: now), 0);
    expect(await s.claimPremium(1, now: now), 40);
    expect(await s.claimPremium(1, now: now), 0);
  });

  test('premium survives a new season but claims reset', () async {
    SharedPreferences.setMockInitialValues({});
    final s = await SeasonStore.load();
    await s.setPremium(true);
    await s.addXp(100, now: now);
    await s.claimPremium(1, now: now);
    final next = DateTime(2027, 1, 5);
    await s.addXp(100, now: next);
    expect(s.isPremium, isTrue);
    expect(await s.claimPremium(1, now: next), 40);
  });
}
