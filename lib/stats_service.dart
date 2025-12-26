import 'package:shared_preferences/shared_preferences.dart';

class StatsService {
  static const _kTotalSolvedClips = 'totalSolvedClips';
  static const _kCorrectEnglishCount = 'correctEnglishCount';
  static const _kWrongEnglishCount = 'wrongEnglishCount';
  static const _kCorrectTurkishCount = 'correctTurkishCount';
  static const _kWrongTurkishCount = 'wrongTurkishCount';

  static const _kIsPremiumLegacy = 'isPremium';
  static const _kSubscriptionTier = 'subscriptionTier';
  static const _kDailySolvedCount = 'dailySolvedCount';
  static const _kLastSolvedDate = 'lastSolvedDate';

  static const String tierFree = 'free';
  static const String tierPremium299 = 'premium_299';
  static const String tierPro599 = 'pro_599';

  final SharedPreferences _prefs;

  int totalSolvedClips;
  int correctEnglishCount;
  int wrongEnglishCount;
  int correctTurkishCount;
  int wrongTurkishCount;

  String subscriptionTier;
  int dailySolvedCount;
  String lastSolvedDate;

  StatsService._(
    this._prefs, {
    required this.totalSolvedClips,
    required this.correctEnglishCount,
    required this.wrongEnglishCount,
    required this.correctTurkishCount,
    required this.wrongTurkishCount,
    required this.subscriptionTier,
    required this.dailySolvedCount,
    required this.lastSolvedDate,
  });

  static Future<StatsService> load() async {
    final prefs = await SharedPreferences.getInstance();

    String tier = prefs.getString(_kSubscriptionTier) ?? '';
    if (tier.isEmpty) {
      final legacyPremium = prefs.getBool(_kIsPremiumLegacy) ?? false;
      tier = legacyPremium ? tierPremium299 : tierFree;
      await prefs.setString(_kSubscriptionTier, tier);
    }

    if (tier != tierFree && tier != tierPremium299 && tier != tierPro599) {
      tier = tierFree;
      await prefs.setString(_kSubscriptionTier, tier);
    }

    return StatsService._(
      prefs,
      totalSolvedClips: prefs.getInt(_kTotalSolvedClips) ?? 0,
      correctEnglishCount: prefs.getInt(_kCorrectEnglishCount) ?? 0,
      wrongEnglishCount: prefs.getInt(_kWrongEnglishCount) ?? 0,
      correctTurkishCount: prefs.getInt(_kCorrectTurkishCount) ?? 0,
      wrongTurkishCount: prefs.getInt(_kWrongTurkishCount) ?? 0,
      subscriptionTier: tier,
      dailySolvedCount: prefs.getInt(_kDailySolvedCount) ?? 0,
      lastSolvedDate: prefs.getString(_kLastSolvedDate) ?? '',
    );
  }

  bool get isFree => subscriptionTier == tierFree;
  bool get isPremium299 => subscriptionTier == tierPremium299;
  bool get isPro599 => subscriptionTier == tierPro599;

  bool get adsEnabled => isFree;
  bool get canAccessProfessional => isPro599;

  int get totalCorrect => correctEnglishCount + correctTurkishCount;
  int get totalWrong => wrongEnglishCount + wrongTurkishCount;

  double get accuracyPercent {
    final denom = totalCorrect + totalWrong;
    if (denom == 0) return 0;
    return (totalCorrect / denom) * 100.0;
  }

  bool canSolveToday() {
    if (!isFree) return true;
    final today = _todayString();
    if (lastSolvedDate != today) return true;
    return dailySolvedCount < 10;
  }

  Future<void> incrementEnglish({required bool correct}) async {
    if (correct) {
      correctEnglishCount += 1;
      await _prefs.setInt(_kCorrectEnglishCount, correctEnglishCount);
    } else {
      wrongEnglishCount += 1;
      await _prefs.setInt(_kWrongEnglishCount, wrongEnglishCount);
    }
  }

  Future<void> incrementTurkish({required bool correct}) async {
    if (correct) {
      correctTurkishCount += 1;
      await _prefs.setInt(_kCorrectTurkishCount, correctTurkishCount);
    } else {
      wrongTurkishCount += 1;
      await _prefs.setInt(_kWrongTurkishCount, wrongTurkishCount);
    }
  }

  Future<void> incrementSolvedClip() async {
    totalSolvedClips += 1;
    await _prefs.setInt(_kTotalSolvedClips, totalSolvedClips);
  }

  Future<void> markClipSolved() async {
    if (!isFree) return;

    final today = _todayString();
    if (lastSolvedDate == today) {
      dailySolvedCount += 1;
    } else {
      lastSolvedDate = today;
      dailySolvedCount = 1;
    }

    await _prefs.setString(_kLastSolvedDate, lastSolvedDate);
    await _prefs.setInt(_kDailySolvedCount, dailySolvedCount);
  }

  Future<void> setSubscriptionTier(String tier) async {
    subscriptionTier = tier;
    await _prefs.setString(_kSubscriptionTier, subscriptionTier);
    if (tier == tierPremium299 || tier == tierPro599) {
      await _prefs.setBool(_kIsPremiumLegacy, true);
    }
  }

  Future<void> setPremium(bool value) async {
    await setSubscriptionTier(value ? tierPremium299 : tierFree);
  }

  String _todayString() {
    final now = DateTime.now();
    final yyyy = now.year.toString().padLeft(4, '0');
    final mm = now.month.toString().padLeft(2, '0');
    final dd = now.day.toString().padLeft(2, '0');
    return '$yyyy-$mm-$dd';
  }
}
