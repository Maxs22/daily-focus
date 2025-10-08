import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Configuración de AdMob para diferentes entornos
/// Carga automáticamente desde archivos .env
class AdMobConfig {
  // Detectar automáticamente el entorno
  static bool get isDevelopment {
    // En producción, el assert no se ejecuta
    bool isDebug = false;
    assert(isDebug = true);
    return isDebug;
  }
  
  // ============================================
  // DESARROLLO - IDs de prueba de Google
  // ============================================
  static const String _devAppIdAndroid = 'ca-app-pub-3940256099942544~3347511713';
  static const String _devAppIdIOS = 'ca-app-pub-3940256099942544~1458002511';
  
  static const String _devBannerAndroid = 'ca-app-pub-3940256099942544/6300978111';
  static const String _devBannerIOS = 'ca-app-pub-3940256099942544/2934735716';
  
  static const String _devInterstitialAndroid = 'ca-app-pub-3940256099942544/1033173712';
  static const String _devInterstitialIOS = 'ca-app-pub-3940256099942544/4411468910';
  
  // ============================================
  // PRODUCCIÓN - IDs reales de AdMob
  // ============================================
  static const String _prodAppIdAndroid = 'ca-app-pub-9060321586438242~1420669787';
  static const String _prodAppIdIOS = 'ca-app-pub-9060321586438242~1420669787';
  
  static const String _prodBannerAndroid = 'ca-app-pub-9060321586438242/1042122189';
  static const String _prodBannerIOS = 'ca-app-pub-9060321586438242/1042122189';
  
  static const String _prodInterstitialAndroid = 'ca-app-pub-9060321586438242/8337431926';
  static const String _prodInterstitialIOS = 'ca-app-pub-9060321586438242/8337431926';
  
  // ============================================
  // Getters automáticos según el entorno
  // ============================================
  
  /// App ID según plataforma y entorno (desde .env o fallback)
  static String get appIdAndroid {
    try {
      return dotenv.get('ADMOB_APP_ID_ANDROID', fallback: isDevelopment ? _devAppIdAndroid : _prodAppIdAndroid);
    } catch (e) {
      return isDevelopment ? _devAppIdAndroid : _prodAppIdAndroid;
    }
  }
  
  static String get appIdIOS {
    try {
      return dotenv.get('ADMOB_APP_ID_IOS', fallback: isDevelopment ? _devAppIdIOS : _prodAppIdIOS);
    } catch (e) {
      return isDevelopment ? _devAppIdIOS : _prodAppIdIOS;
    }
  }
  
  /// Banner ID según plataforma y entorno (desde .env o fallback)
  static String get bannerIdAndroid {
    try {
      return dotenv.get('ADMOB_BANNER_ANDROID', fallback: isDevelopment ? _devBannerAndroid : _prodBannerAndroid);
    } catch (e) {
      return isDevelopment ? _devBannerAndroid : _prodBannerAndroid;
    }
  }
  
  static String get bannerIdIOS {
    try {
      return dotenv.get('ADMOB_BANNER_IOS', fallback: isDevelopment ? _devBannerIOS : _prodBannerIOS);
    } catch (e) {
      return isDevelopment ? _devBannerIOS : _prodBannerIOS;
    }
  }
  
  /// Intersticial ID según plataforma y entorno (desde .env o fallback)
  static String get interstitialIdAndroid {
    try {
      return dotenv.get('ADMOB_INTERSTITIAL_ANDROID', fallback: isDevelopment ? _devInterstitialAndroid : _prodInterstitialAndroid);
    } catch (e) {
      return isDevelopment ? _devInterstitialAndroid : _prodInterstitialAndroid;
    }
  }
  
  static String get interstitialIdIOS {
    try {
      return dotenv.get('ADMOB_INTERSTITIAL_IOS', fallback: isDevelopment ? _devInterstitialIOS : _prodInterstitialIOS);
    } catch (e) {
      return isDevelopment ? _devInterstitialIOS : _prodInterstitialIOS;
    }
  }
  
  // ============================================
  // Configuración de comportamiento
  // ============================================
  
  /// Cooldown entre intersticiales (minutos)
  static const int interstitialCooldownMinutes = 5;
  
  /// Pomodoros para mostrar intersticial
  static const int pomodorosForInterstitial = 4;
  
  /// Mostrar intersticial al alcanzar meta
  static const bool showInterstitialOnGoalAchieved = true;
  
  /// Información del entorno actual
  static String get environmentInfo {
    return isDevelopment 
        ? '🧪 DESARROLLO (IDs de prueba)' 
        : '🚀 PRODUCCIÓN (IDs reales)';
  }
}

