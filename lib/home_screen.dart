import 'package:flutter/material.dart';

import 'ads_service.dart';
import 'content_store.dart';
import 'general_level_screen.dart';
import 'paywall_screen.dart';
import 'profession_select_screen.dart';
import 'purchase_service.dart';
import 'stats_service.dart';

class HomeScreen extends StatelessWidget {
  static const Color _bg = Color(0xFF0E0E0E);
  static const Color _primaryText = Color(0xFFFFFFFF);
  static const Color _secondaryText = Color(0xFF9E9E9E);
  static const Color _accent = Color(0xFFF5C542);
  static const Color _surface = Color(0xFF161616);
  static const Color _surface2 = Color(0xFF1C1C1C);

  final StatsService stats;
  final PurchaseService purchases;
  final AdsService ads;
  final ContentStore store;
  final VoidCallback onStatsChanged;

  const HomeScreen({
    super.key,
    required this.stats,
    required this.purchases,
    required this.ads,
    required this.store,
    required this.onStatsChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        title: const Text(
          'Home',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _tile(
                title: 'General English',
                subtitle: 'Basic • Intermediate • Hard',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => GeneralLevelScreen(
                        stats: stats,
                        purchases: purchases,
                        ads: ads,
                        store: store,
                        onStatsChanged: onStatsChanged,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              _tile(
                title: 'Professional English',
                subtitle: 'Doctor • Lawyer • Engineer • Psychologist • Developer',
                trailing: stats.canAccessProfessional
                    ? null
                    : const Icon(Icons.lock, color: _secondaryText),
                onTap: () {
                  if (!stats.canAccessProfessional) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PaywallScreen(
                          purchases: purchases,
                          mode: PaywallMode.proLocked,
                        ),
                      ),
                    );
                    return;
                  }

                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ProfessionSelectScreen(
                        stats: stats,
                        purchases: purchases,
                        ads: ads,
                        store: store,
                        onStatsChanged: onStatsChanged,
                      ),
                    ),
                  );
                },
              ),
              const Spacer(),
              if (stats.isFree) ...[
                Container(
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
                        'Free account',
                        style: TextStyle(
                          color: _primaryText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        stats.canSolveToday()
                            ? 'Daily access available'
                            : 'Daily access exhausted',
                        style: const TextStyle(
                          color: _secondaryText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _tile({
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _surface2),
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: _primaryText,
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: _secondaryText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            trailing ?? const Icon(Icons.chevron_right, color: _accent),
          ],
        ),
      ),
    );
  }
}
