import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:get/get.dart';
import '../config/admob_config.dart';
import 'storage_service.dart';

class AdsService {
  static final AdsService _instance = AdsService._internal();
  factory AdsService() => _instance;
  AdsService._internal();

  // Inyección de dependencias lazy (SOLID - Dependency Inversion)
  StorageService get _storage => Get.find<StorageService>();
  
  // Múltiples banners para diferentes pantallas
  BannerAd? _pomodoroBannerAd;
  BannerAd? _statisticsBannerAd;
  BannerAd? _settingsBannerAd;
  
  bool _isPomodoroAdReady = false;
  bool _isStatisticsAdReady = false;
  bool _isSettingsAdReady = false;

  // Anuncio intersticial
  InterstitialAd? _interstitialAd;
  bool _isInterstitialAdReady = false;
  DateTime? _lastInterstitialShown;
  
  // Cooldown entre intersticiales (5 minutos)
  static const Duration _interstitialCooldown = Duration(minutes: 5);

  // Getters
  bool get isPomodoroAdReady => _isPomodoroAdReady;
  bool get isStatisticsAdReady => _isStatisticsAdReady;
  bool get isSettingsAdReady => _isSettingsAdReady;
  bool get isInterstitialAdReady => _isInterstitialAdReady;

  // Inicializar Mobile Ads
  Future<void> init() async {
    try {
      Get.log('Inicializando AdMob - ${AdMobConfig.environmentInfo}');
      await MobileAds.instance.initialize();
      
      // Verificar si los anuncios están habilitados
      if (_storage.adsEnabled) {
        _loadAllBannerAds();
        _loadInterstitialAd();
      }
    } catch (e) {
      Get.log('Error al inicializar anuncios: $e');
    }
  }

  // Cargar todos los banners
  void _loadAllBannerAds() {
    _loadPomodoroBanner();
    _loadStatisticsBanner();
    _loadSettingsBanner();
  }

  // Cargar banner de Pomodoro
  void _loadPomodoroBanner() {
    _pomodoroBannerAd = BannerAd(
      adUnitId: _getBannerAdUnitId(),
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          Get.log('Pomodoro banner ad loaded');
          _isPomodoroAdReady = true;
        },
        onAdFailedToLoad: (ad, error) {
          Get.log('Pomodoro banner ad failed: $error');
          ad.dispose();
          _pomodoroBannerAd = null;
          _isPomodoroAdReady = false;
        },
      ),
    );
    _pomodoroBannerAd?.load();
  }

  // Cargar banner de Estadísticas
  void _loadStatisticsBanner() {
    _statisticsBannerAd = BannerAd(
      adUnitId: _getBannerAdUnitId(),
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          Get.log('Statistics banner ad loaded');
          _isStatisticsAdReady = true;
        },
        onAdFailedToLoad: (ad, error) {
          Get.log('Statistics banner ad failed: $error');
          ad.dispose();
          _statisticsBannerAd = null;
          _isStatisticsAdReady = false;
        },
      ),
    );
    _statisticsBannerAd?.load();
  }

  // Cargar banner de Settings
  void _loadSettingsBanner() {
    _settingsBannerAd = BannerAd(
      adUnitId: _getBannerAdUnitId(),
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          Get.log('Settings banner ad loaded');
          _isSettingsAdReady = true;
        },
        onAdFailedToLoad: (ad, error) {
          Get.log('Settings banner ad failed: $error');
          ad.dispose();
          _settingsBannerAd = null;
          _isSettingsAdReady = false;
        },
      ),
    );
    _settingsBannerAd?.load();
  }

  // Obtener ID de unidad de anuncio según la plataforma y entorno
  String _getBannerAdUnitId() {
    // Automáticamente usa desarrollo o producción según AdMobConfig
    return AdMobConfig.bannerIdAndroid; // Android
    // return AdMobConfig.bannerIdIOS; // iOS - cambiar cuando sea necesario
  }

  String _getInterstitialAdUnitId() {
    // Automáticamente usa desarrollo o producción según AdMobConfig
    return AdMobConfig.interstitialIdAndroid; // Android
    // return AdMobConfig.interstitialIdIOS; // iOS - cambiar cuando sea necesario
  }

  // Cargar anuncio intersticial
  void _loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: _getInterstitialAdUnitId(),
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isInterstitialAdReady = true;
          
          // Configurar callbacks del anuncio
          _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
            onAdShowedFullScreenContent: (ad) {
              Get.log('Intersticial mostrado');
            },
            onAdDismissedFullScreenContent: (ad) {
              Get.log('Intersticial cerrado');
              ad.dispose();
              _isInterstitialAdReady = false;
              // Precargar el siguiente
              _loadInterstitialAd();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              Get.log('Error al mostrar intersticial: $error');
              ad.dispose();
              _isInterstitialAdReady = false;
              _loadInterstitialAd();
            },
          );
          
          Get.log('Anuncio intersticial cargado y listo');
        },
        onAdFailedToLoad: (error) {
          Get.log('Error al cargar intersticial: $error');
          _isInterstitialAdReady = false;
          // Reintentar después de 30 segundos
          Future.delayed(const Duration(seconds: 30), () {
            _loadInterstitialAd();
          });
        },
      ),
    );
  }

  /// Mostrar anuncio intersticial con cooldown
  Future<void> showInterstitialAd({String? reason}) async {
    if (!_storage.adsEnabled) return;
    
    // Verificar cooldown
    if (_lastInterstitialShown != null) {
      final timeSinceLastAd = DateTime.now().difference(_lastInterstitialShown!);
      if (timeSinceLastAd < _interstitialCooldown) {
        Get.log('Intersticial en cooldown: ${_interstitialCooldown.inMinutes - timeSinceLastAd.inMinutes} min restantes');
        return;
      }
    }

    if (_isInterstitialAdReady && _interstitialAd != null) {
      Get.log('Mostrando intersticial${reason != null ? " - $reason" : ""}');
      
      try {
        await _interstitialAd!.show();
        _lastInterstitialShown = DateTime.now();
      } catch (e) {
        Get.log('Error al mostrar intersticial: $e');
      }
    } else {
      Get.log('Intersticial no está listo aún');
      // Intentar cargar si no está listo
      if (!_isInterstitialAdReady) {
        _loadInterstitialAd();
      }
    }
  }

  // Mostrar banner de Pomodoro
  Widget buildPomodoroBannerAd() {
    if (!_storage.adsEnabled || !_isPomodoroAdReady || _pomodoroBannerAd == null) {
      return const SizedBox.shrink();
    }

    return Container(
      alignment: Alignment.center,
      width: _pomodoroBannerAd!.size.width.toDouble(),
      height: _pomodoroBannerAd!.size.height.toDouble(),
      child: AdWidget(ad: _pomodoroBannerAd!),
    );
  }

  // Mostrar banner de Estadísticas
  Widget buildStatisticsBannerAd() {
    if (!_storage.adsEnabled || !_isStatisticsAdReady || _statisticsBannerAd == null) {
      return const SizedBox.shrink();
    }

    return Container(
      alignment: Alignment.center,
      width: _statisticsBannerAd!.size.width.toDouble(),
      height: _statisticsBannerAd!.size.height.toDouble(),
      child: AdWidget(ad: _statisticsBannerAd!),
    );
  }

  // Mostrar banner de Settings
  Widget buildSettingsBannerAd() {
    if (!_storage.adsEnabled || !_isSettingsAdReady || _settingsBannerAd == null) {
      return const SizedBox.shrink();
    }

    return Container(
      alignment: Alignment.center,
      width: _settingsBannerAd!.size.width.toDouble(),
      height: _settingsBannerAd!.size.height.toDouble(),
      child: AdWidget(ad: _settingsBannerAd!),
    );
  }

  // Habilitar/deshabilitar anuncios
  void setAdsEnabled(bool enabled) {
    _storage.adsEnabled = enabled;
    
    if (enabled) {
      _loadAllBannerAds();
    } else {
      _disposeAllBanners();
    }
  }

  // Liberar recursos de todos los banners
  void _disposeAllBanners() {
    _pomodoroBannerAd?.dispose();
    _pomodoroBannerAd = null;
    _isPomodoroAdReady = false;
    
    _statisticsBannerAd?.dispose();
    _statisticsBannerAd = null;
    _isStatisticsAdReady = false;
    
    _settingsBannerAd?.dispose();
    _settingsBannerAd = null;
    _isSettingsAdReady = false;

    _interstitialAd?.dispose();
    _interstitialAd = null;
    _isInterstitialAdReady = false;
  }

  // Recargar todos los anuncios
  void reloadAllBanners() {
    if (_storage.adsEnabled) {
      _disposeAllBanners();
      _loadAllBannerAds();
    }
  }

  // Verificar si los anuncios están habilitados
  bool get adsEnabled => _storage.adsEnabled;

  // Limpiar recursos
  void dispose() {
    _disposeAllBanners();
  }
}
