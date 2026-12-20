import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import 'billing_config.dart';

/// Result of a purchase or restore attempt.
enum BillingResult { purchased, restored, cancelled, unavailable, error }

abstract class BillingService {
  /// True when the store is reachable and the product can be bought.
  Future<bool> isAvailable();

  /// Localised price string for the premium pass, or null if unknown.
  Future<String?> priceLabel();

  Future<BillingResult> buyPremium();
  Future<BillingResult> restore();
}

class NoopBillingService implements BillingService {
  const NoopBillingService();
  @override
  Future<bool> isAvailable() async => false;
  @override
  Future<String?> priceLabel() async => null;
  @override
  Future<BillingResult> buyPremium() async => BillingResult.unavailable;
  @override
  Future<BillingResult> restore() async => BillingResult.unavailable;
}

/// App Store / Google Play implementation using `in_app_purchase`.
/// Purchases are verified only on the client for now; add server-side receipt
/// validation before treating the entitlement as revenue-critical.
class StoreBillingService implements BillingService {
  StoreBillingService([InAppPurchase? iap])
    : _iap = iap ?? InAppPurchase.instance;
  final InAppPurchase _iap;

  Future<ProductDetails?> _product() async {
    final r = await _iap.queryProductDetails({kPremiumSeasonProductId});
    return r.productDetails.isEmpty ? null : r.productDetails.first;
  }

  @override
  Future<bool> isAvailable() async {
    try {
      return await _iap.isAvailable() && await _product() != null;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<String?> priceLabel() async => (await _product())?.price;

  Future<BillingResult> _await(Future<void> Function() start) async {
    final done = Completer<BillingResult>();
    late StreamSubscription<List<PurchaseDetails>> sub;
    sub = _iap.purchaseStream.listen(
      (updates) async {
        for (final p in updates) {
          if (p.productID != kPremiumSeasonProductId) continue;
          if (p.status == PurchaseStatus.pending) continue;
          if (p.pendingCompletePurchase) await _iap.completePurchase(p);
          if (done.isCompleted) continue;
          done.complete(switch (p.status) {
            PurchaseStatus.purchased => BillingResult.purchased,
            PurchaseStatus.restored => BillingResult.restored,
            PurchaseStatus.canceled => BillingResult.cancelled,
            _ => BillingResult.error,
          });
        }
      },
      onError: (Object e) {
        if (!done.isCompleted) done.complete(BillingResult.error);
      },
    );
    try {
      await start();
      return await done.future.timeout(
        const Duration(minutes: 5),
        onTimeout: () => BillingResult.error,
      );
    } catch (e) {
      debugPrint('Billing failed: $e');
      return BillingResult.error;
    } finally {
      await sub.cancel();
    }
  }

  @override
  Future<BillingResult> buyPremium() async {
    final product = await _product();
    if (product == null) return BillingResult.unavailable;
    return _await(
      () async => _iap.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: product),
      ),
    );
  }

  @override
  Future<BillingResult> restore() => _await(_iap.restorePurchases);
}

BillingService buildBillingService({bool? enabled}) =>
    (enabled ?? kPaidSeasonEnabled)
    ? StoreBillingService()
    : const NoopBillingService();
