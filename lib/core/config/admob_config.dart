import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Configuración de AdMob para diferentes entornos
/// Carga automáticamente desde archivos .env
class AdMobConfig {
  // Debug AND profile must never request production inventory.
  static bool get isDevelopment => !kReleaseMode;
  
  // ============================================
  // DESARROLLO - IDs de prueba de Google
  // ============================================
  static const String _devAppIdAndroid = 'ca-app-pub-3940256099942544~3347511713';
  static const String _devAppIdIOS = 'ca-app-pub-3940256099942544~1458002511';
  
  static const String _devBannerAndroid = 'ca-app-pub-3940256099942544/6300978111';
  static const String _devBannerIOS = 'ca-app-pub-3940256099942544/2934735716';
  

  // ============================================
  // PRODUCCIÓN - IDs reales de AdMob
  // ============================================
  static const String _prodAppIdAndroid = 'ca-app-pub-9060321586438242~1420669787';
  static const String _prodAppIdIOS = 'ca-app-pub-9060321586438242~1420669787';
  
  static const String _prodBannerAndroid = 'ca-app-pub-9060321586438242/1635859645';
  static const String _prodBannerIOS = 'ca-app-pub-9060321586438242/1042122189';
  static const String _prodBannerPomodoroAndroid = 'ca-app-pub-9060321586438242/5913420504';
  static const String _prodBannerStatisticsAndroid = 'ca-app-pub-9060321586438242/3037488499';
  

  // ============================================
  // Getters automáticos según el entorno
  // ============================================
  
  /// App ID según plataforma y entorno (desde .env o fallback)
  static String get appIdAndroid {
    if (isDevelopment) return _devAppIdAndroid;
    try {
      return dotenv.get('ADMOB_APP_ID_ANDROID', fallback: isDevelopment ? _devAppIdAndroid : _prodAppIdAndroid);
    } catch (e) {
      return isDevelopment ? _devAppIdAndroid : _prodAppIdAndroid;
    }
  }
  
  static String get appIdIOS {
    if (isDevelopment) return _devAppIdIOS;
    try {
      return dotenv.get('ADMOB_APP_ID_IOS', fallback: isDevelopment ? _devAppIdIOS : _prodAppIdIOS);
    } catch (e) {
      return isDevelopment ? _devAppIdIOS : _prodAppIdIOS;
    }
  }
  
  /// Banner ID según plataforma y entorno (desde .env o fallback)
  static String get bannerIdAndroid {
    if (isDevelopment) return _devBannerAndroid;
    try {
      return dotenv.get('ADMOB_BANNER_ANDROID', fallback: isDevelopment ? _devBannerAndroid : _prodBannerAndroid);
    } catch (e) {
      return isDevelopment ? _devBannerAndroid : _prodBannerAndroid;
    }
  }
  
  static String get bannerIdIOS {
    if (isDevelopment) return _devBannerIOS;
    try {
      return dotenv.get('ADMOB_BANNER_IOS', fallback: isDevelopment ? _devBannerIOS : _prodBannerIOS);
    } catch (e) {
      return isDevelopment ? _devBannerIOS : _prodBannerIOS;
    }
  }
  
  /// Own unit for the Pomodoro screen, to report its earnings apart.
  static String get bannerPomodoroIdAndroid {
    if (isDevelopment) return _devBannerAndroid;
    final id = _fromEnv('ADMOB_BANNER_POMODORO_ANDROID');
    return id.isEmpty ? _prodBannerPomodoroAndroid : id;
  }

  /// Own unit shared by both Statistics banners.
  static String get bannerStatisticsIdAndroid {
    if (isDevelopment) return _devBannerAndroid;
    final id = _fromEnv('ADMOB_BANNER_STATISTICS_ANDROID');
    return id.isEmpty ? _prodBannerStatisticsAndroid : id;
  }

  /// Reject malformed/empty IDs and Google's sample publisher in release.
  /// Never log the configured value.
  static bool isValidBannerId(String id) {
    if (!RegExp(r'^ca-app-pub-[0-9]{16}/[0-9]{10}$').hasMatch(id)) return false;
    return !kReleaseMode || !id.startsWith('ca-app-pub-3940256099942544/');
  }
  
  // ============================================
  // Interstitial y recompensado
  // ============================================
  // Dev: IDs de prueba de Google. Producción: solo desde .env, SIN valor por
  // defecto; si falta o es inválido la función queda deshabilitada.
  static const String _devInterstitialAndroid =
      'ca-app-pub-3940256099942544/1033173712';
  static const String _devRewardedAndroid =
      'ca-app-pub-3940256099942544/5224354917';

  static String _fromEnv(String key) {
    try {
      return dotenv.get(key, fallback: '');
    } catch (_) {
      return '';
    }
  }

  static String get interstitialIdAndroid => isDevelopment
      ? _devInterstitialAndroid
      : _fromEnv('ADMOB_INTERSTITIAL_ANDROID');

  static String get rewardedIdAndroid => isDevelopment
      ? _devRewardedAndroid
      : _fromEnv('ADMOB_REWARDED_ANDROID');

  static bool isValidInterstitialId(String id) => isValidBannerId(id);

  static bool isValidRewardedId(String id) => isValidBannerId(id);

  /// Información del entorno actual
  static String get environmentInfo {
    return isDevelopment 
        ? '🧪 DESARROLLO (IDs de prueba)' 
        : '🚀 PRODUCCIÓN (IDs reales)';
  }
}

