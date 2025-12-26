import 'stats_service.dart';

class PurchaseService {
  static const String premiumMonthlyId = 'premium_monthly';
  static const String proMonthlyId = 'pro_monthly';

  final StatsService _stats;
  final void Function() _onPremiumChanged;
  final void Function() _onStateChanged;

  bool isAvailable = false;
  bool isLoading = false;
  String? lastError;

  dynamic premiumProduct;
  dynamic proProduct;

  PurchaseService({
    required StatsService stats,
    required void Function() onPremiumChanged,
    required void Function() onStateChanged,
  })  : _stats = stats,
        _onPremiumChanged = onPremiumChanged,
        _onStateChanged = onStateChanged;

  String get premiumPriceText => '299 TL / month';
  String get proPriceText => '599 TL / month';

  Future<void> init() async {
    isAvailable = false;
    lastError = 'Purchases not supported on web';
    _onStateChanged();
  }

  Future<void> buyPremium() async {
    lastError = 'Purchases not supported on web';
    _onStateChanged();
  }

  Future<void> buyPro() async {
    lastError = 'Purchases not supported on web';
    _onStateChanged();
  }

  Future<void> restorePurchases() async {
    lastError = 'Purchases not supported on web';
    _onStateChanged();
  }

  void dispose() {}
}
