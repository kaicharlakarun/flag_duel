import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'constants.dart';

// ─────────────────────────────────────────────
// AD MANAGER
// Centralized controller for all AdMob ad types.
// Strict rules enforced:
//  - Interstitials: max once per 60s, after every 3 rounds
//  - App open: max once per day
//  - Rewarded: always voluntary, never forced
//  - Banner: results screen only, never mid-game
// ─────────────────────────────────────────────

class AdManager {
  AdManager._();

  static final AdManager instance = AdManager._();

  // ── Internal state ───────────────────────────

  InterstitialAd? _interstitialAd;
  RewardedAd? _rewardedAd;
  AppOpenAd? _appOpenAd;

  bool _isInterstitialLoading = false;
  bool _isRewardedLoading = false;
  bool _isAppOpenLoading = false;

  bool _isShowingAd = false;

  int _roundsPlayedSinceInterstitial = 0;
  DateTime? _lastInterstitialShownTime;

  // ── Platform-aware Ad Unit IDs ───────────────

  static String get _bannerAdUnitId {
    return Platform.isAndroid
        ? AdUnitIds.bannerAndroid
        : AdUnitIds.bannerIOS;
  }

  static String get _interstitialAdUnitId {
    return Platform.isAndroid
        ? AdUnitIds.interstitialAndroid
        : AdUnitIds.interstitialIOS;
  }

  static String get _rewardedAdUnitId {
    return Platform.isAndroid
        ? AdUnitIds.rewardedAndroid
        : AdUnitIds.rewardedIOS;
  }

  static String get _appOpenAdUnitId {
    return Platform.isAndroid
        ? AdUnitIds.appOpenAndroid
        : AdUnitIds.appOpenIOS;
  }

  // ── Initialization ───────────────────────────

  Future<void> initialize() async {
    await _loadRoundsCounter();
    _preloadInterstitial();
    _preloadRewarded();
    _preloadAppOpenAd();
  }

  Future<void> _loadRoundsCounter() async {
    final prefs = await SharedPreferences.getInstance();
    _roundsPlayedSinceInterstitial =
        prefs.getInt(AppKeys.roundsPlayedSinceAd) ?? 0;
  }

  Future<void> _saveRoundsCounter() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
        AppKeys.roundsPlayedSinceAd, _roundsPlayedSinceInterstitial);
  }

  // ─────────────────────────────────────────────
  // BANNER AD
  // Results screen only — never during gameplay
  // ─────────────────────────────────────────────

  BannerAd createBannerAd() {
    return BannerAd(
      adUnitId: _bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (kDebugMode) debugPrint('AdManager: Banner loaded');
        },
        onAdFailedToLoad: (ad, error) {
          if (kDebugMode) {
            debugPrint('AdManager: Banner failed — ${error.message}');
          }
          ad.dispose();
        },
      ),
    );
  }

  // ─────────────────────────────────────────────
  // INTERSTITIAL AD
  // Triggers after every 3 rounds, min 60s between shows
  // ─────────────────────────────────────────────

  void _preloadInterstitial() {
    if (_isInterstitialLoading || _interstitialAd != null) return;
    _isInterstitialLoading = true;

    InterstitialAd.load(
      adUnitId: _interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isInterstitialLoading = false;

          _interstitialAd!.fullScreenContentCallback =
              FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _interstitialAd = null;
              _preloadInterstitial(); // preload next immediately
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              _interstitialAd = null;
              _isShowingAd = false;
              _preloadInterstitial();
            },
            onAdShowedFullScreenContent: (_) {
              _isShowingAd = true;
            },
            onAdWillDismissFullScreenContent: (_) {
              _isShowingAd = false;
            },
          );

          if (kDebugMode) debugPrint('AdManager: Interstitial loaded');
        },
        onAdFailedToLoad: (error) {
          _isInterstitialLoading = false;
          if (kDebugMode) {
            debugPrint('AdManager: Interstitial failed — ${error.message}');
          }
          // Retry after delay
          Future.delayed(const Duration(seconds: 30), _preloadInterstitial);
        },
      ),
    );
  }

  /// Call this after every round completes.
  /// Handles the 3-round counter and 60s cooldown automatically.
  Future<bool> tryShowInterstitial() async {
    _roundsPlayedSinceInterstitial++;
    await _saveRoundsCounter();

    // Check round threshold
    if (_roundsPlayedSinceInterstitial <
        GameConfig.interstitialAfterRounds) {
      if (kDebugMode) {
        debugPrint(
            'AdManager: Interstitial skipped — '
            '$_roundsPlayedSinceInterstitial/${GameConfig.interstitialAfterRounds} rounds');
      }
      return false;
    }

    // Check time cooldown
    if (_lastInterstitialShownTime != null) {
      final elapsed =
          DateTime.now().difference(_lastInterstitialShownTime!).inSeconds;
      if (elapsed < GameConfig.minSecondsBetweenInterstitials) {
        if (kDebugMode) {
          debugPrint(
              'AdManager: Interstitial cooldown — ${elapsed}s elapsed');
        }
        return false;
      }
    }

    // Check ad is loaded
    if (_interstitialAd == null) {
      _preloadInterstitial();
      return false;
    }

    // All checks passed — show ad
    _roundsPlayedSinceInterstitial = 0;
    await _saveRoundsCounter();
    _lastInterstitialShownTime = DateTime.now();

    await _interstitialAd!.show();
    return true;
  }

  /// Force reset round counter (e.g. on app restart)
  void resetRoundCounter() {
    _roundsPlayedSinceInterstitial = 0;
    _saveRoundsCounter();
  }

  // ─────────────────────────────────────────────
  // REWARDED AD
  // Always voluntary — user taps "Watch Ad" button
  // Used for: extra duel time, double XP, continent unlock
  // ─────────────────────────────────────────────

  void _preloadRewarded() {
    if (_isRewardedLoading || _rewardedAd != null) return;
    _isRewardedLoading = true;

    RewardedAd.load(
      adUnitId: _rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _isRewardedLoading = false;

          _rewardedAd!.fullScreenContentCallback =
              FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _rewardedAd = null;
              _preloadRewarded();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              _rewardedAd = null;
              _isShowingAd = false;
              _preloadRewarded();
            },
            onAdShowedFullScreenContent: (_) {
              _isShowingAd = true;
            },
            onAdWillDismissFullScreenContent: (_) {
              _isShowingAd = false;
            },
          );

          if (kDebugMode) debugPrint('AdManager: Rewarded loaded');
        },
        onAdFailedToLoad: (error) {
          _isRewardedLoading = false;
          if (kDebugMode) {
            debugPrint('AdManager: Rewarded failed — ${error.message}');
          }
          Future.delayed(const Duration(seconds: 30), _preloadRewarded);
        },
      ),
    );
  }

  /// Returns true if a rewarded ad is ready to show
  bool get isRewardedReady => _rewardedAd != null;

  /// Show rewarded ad.
  /// [onRewarded] — called when user earns the reward
  /// [onFailed]   — called if ad not available
  Future<void> showRewarded({
    required VoidCallback onRewarded,
    VoidCallback? onFailed,
    VoidCallback? onDismissed,
  }) async {
    if (_rewardedAd == null) {
      if (kDebugMode) debugPrint('AdManager: Rewarded not ready');
      _preloadRewarded();
      onFailed?.call();
      return;
    }

    bool rewarded = false;

    _rewardedAd!.show(
      onUserEarnedReward: (_, reward) {
        rewarded = true;
        onRewarded();
        if (kDebugMode) {
          debugPrint(
              'AdManager: Reward earned — ${reward.amount} ${reward.type}');
        }
      },
    );

    // Listen for dismiss to call onDismissed if not rewarded
    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _rewardedAd = null;
        _isShowingAd = false;
        _preloadRewarded();
        if (!rewarded) onDismissed?.call();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _rewardedAd = null;
        _isShowingAd = false;
        _preloadRewarded();
        onFailed?.call();
      },
      onAdShowedFullScreenContent: (_) {
        _isShowingAd = true;
      },
      onAdWillDismissFullScreenContent: (_) {
        _isShowingAd = false;
      },
    );
  }

  // ─────────────────────────────────────────────
  // APP OPEN AD
  // Shows once per day on cold app launch only
  // ─────────────────────────────────────────────

  void _preloadAppOpenAd() {
    if (_isAppOpenLoading || _appOpenAd != null) return;
    _isAppOpenLoading = true;

    AppOpenAd.load(
      adUnitId: _appOpenAdUnitId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _appOpenAd = ad;
          _isAppOpenLoading = false;

          _appOpenAd!.fullScreenContentCallback =
              FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _appOpenAd = null;
              _isShowingAd = false;
              _preloadAppOpenAd();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              _appOpenAd = null;
              _isShowingAd = false;
              _preloadAppOpenAd();
            },
            onAdShowedFullScreenContent: (_) {
              _isShowingAd = true;
            },
            onAdWillDismissFullScreenContent: (_) {
              _isShowingAd = false;
            },
          );

          if (kDebugMode) debugPrint('AdManager: App open ad loaded');
        },
        onAdFailedToLoad: (error) {
          _isAppOpenLoading = false;
          if (kDebugMode) {
            debugPrint('AdManager: App open failed — ${error.message}');
          }
        },
      ),
    );
  }

  /// Show app open ad — enforces once-per-day rule internally
  Future<void> tryShowAppOpenAd() async {
    final prefs = await SharedPreferences.getInstance();

    // Check if already shown today
    final lastShownDate = prefs.getString(AppKeys.lastAppOpenAdDate);
    final today = DateTime.now().toIso8601String().substring(0, 10);

    if (lastShownDate == today) {
      if (kDebugMode) debugPrint('AdManager: App open already shown today');
      return;
    }

    if (_appOpenAd == null) {
      _preloadAppOpenAd();
      return;
    }

    // Mark as shown today
    await prefs.setString(AppKeys.lastAppOpenAdDate, today);

    await _appOpenAd!.show();
  }

  // ─────────────────────────────────────────────
  // UTILITIES
  // ─────────────────────────────────────────────

  /// Whether any fullscreen ad is currently visible
  bool get isShowingAd => _isShowingAd;

  /// Preload all ads — call after returning from fullscreen ad
  void preloadAll() {
    _preloadInterstitial();
    _preloadRewarded();
  }

  /// Dispose all loaded ads — call on app dispose
  void dispose() {
    _interstitialAd?.dispose();
    _rewardedAd?.dispose();
    _appOpenAd?.dispose();
    _interstitialAd = null;
    _rewardedAd = null;
    _appOpenAd = null;
  }
}

// ─────────────────────────────────────────────
// REWARDED AD DIALOG HELPER
// Shows a consistent bottom sheet before rewarded ad
// so user always knows what they're watching for
// ─────────────────────────────────────────────

class RewardedAdDialog {
  RewardedAdDialog._();

  static Future<bool> show(
    context, {
    required String title,
    required String body,
    required String rewardLabel,
  }) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _RewardedAdSheet(
        title: title,
        body: body,
        rewardLabel: rewardLabel,
      ),
    );
    return result ?? false;
  }
}

class _RewardedAdSheet extends StatelessWidget {
  const _RewardedAdSheet({
    required this.title,
    required this.body,
    required this.rewardLabel,
  });

  final String title;
  final String body;
  final String rewardLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF0F1420),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFF5A623).withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFF1E2A40),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),

          // Ad icon
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFF5A623).withValues(alpha: 0.1),
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFFF5A623).withValues(alpha: 0.3),
              ),
            ),
            child: const Icon(
              Icons.play_circle_outline_rounded,
              color: Color(0xFFF5A623),
              size: 28,
            ),
          ),
          const SizedBox(height: 16),

          // Title
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Syne',
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFFE8EAF0),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),

          // Body
          Text(
            body,
            style: const TextStyle(
              fontFamily: 'Syne',
              fontSize: 13,
              color: Color(0xFF9BA3BA),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),

          // Watch button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.pop(context, true),
              icon: const Icon(Icons.play_arrow_rounded, size: 20),
              label: Text('Watch Ad — $rewardLabel'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF5A623),
                foregroundColor: const Color(0xFF080B12),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: const TextStyle(
                  fontFamily: 'Syne',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // No thanks
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'No thanks',
              style: TextStyle(
                fontFamily: 'Syne',
                fontSize: 13,
                color: Color(0xFF6B7A99),
              ),
            ),
          ),
        ],
      ),
    );
  }
}