// Mobile/desktop implementation moved from purchase_service.dart
import 'dart:async';

import 'package:in_app_purchase/in_app_purchase.dart';

import 'stats_service.dart';

class PurchaseService {
  static const String premiumMonthlyId = 'premium_monthly';
  static const String proMonthlyId = 'pro_monthly';

  final StatsService _stats;
  final void Function() _onPremiumChanged;
  final void Function() _onStateChanged;

  final InAppPurchase _iap = InAppPurchase.instance;

  StreamSubscription<List<PurchaseDetails>>? _sub;

  bool isAvailable = false;
  bool isLoading = false;
  String? lastError;

  ProductDetails? premiumProduct;
  ProductDetails? proProduct;

  PurchaseService({
    required StatsService stats,
    required void Function() onPremiumChanged,
    required void Function() onStateChanged,
  })  : _stats = stats,
        _onPremiumChanged = onPremiumChanged,
        _onStateChanged = onStateChanged;

  String get premiumPriceText => premiumProduct?.price ?? '299 TL / month';
  String get proPriceText => proProduct?.price ?? '599 TL / month';

  Future<void> init() async {
    lastError = null;
    isAvailable = await _iap.isAvailable();

    _sub ??= _iap.purchaseStream.listen(
      _onPurchaseUpdates,
      onError: (Object e) {
        lastError = 'Purchase error';
        isLoading = false;
        _onStateChanged();
      },
    );

    if (!isAvailable) {
      _onStateChanged();
      return;
    }

    await _queryProducts();
    _onStateChanged();
  }

  Future<void> _queryProducts() async {
    final response = await _iap.queryProductDetails({
      premiumMonthlyId,
      proMonthlyId,
    });

    if (response.error != null) {
      lastError = 'Failed to load products';
      return;
    }

    premiumProduct = response.productDetails
        .where((p) => p.id == premiumMonthlyId)
        .cast<ProductDetails?>()
        .firstWhere((p) => p != null, orElse: () => null);

    proProduct = response.productDetails
        .where((p) => p.id == proMonthlyId)
        .cast<ProductDetails?>()
        .firstWhere((p) => p != null, orElse: () => null);
  }

  Future<void> buyPremium() async {
    lastError = null;

    if (!isAvailable) {
      lastError = 'Store not available';
      _onStateChanged();
      return;
    }

    final product = premiumProduct;
    if (product == null) {
      lastError = 'Product not found';
      _onStateChanged();
      return;
    }

    isLoading = true;
    _onStateChanged();

    final param = PurchaseParam(productDetails: product);
    _iap.buyNonConsumable(purchaseParam: param);
  }

  Future<void> buyPro() async {
    lastError = null;

    if (!isAvailable) {
      lastError = 'Store not available';
      _onStateChanged();
      return;
    }

    final product = proProduct;
    if (product == null) {
      lastError = 'Product not found';
      _onStateChanged();
      return;
    }

    isLoading = true;
    _onStateChanged();

    final param = PurchaseParam(productDetails: product);
    _iap.buyNonConsumable(purchaseParam: param);
  }

  Future<void> restorePurchases() async {
    lastError = null;

    if (!isAvailable) {
      lastError = 'Store not available';
      _onStateChanged();
      return;
    }

    isLoading = true;
    _onStateChanged();
    await _iap.restorePurchases();
  }

  void _onPurchaseUpdates(List<PurchaseDetails> purchases) {
    for (final purchase in purchases) {
      final isPremium = purchase.productID == premiumMonthlyId;
      final isPro = purchase.productID == proMonthlyId;
      if (!isPremium && !isPro) continue;

      switch (purchase.status) {
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          if (isPro) {
            _stats.setSubscriptionTier(StatsService.tierPro599);
          } else {
            if (!_stats.isPro599) {
              _stats.setSubscriptionTier(StatsService.tierPremium299);
            }
          }
          _onPremiumChanged();
          break;
        case PurchaseStatus.error:
          lastError = 'Purchase failed';
          break;
        case PurchaseStatus.pending:
        case PurchaseStatus.canceled:
          break;
      }

      if (purchase.pendingCompletePurchase) {
        _iap.completePurchase(purchase);
      }
    }

    isLoading = false;
    _onStateChanged();
  }

  void dispose() {
    _sub?.cancel();
    _sub = null;
  }
}
