import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:get/get.dart';
import '../config/admob_config.dart';
import 'banner_placement.dart';
import 'interstitial_frequency_cap.dart';
import 'storage_service.dart';

/// One banner and its in-flight request per placement.
class _BannerState {
  final view = Rxn<BannerAd>();
  BannerAd? banner;
  int generation = 0;
  int? pendingGeneration;
}

/// Only placements on the selected tab may own a banner. Preference is not consent.
class AdsService with WidgetsBindingObserver {
  static final AdsService _instance = AdsService._internal();
  factory AdsService() => _instance;
  AdsService._internal();

  StorageService get _storage => Get.find<StorageService>();
  final _visibility = BannerVisibility();
  final _banners = {
    for (final placement in BannerPlacement.values) placement: _BannerState(),
  };
  final privacyOptionsRequired = false.obs;
  final privacyBusy = false.obs;
  Future<InitializationStatus>? _initialization;
  bool _started = false;
  bool _disposed = false;
  bool _firstSession = true;
  bool _foreground = false;
  bool _consentReady = false;

  bool get _supported => !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
       defaultTargetPlatform == TargetPlatform.iOS);
  bool get _eligible => _supported && !_disposed && _started &&
      !_firstSession && _foreground && _consentReady &&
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
      if (!_disposed) await _ensureBanners();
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
    _invalidateBanners();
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
      if (!_disposed) await _ensureBanners();
    }
  }

  Rxn<BannerAd> bannerFor(BannerPlacement placement) => _banners[placement]!.view;

  void setVisibleTab(int? tab) {
    if (_visibility.tab == tab) return;
    _visibility.tab = tab;
    _invalidateBanners();
    unawaited(_ensureBanners());
  }

  void mountBanner(BannerPlacement placement) {
    _visibility.mount(placement);
    // Deferred: this runs during build, where observables must not change.
    scheduleMicrotask(() => unawaited(_ensureBanner(placement)));
  }

  void unmountBanner(BannerPlacement placement) {
    _visibility.unmount(placement);
    scheduleMicrotask(() {
      if (!_visibility.isActive(placement)) _invalidateBanner(placement);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _invalidateBanners();
    if (_foreground) unawaited(_ensureBanners());
  }

  bool _current(BannerPlacement placement, int generation) =>
      generation == _banners[placement]!.generation &&
      _eligible &&
      _visibility.isActive(placement);

  Future<void> _ensureBanners() async {
    await Future.wait(BannerPlacement.values.map(_ensureBanner));
  }

  Future<void> _ensureBanner(BannerPlacement placement) async {
    final slot = _banners[placement]!;
    if (!_eligible || !_visibility.isActive(placement) || slot.banner != null ||
        slot.pendingGeneration == slot.generation) return;
    final generation = slot.generation;
    slot.pendingGeneration = generation;
    try {
      final unitId = defaultTargetPlatform != TargetPlatform.android
          ? AdMobConfig.bannerIdIOS
          : placement == BannerPlacement.pomodoro
              ? AdMobConfig.bannerPomodoroIdAndroid
              : AdMobConfig.bannerStatisticsIdAndroid;
      if (!AdMobConfig.isValidBannerId(unitId)) {
        Get.log('Ads disabled: invalid banner configuration.');
        return;
      }
      if (!await ConsentInformation.instance.canRequestAds() ||
          !_current(placement, generation)) return;
      // A shared Future makes initialization single-flight, including failures.
      _initialization ??= MobileAds.instance.initialize();
      await _initialization;
      // Eligibility may have changed while initialization was in flight.
      if (!_current(placement, generation) ||
          !await ConsentInformation.instance.canRequestAds() ||
          !_current(placement, generation)) return;
      final banner = BannerAd(
        adUnitId: unitId,
        size: AdSize.banner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (ad) => unawaited(_acceptBanner(ad, placement, generation)),
          onAdFailedToLoad: (ad, _) {
            if (identical(slot.banner, ad)) _invalidateBanner(placement);
            else ad.dispose();
            Get.log('Banner unavailable: ${placement.name}.');
          },
        ),
      );
      slot.banner = banner;
      await banner.load();
    } catch (_) {
      if (generation == slot.generation) _invalidateBanner(placement);
      Get.log('Ads disabled: banner initialization unavailable.');
    } finally {
      if (slot.pendingGeneration == generation) slot.pendingGeneration = null;
    }
  }

  Future<void> _acceptBanner(
      Ad ad, BannerPlacement placement, int generation) async {
    final slot = _banners[placement]!;
    try {
      if (_current(placement, generation) && identical(slot.banner, ad) &&
          await ConsentInformation.instance.canRequestAds() &&
          _current(placement, generation) && identical(slot.banner, ad)) {
        slot.view.value = ad as BannerAd;
        return;
      }
    } catch (_) {
      Get.log('Ads disabled: request eligibility unavailable.');
    }
    if (identical(slot.banner, ad)) _invalidateBanner(placement);
    else ad.dispose();
  }

  void _invalidateBanner(BannerPlacement placement) {
    final slot = _banners[placement]!;
    slot.generation++;
    slot.view.value = null;
    final banner = slot.banner;
    slot.banner = null;
    banner?.dispose();
  }

  void _invalidateBanners() => BannerPlacement.values.forEach(_invalidateBanner);

  void setAdsEnabled(bool enabled) {
    _storage.adsEnabled = enabled;
    _invalidateBanners();
    if (enabled) unawaited(_ensureBanners());
  }

  void reloadAllBanners() {
    _invalidateBanners();
    unawaited(_ensureBanners());
  }

  bool get adsEnabled => _storage.adsEnabled;

  // ---- Interstitial (after selection and after a finished routine), rewarded ----
  // debugPrint stays active in release; messages never include unit IDs.
  void _fullScreenLog(String message) =>
      debugPrint('[DailyFocusAds] $message');

  final InterstitialFrequencyCap _cap = InterstitialFrequencyCap();
  InterstitialAd? _interstitial;
  bool _interstitialLoading = false;

  bool get _fullScreenAllowed => !_firstSession && _completionAdAllowed;

  /// The completion ad also shows in the first session.
  bool get _completionAdAllowed =>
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
    if (!_completionAdAllowed || _interstitial != null || _interstitialLoading) {
      return;
    }
    final unitId = AdMobConfig.interstitialIdAndroid;
    if (!AdMobConfig.isValidInterstitialId(unitId)) return;
    _interstitialLoading = true;
    try {
      if (!await ConsentInformation.instance.canRequestAds()) {
        _interstitialLoading = false;
        return;
      }
      _initialization ??= MobileAds.instance.initialize();
      await _initialization;
      // Stays true until a callback: load() returns before the ad arrives.
      await InterstitialAd.load(
        adUnitId: unitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            _interstitialLoading = false;
            if (_disposed) {
              ad.dispose();
            } else {
              _interstitial = ad;
            }
          },
          onAdFailedToLoad: (error) {
            _interstitialLoading = false;
            _fullScreenLog('Interstitial load failed: code=${error.code}');
          },
        ),
      );
    } catch (error) {
      _interstitialLoading = false;
      _fullScreenLog('Interstitial preload failed: $error');
    }
  }

  /// Call once when the user confirms an exercise selection. Completes when
  /// the ad is dismissed, or immediately when nothing is shown. Never throws.
  Future<void> showSelectionInterstitial() {
    _cap.registerRoutine();
    return _showInterstitial(requireRoutineCount: true);
  }

  /// Call once when a routine is completed. Same contract as above.
  Future<void> showCompletionInterstitial() =>
      _showCompletion();

  Future<void> _showCompletion() async {
    // The routine is over either way: give a late ad a few seconds to arrive.
    await preloadInterstitial();
    for (var i = 0; i < 20 && _interstitial == null; i++) {
      if (!_interstitialLoading) break;
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
    await _showInterstitial(requireRoutineCount: false);
  }

  Future<void> _showInterstitial({required bool requireRoutineCount}) async {
    try {
      final ad = _interstitial;
      final allowed = (requireRoutineCount
              ? _fullScreenAllowed
              : _completionAdAllowed) &&
          _cap.shouldShow(
            isFirstSession: _firstSession,
            adsEnabled: _storage.adsEnabled,
            consentReady: _consentReady,
            requireRoutineCount: requireRoutineCount,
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
    _invalidateBanners();
  }
}
