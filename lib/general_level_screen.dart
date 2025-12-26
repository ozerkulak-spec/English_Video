import 'package:flutter/material.dart';

import 'ads_service.dart';
import 'content_store.dart';
import 'paywall_screen.dart';
import 'purchase_service.dart';
import 'solve_screen.dart';
import 'stats_service.dart';

class GeneralLevelScreen extends StatelessWidget {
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

  const GeneralLevelScreen({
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
          'General English',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _levelTile(context, title: 'Basic', level: 'basic', dots: '●●●●●'),
              const SizedBox(height: 12),
              _levelTile(context, title: 'Intermediate', level: 'intermediate', dots: '●●●'),
              const SizedBox(height: 12),
              _levelTile(context, title: 'Hard', level: 'hard', dots: '●'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _levelTile(
    BuildContext context, {
    required String title,
    required String level,
    required String dots,
  }) {
    return InkWell(
      onTap: () {
        if (!stats.canSolveToday()) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => PaywallScreen(
                purchases: purchases,
                mode: PaywallMode.dailyLimit,
              ),
            ),
          );
          return;
        }

        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => SolveScreen(
              stats: stats,
              purchases: purchases,
              ads: ads,
              store: store,
              onStatsChanged: onStatsChanged,
              category: 'general',
              level: level,
              profession: null,
            ),
          ),
        );
      },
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
                    '$dots listens',
                    style: const TextStyle(
                      color: _secondaryText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: _accent),
          ],
        ),
      ),
    );
  }
}
