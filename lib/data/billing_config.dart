/// The paid season track (#89, BL-05) is off until the product exists in
/// App Store Connect and Play Console. Enable with
/// `--dart-define=PAID_SEASON=true`.
const bool kPaidSeasonEnabled = bool.fromEnvironment('PAID_SEASON');

/// Placeholder store product ID (non-consumable). Use the same ID in both
/// stores, or split it per platform here. See docs/PAID-SEASON-SETUP.md.
const String kPremiumSeasonProductId = 'REPLACE_ME_premium_season_pass';
