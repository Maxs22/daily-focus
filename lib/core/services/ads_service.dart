import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:get/get.dart';
import '../config/admob_config.dart';
import 'interstitial_frequency_cap.dart';
import 'storage_service.dart';

/// Only the selected Statistics tab may own a banner. Preference is not consent.
class AdsService with WidgetsBindingObserver {
  static final AdsService _instance = AdsService._internal();
  factory AdsService() => _instance;
  AdsService._internal();

  StorageService get _storage => Get.find<StorageService>();
  final statisticsBanner = Rxn<BannerAd>();
  final privacyOptionsRequired = false.obs;
  final privacyBusy = false.obs;
  BannerAd? _banner;
  Future<InitializationStatus>? _initialization;
  bool _started = false;
  bool _disposed = false;
  bool _firstSession = true;
  bool _visible = false;
  bool _foreground = false;
  bool _consentReady = false;
  int _generation = 0;
  int? _pendingGeneration;

  bool get _supported => !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
       defaultTargetPlatform == TargetPlatform.iOS);
  bool get _eligible => _supported && !_disposed && _started &&
      !_firstSession && _visible && _foreground && _consentReady &&
      !privacyBusy.value && _storage.adsEnabled;

  /// Called after the first frame, never awaited before runApp.
  Future<void> init() async {
    if (_started || _disposed || !_supported) return;
    _started = true;
    _firstSession = _storage.isFirstLaunch;
    _foreground = WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    WidgetsBinding.instance.addObserver(this);
    privacyBusy.value = true;
    try {
      final updated = Completer<bool>();
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () { if (!updated.isCompleted) updated.complete(true); },
        (_) { if (!updated.isCompleted) updated.complete(false); },
      );
      if (!await updated.future) {
        Get.log('Ads disabled: consent update unavailable.');
        return;
      }
      // The returned Future is not the dismissal signal; await the callback too.
      final dismissed = Completer<bool>();
      await ConsentForm.loadAndShowConsentFormIfRequired((error) {
        if (!dismissed.isCompleted) dismissed.complete(error == null);
      });
      final success = await dismissed.future;
      await _updatePrivacyRequirement();
      _consentReady = success && await ConsentInformation.instance.canRequestAds();
    } catch (_) {
      _consentReady = false;
      Get.log('Ads disabled: consent unavailable.');
    } finally {
      privacyBusy.value = false;
      if (!_disposed) await _ensureBanner();
    }
  }

  Future<void> _updatePrivacyRequirement() async {
    final requirement =
        await ConsentInformation.instance.getPrivacyOptionsRequirementStatus();
    if (requirement == PrivacyOptionsRequirementStatus.unknown) {
      throw StateError('Privacy requirement unavailable');
    }
    privacyOptionsRequired.value = requirement == PrivacyOptionsRequirementStatus.required;
  }

  Future<void> showPrivacyOptions() async {
    if (!_supported || _disposed || privacyBusy.value ||
        !privacyOptionsRequired.value) return;
    privacyBusy.value = true;
    _consentReady = false;
    _invalidateBanner();
    try {
      final dismissed = Completer<bool>();
      await ConsentForm.showPrivacyOptionsForm((error) {
        if (!dismissed.isCompleted) dismissed.complete(error == null);
      });
      final success = await dismissed.future;
      await _updatePrivacyRequirement();
      _consentReady = success && await ConsentInformation.instance.canRequestAds();
    } catch (_) {
      Get.log('Ads disabled: privacy options unavailable.');
    } finally {
      privacyBusy.value = false;
      if (!_disposed) await _ensureBanner();
    }
  }

  void setStatisticsVisible(bool visible) {
    if (_visible == visible) return;
    _visible = visible;
    _invalidateBanner();
    if (visible) unawaited(_ensureBanner());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _invalidateBanner();
    if (_foreground) unawaited(_ensureBanner());
  }

  bool _current(int generation) => generation == _generation && _eligible;

  Future<void> _ensureBanner() async {
    if (!_eligible || _banner != null || _pendingGeneration == _generation) return;
    final generation = _generation;
    _pendingGeneration = generation;
    try {
      final unitId = defaultTargetPlatform == TargetPlatform.android
          ? AdMobConfig.bannerIdAndroid : AdMobConfig.bannerIdIOS;
      if (!AdMobConfig.isValidBannerId(unitId)) {
        Get.log('Ads disabled: invalid banner configuration.');
        return;
      }
      if (!await ConsentInformation.instance.canRequestAds() || !_current(generation)) return;
      // A shared Future makes initialization single-flight, including failures.
      _initialization ??= MobileAds.instance.initialize();
      await _initialization;
      // Eligibility may have changed while initialization was in flight.
      if (!_current(generation) ||
          !await ConsentInformation.instance.canRequestAds() || !_current(generation)) return;
      final banner = BannerAd(
        adUnitId: unitId,
        size: AdSize.banner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (ad) => unawaited(_acceptBanner(ad, generation)),
          onAdFailedToLoad: (ad, _) {
            if (identical(_banner, ad)) _invalidateBanner();
            else ad.dispose();
            Get.log('Statistics banner unavailable.');
          },
        ),
      );
      _banner = banner;
      await banner.load();
    } catch (_) {
      if (generation == _generation) _invalidateBanner();
      Get.log('Ads disabled: banner initialization unavailable.');
    } finally {
      if (_pendingGeneration == generation) _pendingGeneration = null;
    }
  }

  Future<void> _acceptBanner(Ad ad, int generation) async {
    try {
      if (_current(generation) && identical(_banner, ad) &&
          await ConsentInformation.instance.canRequestAds() &&
          _current(generation) && identical(_banner, ad)) {
        statisticsBanner.value = ad as BannerAd;
        return;
      }
    } catch (_) {
      Get.log('Ads disabled: request eligibility unavailable.');
    }
    if (identical(_banner, ad)) _invalidateBanner();
    else ad.dispose();
  }

  void _invalidateBanner() {
    _generation++;
    statisticsBanner.value = null;
    final banner = _banner;
    _banner = null;
    banner?.dispose();
  }

  void setAdsEnabled(bool enabled) {
    _storage.adsEnabled = enabled;
    _invalidateBanner();
    if (enabled) unawaited(_ensureBanner());
  }

  void reloadAllBanners() {
    _invalidateBanner();
    unawaited(_ensureBanner());
  }

  bool get adsEnabled => _storage.adsEnabled;

  // ---- Interstitial (after the interval routine selection) and rewarded ----
  // debugPrint stays active in release; messages never include unit IDs.
  void _fullScreenLog(String message) =>
      debugPrint('[DailyFocusAds] $message');

  final InterstitialFrequencyCap _cap = InterstitialFrequencyCap();
  InterstitialAd? _interstitial;
  bool _interstitialLoading = false;

  bool get _fullScreenAllowed =>
      _supported &&
      defaultTargetPlatform == TargetPlatform.android &&
      !_disposed &&
      _started &&
      _foreground &&
      _consentReady &&
      !privacyBusy.value &&
      _storage.adsEnabled;

  /// Loads an interstitial in the background. Never throws, never blocks.
  Future<void> preloadInterstitial() async {
    if (!_fullScreenAllowed || _interstitial != null || _interstitialLoading) {
      return;
    }
    final unitId = AdMobConfig.interstitialIdAndroid;
    if (!AdMobConfig.isValidInterstitialId(unitId)) return;
    _interstitialLoading = true;
    try {
      if (!await ConsentInformation.instance.canRequestAds()) return;
      _initialization ??= MobileAds.instance.initialize();
      await _initialization;
      await InterstitialAd.load(
        adUnitId: unitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            if (_disposed) {
              ad.dispose();
            } else {
              _interstitial = ad;
            }
          },
          onAdFailedToLoad: (error) => _fullScreenLog(
            'Interstitial load failed: code=${error.code}',
          ),
        ),
      );
    } catch (error) {
      _fullScreenLog('Interstitial preload failed: $error');
    } finally {
      _interstitialLoading = false;
    }
  }

  /// Call once when the user confirms an exercise selection. Completes when
  /// the ad is dismissed, or immediately when nothing is shown. Never throws.
  Future<void> showSelectionInterstitial() async {
    try {
      _cap.registerRoutine();
      final ad = _interstitial;
      final allowed = _fullScreenAllowed &&
          _cap.shouldShow(
            isFirstSession: _firstSession,
            adsEnabled: _storage.adsEnabled,
            consentReady: _consentReady,
          );
      if (!allowed || ad == null) {
        unawaited(preloadInterstitial());
        return;
      }
      _interstitial = null;
      final done = Completer<void>();
      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdShowedFullScreenContent: (_) => _cap.markShown(),
        onAdDismissedFullScreenContent: (shown) {
          shown.dispose();
          if (!done.isCompleted) done.complete();
        },
        onAdFailedToShowFullScreenContent: (shown, error) {
          _fullScreenLog('Interstitial show failed: code=${error.code}');
          shown.dispose();
          if (!done.isCompleted) done.complete();
        },
      );
      await ad.show();
      await done.future.timeout(const Duration(minutes: 2), onTimeout: () {});
      unawaited(preloadInterstitial());
    } catch (error) {
      _fullScreenLog('Interstitial flow failed: $error');
    }
  }

  /// Optional rewarded ad. Returns true only when the reward was earned.
  /// Opt-in by the caller (the user taps a button); never automatic.
  Future<bool> showRewarded() async {
    try {
      if (!_fullScreenAllowed) return false;
      final unitId = AdMobConfig.rewardedIdAndroid;
      if (!AdMobConfig.isValidRewardedId(unitId)) return false;
      if (!await ConsentInformation.instance.canRequestAds()) return false;
      _initialization ??= MobileAds.instance.initialize();
      await _initialization;
      final loaded = Completer<RewardedAd?>();
      await RewardedAd.load(
        adUnitId: unitId,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) => loaded.complete(ad),
          onAdFailedToLoad: (_) => loaded.complete(null),
        ),
      );
      final ad = await loaded.future
          .timeout(const Duration(seconds: 10), onTimeout: () => null);
      if (ad == null) return false;
      var earned = false;
      final dismissed = Completer<void>();
      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (shown) {
          shown.dispose();
          if (!dismissed.isCompleted) dismissed.complete();
        },
        onAdFailedToShowFullScreenContent: (shown, _) {
          shown.dispose();
          if (!dismissed.isCompleted) dismissed.complete();
        },
      );
      await ad.show(onUserEarnedReward: (_, __) => earned = true);
      await dismissed.future.timeout(const Duration(minutes: 2), onTimeout: () {});
      return earned;
    } catch (error) {
      _fullScreenLog('Rewarded flow failed: $error');
      return false;
    }
  }

  void dispose() {
    _disposed = true;
    _interstitial?.dispose();
    _interstitial = null;
    WidgetsBinding.instance.removeObserver(this);
    _invalidateBanner();
  }
}
