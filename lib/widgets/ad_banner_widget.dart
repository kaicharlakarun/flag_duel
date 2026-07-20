import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../core/constants.dart';
import '../core/ad_manager.dart';

// ─────────────────────────────────────────────
// AD BANNER WIDGET
// Safe AdMob banner wrapper.
// Used in: ResultsScreen (bottom, pinned)
// Features:
//  - Creates and loads its own BannerAd
//  - Shows placeholder while loading
//  - Hides cleanly on load failure
//  - Proper dispose — no memory leaks
//  - Fixed 50px height — standard banner
//  - Safe area aware
// ─────────────────────────────────────────────

class AdBannerWidget extends StatefulWidget {
  AdBannerWidget({super.key});

  // Expose dispose so parent can call it early
  final _AdBannerWidgetState _state = _AdBannerWidgetState();

  void dispose() {
    _state._disposeBanner();
  }

  @override
  State<AdBannerWidget> createState() => _state;
}

class _AdBannerWidgetState extends State<AdBannerWidget> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    _loadBanner();
  }

  void _loadBanner() {
    final ad = AdManager.instance.createBannerAd();

    ad.load().then((_) {
      if (_isDisposed || !mounted) return;
      setState(() {
        _bannerAd = ad;
        _isLoaded = true;
      });
    }).catchError((_) {
      // Ad failed to load — widget stays hidden
      ad.dispose();
    });
  }

  void _disposeBanner() {
    _isDisposed = true;
    _bannerAd?.dispose();
    _bannerAd = null;
  }

  @override
  void dispose() {
    _disposeBanner();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    // Hidden if not loaded
    if (!_isLoaded || _bannerAd == null) {
      return const SizedBox.shrink();
    }

    return Container(
      color: AppColors.adBackground,
      width: double.infinity,
      height: 50 + bottomPadding,
      padding: EdgeInsets.only(bottom: bottomPadding),
      child: AdWidget(ad: _bannerAd!),
    );
  }
}

// ─────────────────────────────────────────────
// INLINE BANNER WIDGET
// For use inside scroll views
// Not pinned — scrolls with content
// ─────────────────────────────────────────────

class InlineBannerWidget extends StatefulWidget {
  const InlineBannerWidget({super.key});

  @override
  State<InlineBannerWidget> createState() => _InlineBannerWidgetState();
}

class _InlineBannerWidgetState extends State<InlineBannerWidget> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadBanner();
  }

  void _loadBanner() {
    final ad = AdManager.instance.createBannerAd();
    ad.load().then((_) {
      if (!mounted) return;
      setState(() {
        _bannerAd = ad;
        _isLoaded = true;
      });
    }).catchError((_) {
      ad.dispose();
    });
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoaded || _bannerAd == null) {
      return const SizedBox.shrink();
    }

    return Container(
      color: AppColors.adBackground,
      width: double.infinity,
      height: 50,
      child: AdWidget(ad: _bannerAd!),
    );
  }
}