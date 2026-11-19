import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// AdMob wrapper. No account/login needed, ads are optional and safe-placed.
///
/// IMPORTANT before release:
///  1. Replace [AdIds] test IDs with your real AdMob unit IDs.
///  2. Replace the AdMob App ID in AndroidManifest.xml.
///  3. Never click your own live ads. Use test IDs while developing.
class AdIds {
  // Use test IDs in debug mode; use live IDs in release builds.
  static const bool useTestIds = kDebugMode;

  static const String _testBanner = 'ca-app-pub-3940256099942544/6300978111';
  static const String _testInterstitial =
      'ca-app-pub-3940256099942544/1033173712';
  static const String _testRewarded = 'ca-app-pub-3940256099942544/5224354917';

  // Live production AdMob Unit IDs:
  static const String _liveBanner = 'ca-app-pub-6236208130146050/8514504473';
  static const String _liveInterstitial =
      'ca-app-pub-6236208130146050/1100203834';
  static const String _liveRewarded = 'ca-app-pub-6236208130146050/5232513821';

  static String get banner => useTestIds ? _testBanner : _liveBanner;
  static String get interstitial =>
      useTestIds ? _testInterstitial : _liveInterstitial;
  static String get rewarded => useTestIds ? _testRewarded : _liveRewarded;
}

class AdsService {
  AdsService._();
  static final AdsService instance = AdsService._();

  bool _ready = false;
  bool get ready => _ready;

  /// True while a full-screen ad is on screen (so the PIN lock ignores it).
  bool adShowing = false;

  InterstitialAd? _interstitial;
  RewardedAd? _rewarded;
  DateTime _lastInterstitial = DateTime.fromMillisecondsSinceEpoch(0);

  /// Minimum gap between full-screen ads (keeps the mood, keeps policy safe).
  static const Duration interstitialGap = Duration(minutes: 4);

  Future<void> init() async {
    if (kIsWeb) return;
    try {
      await _gatherConsent();
      await MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(
          // Adult app: only request ads suitable for mature audiences,
          // never treat as child-directed.
          maxAdContentRating: MaxAdContentRating.ma,
          ageRestrictedTreatment: AgeRestrictedTreatment.unspecified,
        ),
      );
      await MobileAds.instance.initialize();
      _ready = true;
      _loadInterstitial();
      _loadRewarded();
    } catch (e) {
      debugPrint('Ads init failed: $e');
    }
  }

  /// Google UMP consent form (required in EEA/UK, harmless elsewhere).
  Future<void> _gatherConsent() async {
    final completer = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () async {
        ConsentForm.loadAndShowConsentFormIfRequired((FormError? _) {
          if (!completer.isCompleted) completer.complete();
        });
      },
      (FormError _) {
        if (!completer.isCompleted) completer.complete();
      },
    );
    await completer.future.timeout(
      const Duration(seconds: 8),
      onTimeout: () {},
    );
  }

  void _loadInterstitial() {
    InterstitialAd.load(
      adUnitId: AdIds.interstitial,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitial = ad,
        onAdFailedToLoad: (_) => _interstitial = null,
      ),
    );
  }

  void _loadRewarded() {
    RewardedAd.load(
      adUnitId: AdIds.rewarded,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) => _rewarded = ad,
        onAdFailedToLoad: (_) => _rewarded = null,
      ),
    );
  }

  /// Shows a full-screen ad ONLY at natural breaks (e.g. after a finished
  /// game). Never call this mid-turn or while a card is on screen.
  void maybeShowInterstitial({VoidCallback? onDone}) {
    final ad = _interstitial;
    final tooSoon = DateTime.now().difference(_lastInterstitial) <
        interstitialGap;
    if (!_ready || ad == null || tooSoon) {
      onDone?.call();
      return;
    }
    _interstitial = null;
    adShowing = true;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        adShowing = false;
        a.dispose();
        _lastInterstitial = DateTime.now();
        _loadInterstitial();
        onDone?.call();
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        adShowing = false;
        a.dispose();
        _loadInterstitial();
        onDone?.call();
      },
    );
    ad.show();
  }

  bool get rewardedAvailable => _ready && _rewarded != null;

  /// Opt-in rewarded ad (user chooses to watch for a bonus).
  void showRewarded({required VoidCallback onReward, VoidCallback? onUnavailable}) {
    final ad = _rewarded;
    if (!_ready || ad == null) {
      onUnavailable?.call();
      return;
    }
    _rewarded = null;
    adShowing = true;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        adShowing = false;
        a.dispose();
        _loadRewarded();
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        adShowing = false;
        a.dispose();
        _loadRewarded();
      },
    );
    ad.show(onUserEarnedReward: (_, __) => onReward());
  }
}

/// Banner for neutral screens only (home, setup, summary).
class BannerAdBox extends StatefulWidget {
  const BannerAdBox({super.key});

  @override
  State<BannerAdBox> createState() => _BannerAdBoxState();
}

class _BannerAdBoxState extends State<BannerAdBox> {
  BannerAd? _ad;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    if (AdsService.instance.ready) _load();
  }

  void _load() {
    final ad = BannerAd(
      adUnitId: AdIds.banner,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, _) => ad.dispose(),
      ),
    );
    ad.load();
    _ad = ad;
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (!_loaded || ad == null) return const SizedBox.shrink();
    // Spacing around the banner prevents accidental clicks (AdMob policy).
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 14, 0, 10),
      child: SizedBox(
        width: ad.size.width.toDouble(),
        height: ad.size.height.toDouble(),
        child: AdWidget(ad: ad),
      ),
    );
  }
}
