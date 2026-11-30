import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/ads_service.dart';
import '../../../core/theme/theme_controller.dart';
import '../../pomodoro/controllers/pomodoro_controller.dart';

class SettingsController extends GetxController {
  // Servicios - Inyección de dependencias lazy (SOLID - Dependency Inversion)
  StorageService get _storage => Get.find<StorageService>();

  // Configuración de duraciones
  final RxInt _pomodoroDuration = 25.obs;
  final RxInt _shortBreakDuration = 5.obs;
  final RxInt _longBreakDuration = 15.obs;
  final RxInt _pomodorosUntilLongBreak = 4.obs;
  final RxInt _dailyGoal = 8.obs;

  // Configuración de tema - Violeta fijo
  final RxString _themeColor = '#9C27B0'.obs;
  final RxBool _isDarkMode = false.obs;

  // Configuración de sonidos
  final RxString _notificationSound = 'classic'.obs;
  final RxString _alarmSound = 'classic'.obs;
  final RxBool _playSounds = true.obs;

  // Configuración de notificaciones
  final RxBool _vibrationEnabled = true.obs;
  final RxBool _autoStartBreaks = false.obs;
  final RxBool _autoStartPomodoros = false.obs;
  final RxBool _showNotifications = true.obs;
  final RxBool _keepScreenOn = false.obs;

  // Configuración de anuncios
  final RxBool _adsEnabled = true.obs;

  // Getters
  int get pomodoroDuration => _pomodoroDuration.value;
  int get shortBreakDuration => _shortBreakDuration.value;
  int get longBreakDuration => _longBreakDuration.value;
  int get pomodorosUntilLongBreak => _pomodorosUntilLongBreak.value;
  int get dailyGoal => _dailyGoal.value;
  String get themeColor => _themeColor.value;
  bool get isDarkMode => _isDarkMode.value;
  String get notificationSound => _notificationSound.value;
  String get alarmSound => _alarmSound.value;
  bool get playSounds => _playSounds.value;
  bool get vibrationEnabled => _vibrationEnabled.value;
  bool get autoStartBreaks => _autoStartBreaks.value;
  bool get autoStartPomodoros => _autoStartPomodoros.value;
  bool get showNotifications => _showNotifications.value;
  bool get keepScreenOn => _keepScreenOn.value;
  bool get adsEnabled => _adsEnabled.value;

  @override
  void onInit() {
    super.onInit();
    _loadSettings();
  }

  // Cargar configuración desde almacenamiento
  void _loadSettings() {
    _pomodoroDuration.value = _storage.pomodoroDuration;
    _shortBreakDuration.value = _storage.shortBreakDuration;
    _longBreakDuration.value = _storage.longBreakDuration;
    _pomodorosUntilLongBreak.value = _storage.pomodorosUntilLongBreak;
    _dailyGoal.value = _storage.dailyGoal;
    _themeColor.value = _storage.themeColor;
    _isDarkMode.value = _storage.isDarkMode;
    _notificationSound.value = _storage.notificationSound;
    _alarmSound.value = _storage.alarmSound;
    _playSounds.value = _storage.playSounds;
    _vibrationEnabled.value = _storage.vibrationEnabled;
    _autoStartBreaks.value = _storage.autoStartBreaks;
    _autoStartPomodoros.value = _storage.autoStartPomodoros;
    _showNotifications.value = _storage.showNotifications;
    _keepScreenOn.value = _storage.keepScreenOn;
    _adsEnabled.value = _storage.adsEnabled;
  }

  // Actualizar duración de Pomodoro
  void updatePomodoroDuration(int minutes) {
    _pomodoroDuration.value = minutes;
    Get.find<PomodoroController>().updateSettings(pomodoroDuration: minutes);
  }

  // Actualizar duración de receso corto
  void updateShortBreakDuration(int minutes) {
    _shortBreakDuration.value = minutes;
    Get.find<PomodoroController>().updateSettings(shortBreakDuration: minutes);
  }

  // Actualizar duración de descanso largo
  void updateLongBreakDuration(int minutes) {
    _longBreakDuration.value = minutes;
    Get.find<PomodoroController>().updateSettings(longBreakDuration: minutes);
  }

  // Actualizar Pomodoros hasta descanso largo
  void updatePomodorosUntilLongBreak(int count) {
    _pomodorosUntilLongBreak.value = count;
    Get.find<PomodoroController>().updateSettings(pomodorosUntilLongBreak: count);
  }

  // Actualizar meta diaria
  void updateDailyGoal(int goal) {
    _dailyGoal.value = goal;
    Get.find<PomodoroController>().updateSettings(dailyGoal: goal);
  }

  // Actualizar color del tema
  void updateThemeColor(String color) {
    _themeColor.value = color;
    _storage.themeColor = color;
    update(); // Notificar a GetBuilder
  }

  // Actualizar modo oscuro
  void updateDarkMode(bool isDark) {
    _isDarkMode.value = isDark;
    _storage.isDarkMode = isDark;
    
    // Actualizar ThemeController
    try {
      final themeController = Get.find<ThemeController>();
      themeController.setThemeMode(isDark ? ThemeMode.dark : ThemeMode.light);
    } catch (e) {
      Get.log('Error actualizando ThemeController: $e');
    }
    
    update(); // Notificar a GetBuilder para actualizar el tema
  }

  // Actualizar sonido de notificación
  void updateNotificationSound(String sound) {
    _notificationSound.value = sound;
    _storage.notificationSound = sound;
  }

  // Actualizar sonido de alarma
  void updateAlarmSound(String sound) {
    _alarmSound.value = sound;
    _storage.alarmSound = sound;
  }

  // Actualizar reproducción de sonidos
  void updatePlaySounds(bool enabled) {
    _playSounds.value = enabled;
    _storage.playSounds = enabled;
  }

  // Actualizar vibración
  void updateVibration(bool enabled) {
    _vibrationEnabled.value = enabled;
    _storage.vibrationEnabled = enabled;
  }

  // Actualizar inicio automático de descansos
  void updateAutoStartBreaks(bool enabled) {
    _autoStartBreaks.value = enabled;
    _storage.autoStartBreaks = enabled;
  }

  // Actualizar inicio automático de Pomodoros
  void updateAutoStartPomodoros(bool enabled) {
    _autoStartPomodoros.value = enabled;
    _storage.autoStartPomodoros = enabled;
  }

  // Actualizar notificaciones
  void updateShowNotifications(bool enabled) {
    _showNotifications.value = enabled;
    _storage.showNotifications = enabled;
  }

  // Actualizar mantener pantalla encendida
  void updateKeepScreenOn(bool enabled) {
    _keepScreenOn.value = enabled;
    _storage.keepScreenOn = enabled;
  }

  // Actualizar anuncios
  void updateAdsEnabled(bool enabled) {
    _adsEnabled.value = enabled;
    if (Get.isRegistered<AdsService>()) {
      Get.find<AdsService>().setAdsEnabled(enabled);
    } else {
      _storage.adsEnabled = enabled;
    }
  }

  // Restablecer configuración por defecto
  void resetToDefaults() {
    updatePomodoroDuration(25);
    updateShortBreakDuration(5);
    updateLongBreakDuration(15);
    updatePomodorosUntilLongBreak(4);
    updateDailyGoal(8);
    _themeColor.value = '#9C27B0'; // Violeta
    _isDarkMode.value = false;
    _notificationSound.value = 'classic';
    _alarmSound.value = 'classic';
    _playSounds.value = true;
    _vibrationEnabled.value = true;
    _autoStartBreaks.value = false;
    _autoStartPomodoros.value = false;
    _showNotifications.value = true;
    _keepScreenOn.value = false;
    _adsEnabled.value = true;

    // Guardar en almacenamiento
    _storage.themeColor = _themeColor.value;
    _storage.isDarkMode = _isDarkMode.value;
    _storage.notificationSound = _notificationSound.value;
    _storage.alarmSound = _alarmSound.value;
    _storage.playSounds = _playSounds.value;
    _storage.vibrationEnabled = _vibrationEnabled.value;
    _storage.autoStartBreaks = _autoStartBreaks.value;
    _storage.autoStartPomodoros = _autoStartPomodoros.value;
    _storage.showNotifications = _showNotifications.value;
    _storage.keepScreenOn = _keepScreenOn.value;
    updateAdsEnabled(_adsEnabled.value);
    
    Get.snackbar(
      'Configuración Restablecida',
      'Se han aplicado los valores por defecto',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // Exportar configuración
  Map<String, dynamic> exportSettings() {
    return {
      'pomodoroDuration': _pomodoroDuration.value,
      'shortBreakDuration': _shortBreakDuration.value,
      'longBreakDuration': _longBreakDuration.value,
      'pomodorosUntilLongBreak': _pomodorosUntilLongBreak.value,
      'dailyGoal': _dailyGoal.value,
      'themeColor': _themeColor.value,
      'isDarkMode': _isDarkMode.value,
      'notificationSound': _notificationSound.value,
      'alarmSound': _alarmSound.value,
      'vibrationEnabled': _vibrationEnabled.value,
      'autoStartBreaks': _autoStartBreaks.value,
      'autoStartPomodoros': _autoStartPomodoros.value,
      'showNotifications': _showNotifications.value,
      'keepScreenOn': _keepScreenOn.value,
      'adsEnabled': _adsEnabled.value,
    };
  }

  // Importar configuración
  void importSettings(Map<String, dynamic> settings) {
    updatePomodoroDuration(settings['pomodoroDuration'] ?? pomodoroDuration);
    updateShortBreakDuration(settings['shortBreakDuration'] ?? shortBreakDuration);
    updateLongBreakDuration(settings['longBreakDuration'] ?? longBreakDuration);
    updatePomodorosUntilLongBreak(settings['pomodorosUntilLongBreak'] ?? pomodorosUntilLongBreak);
    updateDailyGoal(settings['dailyGoal'] ?? dailyGoal);
    _themeColor.value = settings['themeColor'] ?? _themeColor.value;
    _isDarkMode.value = settings['isDarkMode'] ?? _isDarkMode.value;
    _notificationSound.value = settings['notificationSound'] ?? _notificationSound.value;
    _alarmSound.value = settings['alarmSound'] ?? _alarmSound.value;
    _vibrationEnabled.value = settings['vibrationEnabled'] ?? _vibrationEnabled.value;
    updateAutoStartBreaks(settings['autoStartBreaks'] ?? autoStartBreaks);
    updateAutoStartPomodoros(settings['autoStartPomodoros'] ?? autoStartPomodoros);
    _showNotifications.value = settings['showNotifications'] ?? _showNotifications.value;
    _keepScreenOn.value = settings['keepScreenOn'] ?? _keepScreenOn.value;
    updateAdsEnabled(settings['adsEnabled'] ?? settings['ads_enabled'] ?? adsEnabled);

    // Guardar en almacenamiento
    // Estas preferencias ya se guardaron mediante updateSettings y sus claves reales.
    final remainingSettings = Map<String, dynamic>.from(settings)
      ..removeWhere((key, _) => const {
        'pomodoroDuration',
        'shortBreakDuration',
        'longBreakDuration',
        'pomodorosUntilLongBreak',
        'dailyGoal',
        'autoStartBreaks',
        'autoStartPomodoros',
        'adsEnabled',
        'ads_enabled',
      }.contains(key));
    _storage.saveData(remainingSettings);
  }
}
