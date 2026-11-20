import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:get/get.dart';
import '../config/admob_config.dart';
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

  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _invalidateBanner();
  }
}
