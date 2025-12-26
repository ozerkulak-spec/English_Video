class AdsService {
  bool initialized = false;

  Future<void> init() async {
    initialized = true;
  }

  Future<void> recordCompletedSentenceAndMaybeShowInterstitial({
    required bool enabled,
  }) async {
    // no-op on web
  }

  Future<bool> showRewardedForExtraListen({
    required bool enabled,
    required void Function() onReward,
  }) async {
    // no-op on web
    return false;
  }
}
