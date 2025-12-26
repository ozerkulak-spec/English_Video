import 'package:flutter/material.dart';

import 'purchase_service.dart';
import 'stats_service.dart';

class ProfileScreen extends StatelessWidget {
  static const Color _bg = Color(0xFF0E0E0E);
  static const Color _primaryText = Color(0xFFFFFFFF);
  static const Color _secondaryText = Color(0xFF9E9E9E);
  static const Color _accent = Color(0xFFF5C542);
  static const Color _surface = Color(0xFF161616);
  static const Color _surface2 = Color(0xFF1C1C1C);

  final StatsService stats;
  final PurchaseService purchases;
  final VoidCallback onStatsChanged;
  final bool adminModeEnabled;
  final ValueChanged<bool> onAdminModeChanged;

  const ProfileScreen({
    super.key,
    required this.stats,
    required this.purchases,
    required this.onStatsChanged,
    required this.adminModeEnabled,
    required this.onAdminModeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final totalCorrect = stats.totalCorrect;
    final totalWrong = stats.totalWrong;
    final accuracy = stats.accuracyPercent;

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        title: const Text(
          'Profile',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _accountCard(),
              const SizedBox(height: 12),
              _subscriptionCard(),
              const SizedBox(height: 12),
              _adminModeCard(context),
              const SizedBox(height: 16),
              _statCard(label: 'Total Score', value: '$totalCorrect'),
              const SizedBox(height: 12),
              _statCard(label: 'Solved Clips', value: '${stats.totalSolvedClips}'),
              const SizedBox(height: 12),
              _statCard(label: 'Correct Answers', value: '$totalCorrect'),
              const SizedBox(height: 12),
              _statCard(label: 'Wrong Answers', value: '$totalWrong'),
              const SizedBox(height: 12),
              _statCard(
                label: 'Accuracy %',
                value: '${accuracy.toStringAsFixed(0)}%',
              ),
              const SizedBox(height: 18),
              _restorePurchaseButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _adminModeCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _surface2),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Enable Admin Mode',
                  style: TextStyle(
                    color: _primaryText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Shows the Admin tab',
                  style: TextStyle(
                    color: _secondaryText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: adminModeEnabled,
            activeColor: _accent,
            onChanged: (v) async {
              await onAdminModeChanged(v);
            },
          ),
        ],
      ),
    );
  }

  Widget _accountCard() {
    final accountText = stats.isPro599
        ? 'Pro account'
        : (stats.isPremium299 ? 'Premium account' : 'Free account');

    return Container(
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _surface2),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Account',
            style: TextStyle(
              color: _secondaryText,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            accountText,
            style: const TextStyle(
              color: _primaryText,
              fontWeight: FontWeight.w600,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard({required String label, required String value}) {
    return Container(
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _surface2),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: _secondaryText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: _primaryText,
              fontWeight: FontWeight.w700,
              fontSize: 22,
            ),
          ),
        ],
      ),
    );
  }

  Widget _subscriptionCard() {
    final isPaid = !stats.isFree;
    final title = stats.isPro599
        ? 'Pro Active'
        : (stats.isPremium299 ? 'Premium Active' : 'Free');

    return Container(
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _surface2),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(isPaid ? Icons.verified : Icons.info_outline,
              color: isPaid ? _accent : _secondaryText),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              color: _primaryText,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _restorePurchaseButton() {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: _accent,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ).copyWith(
          overlayColor: const WidgetStatePropertyAll(Colors.black12),
        ),
        onPressed: purchases.isLoading
            ? null
            : () async {
                await purchases.restorePurchases();
                onStatsChanged();
              },
        child: purchases.isLoading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.black,
                ),
              )
            : const Text(
                'Restore Purchase',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
      ),
    );
  }
}
