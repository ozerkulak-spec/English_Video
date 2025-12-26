import 'dart:math';

import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdsService {
  bool initialized = false;

  InterstitialAd? _interstitial;
  RewardedAd? _rewarded;

  int _completedSinceInterstitial = 0;
  int _targetInterstitialEvery = 6;

  Future<void> init() async {
    if (initialized) return;
    await MobileAds.instance.initialize();
    initialized = true;
    _targetInterstitialEvery = 5 + Random().nextInt(3); // 5–7
    await _loadInterstitial();
    await _loadRewarded();
  }

  Future<void> _loadInterstitial() async {
    await InterstitialAd.load(
      adUnitId: _testInterstitialId(),
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitial = ad;
        },
        onAdFailedToLoad: (error) {
          _interstitial = null;
        },
      ),
    );
  }

  Future<void> _loadRewarded() async {
    await RewardedAd.load(
      adUnitId: _testRewardedId(),
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewarded = ad;
        },
        onAdFailedToLoad: (error) {
          _rewarded = null;
        },
      ),
    );
  }

  Future<void> recordCompletedSentenceAndMaybeShowInterstitial({
    required bool enabled,
  }) async {
    if (!enabled) return;

    _completedSinceInterstitial += 1;
    if (_completedSinceInterstitial < _targetInterstitialEvery) return;

    final ad = _interstitial;
    if (ad == null) {
      await _loadInterstitial();
      return;
    }

    _completedSinceInterstitial = 0;
    _targetInterstitialEvery = 5 + Random().nextInt(3);

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _interstitial = null;
        _loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _interstitial = null;
        _loadInterstitial();
      },
    );

    await ad.show();
  }

  Future<bool> showRewardedForExtraListen({
    required bool enabled,
    required void Function() onReward,
  }) async {
    if (!enabled) return false;

    final ad = _rewarded;
    if (ad == null) {
      await _loadRewarded();
      return false;
    }

    bool rewarded = false;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _rewarded = null;
        _loadRewarded();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _rewarded = null;
        _loadRewarded();
      },
    );

    await ad.show(
      onUserEarnedReward: (_, __) {
        rewarded = true;
        onReward();
      },
    );

    return rewarded;
  }

  String _testInterstitialId() {
    return 'ca-app-pub-3940256099942544/1033173712';
  }

  String _testRewardedId() {
    return 'ca-app-pub-3940256099942544/5224354917';
  }
}
