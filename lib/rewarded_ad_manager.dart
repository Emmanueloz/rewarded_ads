import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Enum representing the current state of the rewarded ad
enum AdState {
  loading,
  loaded,
  showing,
  failed,
  rewarded
}

/// Class representing reward information received from an ad
class RewardInfo {
  final int amount;
  final String type;

  const RewardInfo({
    required this.amount,
    required this.type,
  });

  @override
  String toString() => '$amount $type';
}

/// Manager class that encapsulates all rewarded ad functionality
class RewardedAdManager {
  // Test ad unit ID provided by Google for development
  static const String _testAdUnitId = 'ca-app-pub-3940256099942544/5224354917';
  
  RewardedAd? _rewardedAd;
  AdState _adState = AdState.loading;
  RewardInfo? _lastReward;
  String? _errorMessage;

  // Callbacks for UI updates
  Function(AdState)? onAdStateChanged;
  Function(RewardInfo)? onRewardReceived;
  Function(String)? onAdError;

  /// Current state of the ad
  AdState get adState => _adState;

  /// Whether an ad is ready to be shown
  bool get isAdReady => _adState == AdState.loaded;

  /// Last reward received from an ad
  RewardInfo? get lastReward => _lastReward;

  /// Last error message if ad loading failed
  String? get errorMessage => _errorMessage;

  /// Load a new rewarded ad
  Future<void> loadRewardedAd() async {
    _updateAdState(AdState.loading);
    _errorMessage = null;

    try {
      await RewardedAd.load(
        adUnitId: _testAdUnitId,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (RewardedAd ad) {
            _rewardedAd = ad;
            _setupAdCallbacks();
            _updateAdState(AdState.loaded);
          },
          onAdFailedToLoad: (LoadAdError error) {
            _rewardedAd = null;
            _errorMessage = 'Failed to load ad: ${error.message}';
            _updateAdState(AdState.failed);
            onAdError?.call(_errorMessage!);
          },
        ),
      );
    } catch (error) {
      _errorMessage = 'Error loading ad: $error';
      _updateAdState(AdState.failed);
      onAdError?.call(_errorMessage!);
    }
  }

  /// Show the loaded rewarded ad
  void showRewardedAd() {
    if (_rewardedAd == null || !isAdReady) {
      _errorMessage = 'No ad available to show';
      _updateAdState(AdState.failed);
      onAdError?.call(_errorMessage!);
      return;
    }

    _updateAdState(AdState.showing);
    _rewardedAd!.show(
      onUserEarnedReward: (AdWithoutView ad, RewardItem reward) {
        // Process the reward
        _lastReward = RewardInfo(
          amount: reward.amount.toInt(),
          type: reward.type,
        );
        _updateAdState(AdState.rewarded);
        onRewardReceived?.call(_lastReward!);
        
        // Automatically load a new ad after reward is received (Requirement 3.3)
        Future.delayed(const Duration(milliseconds: 500), () {
          loadRewardedAd();
        });
      },
    );
  }

  /// Set up callbacks for the loaded ad
  void _setupAdCallbacks() {
    if (_rewardedAd == null) return;

    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (RewardedAd ad) {
        // Ad is now showing - update state is already handled in showRewardedAd
      },
      onAdDismissedFullScreenContent: (RewardedAd ad) {
        // User dismissed the ad
        ad.dispose();
        _rewardedAd = null;
        
        // Automatically load a new ad after the previous ad is shown (Requirement 3.3)
        if (_adState != AdState.rewarded) {
          // User closed ad without completing it
          Future.delayed(const Duration(milliseconds: 500), () {
            loadRewardedAd();
          });
        }
        // If rewarded, new ad loading is already triggered in showRewardedAd
      },
      onAdFailedToShowFullScreenContent: (RewardedAd ad, AdError error) {
        // Ad failed to show (Requirement 3.2)
        ad.dispose();
        _rewardedAd = null;
        _errorMessage = 'Ad failed to show: ${error.message}';
        _updateAdState(AdState.failed);
        onAdError?.call(_errorMessage!);
        
        // Automatically load a new ad after failure (Requirement 3.3)
        Future.delayed(const Duration(seconds: 2), () {
          loadRewardedAd();
        });
      },
    );
  }

  /// Update the ad state and notify listeners
  void _updateAdState(AdState newState) {
    _adState = newState;
    onAdStateChanged?.call(_adState);
  }

  /// Dispose of the rewarded ad and clean up resources
  void dispose() {
    _rewardedAd?.dispose();
    _rewardedAd = null;
    _adState = AdState.loading;
    _lastReward = null;
    _errorMessage = null;
    onAdStateChanged = null;
    onRewardReceived = null;
    onAdError = null;
  }
}