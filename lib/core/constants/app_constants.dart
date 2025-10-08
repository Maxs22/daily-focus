class AppConstants {
  // Tiempos por defecto (en minutos)
  static const int defaultPomodoroTime = 25;
  static const int defaultShortBreakTime = 5;
  static const int defaultLongBreakTime = 15;
  
  // Configuración de Pomodoro
  static const int defaultPomodorosUntilLongBreak = 4;
  static const int defaultDailyGoal = 8;
  
  // Colores del tema
  static const List<String> themeColors = [
    '#4CAF50', // Verde
    '#2196F3', // Azul
    '#FF9800', // Naranja
    '#9C27B0', // Púrpura
    '#F44336', // Rojo
    '#00BCD4', // Cian
    '#8BC34A', // Verde claro
    '#FFC107', // Amarillo
    '#795548', // Marrón
    '#607D8B', // Azul gris
    '#E91E63', // Rosa
    '#3F51B5', // Índigo
    '#FF5722', // Rojo profundo
    '#009688', // Verde azulado
    '#673AB7', // Púrpura profundo
  ];
  
  // Sonidos disponibles
  static const List<String> soundThemes = [
    'classic',
    'nature',
    'digital',
    'minimal',
  ];
  
  // Configuración de anuncios - DEPRECADO
  // Usar AdMobConfig en lib/core/config/admob_config.dart
  static const String bannerAdUnitIdAndroid = 'ca-app-pub-9060321586438242/1042122189';
  static const String bannerAdUnitIdIOS = 'ca-app-pub-9060321586438242/1042122189';
  
  static const String interstitialAdUnitIdAndroid = 'ca-app-pub-9060321586438242/8337431926';
  static const String interstitialAdUnitIdIOS = 'ca-app-pub-9060321586438242/8337431926';
  
  // Configuración de Firebase
  static const String firebaseCollectionUsers = 'users';
  static const String firebaseCollectionSessions = 'sessions';
  static const String firebaseCollectionStatistics = 'statistics';
}
