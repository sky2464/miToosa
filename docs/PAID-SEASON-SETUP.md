# Paid season track setup (#89, BL-05)

The code is in place but off by default (`--dart-define=PAID_SEASON=true`).

## App Store Connect
1. Agreements, Tax, and Banking: accept the Paid Applications agreement and add bank and tax info.
2. Monetization, In-App Purchases: create a **Non-Consumable** product with the product ID you
   choose (for example `com.chicademy.mitoosa.premium_season`), set price and localization,
   and add a review screenshot.
3. Create a Sandbox tester (Users and Access) for testing on device.

## Google Play Console
1. Set up a payments profile and merchant account.
2. Monetize, In-app products: create a **managed product** with the same product ID, set price, activate.
3. Upload a build to an internal testing track and add license testers.

## In the app
- Set `kPremiumSeasonProductId` in `lib/data/billing_config.dart`.
- iOS: add the **In-App Purchase** capability to the Runner target.
- Build with `--dart-define=PAID_SEASON=true`.

## Known limits
- The entitlement is stored on the device and verified by the store response only.
  Add server-side receipt validation before relying on it for revenue reporting.
- Season price and grace period are still open decisions; price is set in the stores.
