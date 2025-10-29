import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'rewarded_ad_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize the Google Mobile Ads SDK
  await MobileAds.instance.initialize();
  
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isSDKInitialized = false;
  String? _initializationError;

  @override
  void initState() {
    super.initState();
    _initializeSDK();
  }

  Future<void> _initializeSDK() async {
    try {
      // Initialize the AdMob SDK
      await MobileAds.instance.initialize();
      
      setState(() {
        _isSDKInitialized = true;
      });
    } catch (error) {
      setState(() {
        _initializationError = 'Failed to initialize AdMob SDK: $error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rewarded Ads Test',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: _buildHome(),
    );
  }

  Widget _buildHome() {
    if (_initializationError != null) {
      return _buildErrorScreen();
    }
    
    if (!_isSDKInitialized) {
      return _buildLoadingScreen();
    }
    
    return const MyHomePage(title: 'Rewarded Ads Test');
  }

  Widget _buildLoadingScreen() {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Initializing AdMob SDK...'),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorScreen() {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'SDK Initialization Failed',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                _initializationError!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _initializationError = null;
                  _isSDKInitialized = false;
                });
                _initializeSDK();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  late RewardedAdManager _adManager;
  AdState _currentAdState = AdState.loading;
  RewardInfo? _lastReward;
  String _statusMessage = 'Loading ad...';
  String? _successMessage;
  String? _errorMessage;
  int _totalRewardsEarned = 0;

  @override
  void initState() {
    super.initState();
    _initializeAdManager();
  }

  void _initializeAdManager() {
    _adManager = RewardedAdManager();
    
    // Set up callbacks for ad state changes
    _adManager.onAdStateChanged = (AdState state) {
      setState(() {
        _currentAdState = state;
        _updateStatusMessage();
      });
    };

    _adManager.onRewardReceived = (RewardInfo reward) {
      setState(() {
        _lastReward = reward;
        _totalRewardsEarned += reward.amount;
        _successMessage = 'Success! You earned ${reward.amount} ${reward.type}';
        _errorMessage = null; // Clear any previous error
        _statusMessage = 'Reward received: $reward';
      });
      
      // Clear success message after 5 seconds
      Future.delayed(const Duration(seconds: 5), () {
        if (mounted) {
          setState(() {
            _successMessage = null;
          });
        }
      });
    };

    _adManager.onAdError = (String error) {
      setState(() {
        _errorMessage = 'Error: $error';
        _successMessage = null; // Clear any previous success message
        _statusMessage = 'Error: $error';
      });
      
      // Clear error message after 5 seconds
      Future.delayed(const Duration(seconds: 5), () {
        if (mounted) {
          setState(() {
            _errorMessage = null;
          });
        }
      });
    };

    // Load the first ad
    _adManager.loadRewardedAd();
  }

  void _updateStatusMessage() {
    switch (_currentAdState) {
      case AdState.loading:
        _statusMessage = 'Loading ad...';
        break;
      case AdState.loaded:
        _statusMessage = 'Ad ready';
        break;
      case AdState.showing:
        _statusMessage = 'Showing ad...';
        break;
      case AdState.failed:
        _statusMessage = _adManager.errorMessage ?? 'Ad failed to load';
        break;
      case AdState.rewarded:
        _statusMessage = 'Reward received!';
        break;
    }
  }

  void _showRewardedAd() {
    if (_adManager.isAdReady) {
      _adManager.showRewardedAd();
    }
  }

  bool _isButtonEnabled() {
    return _currentAdState == AdState.loaded;
  }

  @override
  void dispose() {
    _adManager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // Main title
              Text(
                'Rewarded Ads Test',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              
              // Show Rewarded Ad button
              SizedBox(
                width: 200,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isButtonEnabled() ? _showRewardedAd : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isButtonEnabled() 
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.12),
                    foregroundColor: _isButtonEnabled()
                        ? Theme.of(context).colorScheme.onPrimary
                        : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.38),
                    elevation: _isButtonEnabled() ? 2 : 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Show Rewarded Ad',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              // Success message
              if (_successMessage != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.shade300),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Colors.green.shade700,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          _successMessage!,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.green.shade700,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              
              // Error message
              if (_errorMessage != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade300),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.error,
                        color: Colors.red.shade700,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          _errorMessage!,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.red.shade700,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              
              // Status text
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _getStatusIcon(),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Status: $_statusMessage',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              
              // Reward information display (Requirement 3.4)
              if (_lastReward != null || _totalRewardsEarned > 0)
                Column(
                  children: [
                    // Last reward display
                    if (_lastReward != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.star,
                              color: Theme.of(context).colorScheme.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Last Reward: $_lastReward',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Theme.of(context).colorScheme.onPrimaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    
                    // Total rewards display
                    if (_totalRewardsEarned > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.account_balance_wallet,
                              color: Theme.of(context).colorScheme.secondary,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Total Earned: $_totalRewardsEarned ${_lastReward?.type ?? 'coins'}',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Theme.of(context).colorScheme.onSecondaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _getStatusIcon() {
    switch (_currentAdState) {
      case AdState.loading:
        return SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(
              Theme.of(context).colorScheme.primary,
            ),
          ),
        );
      case AdState.loaded:
        return Icon(
          Icons.check_circle,
          color: Colors.green,
          size: 20,
        );
      case AdState.showing:
        return Icon(
          Icons.play_circle_filled,
          color: Theme.of(context).colorScheme.primary,
          size: 20,
        );
      case AdState.failed:
        return Icon(
          Icons.error,
          color: Colors.red,
          size: 20,
        );
      case AdState.rewarded:
        return Icon(
          Icons.celebration,
          color: Colors.orange,
          size: 20,
        );
    }
  }
}
