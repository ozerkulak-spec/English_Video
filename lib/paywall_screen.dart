import 'package:flutter/material.dart';

import 'purchase_service.dart';

enum PaywallMode {
  dailyLimit,
  proLocked,
}

class PaywallScreen extends StatefulWidget {
  static const Color _bg = Color(0xFF0E0E0E);
  static const Color _primaryText = Color(0xFFFFFFFF);
  static const Color _secondaryText = Color(0xFF9E9E9E);
  static const Color _accent = Color(0xFFF5C542);
  static const Color _wrong = Color(0xFFE74C3C);
  static const Color _surface = Color(0xFF161616);
  static const Color _surface2 = Color(0xFF1C1C1C);

  final PurchaseService purchases;
  final PaywallMode mode;

  const PaywallScreen({
    super.key,
    required this.purchases,
    this.mode = PaywallMode.dailyLimit,
  });

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  String? _error;

  @override
  Widget build(BuildContext context) {
    final purchases = widget.purchases;
    final loading = purchases.isLoading;
    final mode = widget.mode;
    final priceText =
      mode == PaywallMode.proLocked ? purchases.proPriceText : purchases.premiumPriceText;
    final error = _error ?? purchases.lastError;

    final title = mode == PaywallMode.proLocked
      ? 'Professional English locked'
      : 'Daily limit reached';
    final subtitle1 = mode == PaywallMode.proLocked
      ? 'Pro users can access professional content'
      : 'Free users can solve 10 items per day';
    final subtitle2 = mode == PaywallMode.proLocked
      ? 'Go Pro for full access'
      : 'Go Premium for unlimited access';
    final buttonText = mode == PaywallMode.proLocked
      ? 'Go Pro – $priceText'
      : 'Go Premium – $priceText';

    return Scaffold(
      backgroundColor: PaywallScreen._bg,
      appBar: AppBar(
        title: const Text(
          'Practice',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Container(
            decoration: BoxDecoration(
              color: PaywallScreen._surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: PaywallScreen._surface2),
            ),
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  '',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: PaywallScreen._primaryText,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: PaywallScreen._primaryText,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  subtitle1,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: PaywallScreen._secondaryText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle2,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: PaywallScreen._secondaryText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    error,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: PaywallScreen._wrong,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: PaywallScreen._accent,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ).copyWith(
                      overlayColor: const WidgetStatePropertyAll(Colors.black12),
                    ),
                    onPressed: loading
                        ? null
                        : () async {
                            setState(() {
                              _error = null;
                            });

                            if (mode == PaywallMode.proLocked) {
                              await purchases.buyPro();
                            } else {
                              await purchases.buyPremium();
                            }

                            if (!mounted) return;
                            setState(() {
                              _error = purchases.lastError;
                            });
                          },
                    child: loading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.black,
                            ),
                          )
                        : Text(
                            buttonText,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
