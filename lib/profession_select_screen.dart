import 'package:flutter/material.dart';

import 'ads_service.dart';
import 'content_store.dart';
import 'purchase_service.dart';
import 'solve_screen.dart';
import 'stats_service.dart';

class ProfessionSelectScreen extends StatelessWidget {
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

  const ProfessionSelectScreen({
    super.key,
    required this.stats,
    required this.purchases,
    required this.ads,
    required this.store,
    required this.onStatsChanged,
  });

  @override
  Widget build(BuildContext context) {
    final professions = const [
      'doctor',
      'lawyer',
      'engineer',
      'psychologist',
      'developer',
    ];

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        title: const Text(
          'Professional English',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: professions.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            final p = professions[i];
            return InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => SolveScreen(
                      stats: stats,
                      purchases: purchases,
                      ads: ads,
                      store: store,
                      onStatsChanged: onStatsChanged,
                      category: 'professional',
                      level: null,
                      profession: p,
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
                      child: Text(
                        _titleFor(p),
                        style: const TextStyle(
                          color: _primaryText,
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: _accent),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  String _titleFor(String p) {
    switch (p) {
      case 'doctor':
        return 'Doctor';
      case 'lawyer':
        return 'Lawyer';
      case 'engineer':
        return 'Engineer';
      case 'psychologist':
        return 'Psychologist';
      case 'developer':
        return 'Developer';
    }
    return p;
  }
}
