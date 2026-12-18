import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'coin_wallet.dart';

/// A coin-bought confetti palette (cosmetics catalogue, #90).
class Cosmetic {
  const Cosmetic(this.id, this.name, this.price, this.colors);
  final String id;
  final String name;
  final int price;

  /// Null means the default shape palette.
  final List<Color>? colors;
}

class CosmeticsStore {
  CosmeticsStore(this._prefs);
  final SharedPreferences _prefs;

  static const catalogue = [
    Cosmetic('classic', 'Classic confetti', 0, null),
    Cosmetic('sunset', 'Sunset confetti', 100, [
      Color(0xFFFB923C),
      Color(0xFFEC4899),
      Color(0xFFFACC15),
    ]),
    Cosmetic('ocean', 'Ocean confetti', 150, [
      Color(0xFF22D3EE),
      Color(0xFF3B82F6),
      Color(0xFF34D399),
    ]),
    Cosmetic('gold', 'Gold confetti', 300, [
      Color(0xFFFACC15),
      Color(0xFFFDE68A),
      Color(0xFFF59E0B),
    ]),
  ];

  static Future<CosmeticsStore> load() async =>
      CosmeticsStore(await SharedPreferences.getInstance());

  Set<String> get owned => {
    'classic',
    ...?_prefs.getStringList('cosmetics_owned'),
  };

  String get equippedId => _prefs.getString('cosmetics_equipped') ?? 'classic';

  Cosmetic get equipped => catalogue.firstWhere(
    (c) => c.id == equippedId,
    orElse: () => catalogue.first,
  );

  /// Buys [item] if affordable. Returns true when it is owned afterwards.
  Future<bool> buy(Cosmetic item, CoinWallet wallet) async {
    if (owned.contains(item.id)) return true;
    if (!await wallet.spend(item.price)) return false;
    await _prefs.setStringList('cosmetics_owned', [...owned, item.id]);
    return true;
  }

  Future<void> equip(Cosmetic item) async {
    if (owned.contains(item.id)) {
      await _prefs.setString('cosmetics_equipped', item.id);
    }
  }
}
