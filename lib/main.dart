import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'ads_service.dart';
import 'admin_screen.dart';
import 'admin_settings_service.dart';
import 'content_store.dart';
import 'home_screen.dart';
import 'paywall_screen.dart';
import 'profile_screen.dart';
import 'solve_screen.dart';
import 'purchase_service.dart';
import 'stats_service.dart';
import 'user_sentence_item.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const bg = Color(0xFF0E0E0E);
    const primaryText = Color(0xFFFFFFFF);
    const secondaryText = Color(0xFF9E9E9E);
    const accent = Color(0xFFF5C542);

    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        appBarTheme: const AppBarTheme(
          backgroundColor: bg,
          foregroundColor: primaryText,
          elevation: 0,
          centerTitle: false,
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: primaryText),
          bodyLarge: TextStyle(color: primaryText),
          titleMedium: TextStyle(color: primaryText, fontWeight: FontWeight.w600),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          hintStyle: TextStyle(color: secondaryText),
          labelStyle: TextStyle(color: secondaryText),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ButtonStyle(
            backgroundColor: const WidgetStatePropertyAll(accent),
            foregroundColor: const WidgetStatePropertyAll(Colors.black),
            textStyle: const WidgetStatePropertyAll(
              TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ),
      home: AppShell(),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  StatsService? _stats;
  PurchaseService? _purchases;
  AdsService? _ads;
  ContentStore? _contentStore;
  bool _adminModeEnabled = false;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(UserSentenceItemAdapter().typeId)) {
      Hive.registerAdapter(UserSentenceItemAdapter());
    }

    final stats = await StatsService.load();
    if (!mounted) return;

    final adminEnabled = await AdminSettingsService.isAdminModeEnabled();
    final store = ContentStore();
    await store.init();

    setState(() {
      _stats = stats;
      _adminModeEnabled = adminEnabled;
      _contentStore = store;
    });

    final ads = AdsService();
    _ads = ads;
    if (stats.adsEnabled) {
      await ads.init();
    }

    final purchases = PurchaseService(
      stats: stats,
      onPremiumChanged: _notifyStatsChanged,
      onStateChanged: _notifyStatsChanged,
    );
    _purchases = purchases;
    await purchases.init();
    await purchases.restorePurchases();
  }

  void _notifyStatsChanged() {
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _setAdminModeEnabled(bool enabled) async {
    await AdminSettingsService.setAdminModeEnabled(enabled);
    if (!mounted) return;
    setState(() {
      _adminModeEnabled = enabled;
      if (!_adminModeEnabled && _index > 1) {
        _index = 0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final stats = _stats;
    final purchases = _purchases;
    final ads = _ads;
    final store = _contentStore;
    if (stats == null) {
      return const Scaffold(
        body: SafeArea(
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (purchases == null || ads == null || store == null) {
      return const Scaffold(
        body: SafeArea(
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    final practice = HomeScreen(
      stats: stats,
      purchases: purchases,
      ads: ads,
      store: store,
      onStatsChanged: _notifyStatsChanged,
    );

    final profile = ProfileScreen(
      stats: stats,
      purchases: purchases,
      onStatsChanged: _notifyStatsChanged,
      adminModeEnabled: _adminModeEnabled,
      onAdminModeChanged: _setAdminModeEnabled,
    );

    final admin = AdminScreen(store: store);

    final pages = _adminModeEnabled ? [practice, profile, admin] : [practice, profile];

    final items = <BottomNavigationBarItem>[
      const BottomNavigationBarItem(
        icon: Icon(Icons.play_circle_fill),
        label: 'Practice',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.person),
        label: 'Profile',
      ),
      if (_adminModeEnabled)
        const BottomNavigationBarItem(
          icon: Icon(Icons.admin_panel_settings),
          label: 'Admin',
        ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF0E0E0E),
        selectedItemColor: const Color(0xFFF5C542),
        unselectedItemColor: const Color(0xFF9E9E9E),
        type: BottomNavigationBarType.fixed,
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: items,
      ),
    );
  }
}
