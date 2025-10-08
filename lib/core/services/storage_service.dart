import 'package:get_storage/get_storage.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  late GetStorage _storage;

  Future<void> init() async {
    await GetStorage.init();
    _storage = GetStorage();
  }

  GetStorage _getStorage() {
    try {
      return _storage;
    } catch (e) {
      // Si no está inicializado, usar GetStorage directamente
      return GetStorage();
    }
  }

  // Configuración de Pomodoro
  int get pomodoroDuration => _getStorage().read('pomodoro_duration') ?? 25;
  set pomodoroDuration(int value) => _getStorage().write('pomodoro_duration', value);

  int get shortBreakDuration => _getStorage().read('short_break_duration') ?? 5;
  set shortBreakDuration(int value) => _getStorage().write('short_break_duration', value);

  int get longBreakDuration => _getStorage().read('long_break_duration') ?? 15;
  set longBreakDuration(int value) => _getStorage().write('long_break_duration', value);

  int get pomodorosUntilLongBreak => _getStorage().read('pomodoros_until_long_break') ?? 4;
  set pomodorosUntilLongBreak(int value) => _getStorage().write('pomodoros_until_long_break', value);

  int get dailyGoal => _getStorage().read('daily_goal') ?? 8;
  set dailyGoal(int value) => _getStorage().write('daily_goal', value);

  // Configuración de tema
  String get themeColor => _getStorage().read('theme_color') ?? '#4CAF50';
  set themeColor(String value) => _getStorage().write('theme_color', value);

  bool get isDarkMode => _getStorage().read('is_dark_mode') ?? false;
  set isDarkMode(bool value) => _getStorage().write('is_dark_mode', value);

  // Configuración de sonidos
  String get notificationSound => _getStorage().read('notification_sound') ?? 'classic';
  set notificationSound(String value) => _getStorage().write('notification_sound', value);

  String get alarmSound => _getStorage().read('alarm_sound') ?? 'classic';
  set alarmSound(String value) => _getStorage().write('alarm_sound', value);

  // Configuración de notificaciones
  bool get vibrationEnabled => _getStorage().read('vibration_enabled') ?? true;
  set vibrationEnabled(bool value) => _getStorage().write('vibration_enabled', value);

  // Alias para mantener compatibilidad con SoundService
  bool get enableVibration => vibrationEnabled;
  set enableVibration(bool value) => vibrationEnabled = value;

  bool get playSounds => _getStorage().read('play_sounds') ?? true;
  set playSounds(bool value) => _getStorage().write('play_sounds', value);

  bool get autoStartBreaks => _getStorage().read('auto_start_breaks') ?? false;
  set autoStartBreaks(bool value) => _getStorage().write('auto_start_breaks', value);

  bool get autoStartPomodoros => _getStorage().read('auto_start_pomodoros') ?? false;
  set autoStartPomodoros(bool value) => _getStorage().write('auto_start_pomodoros', value);

  bool get showNotifications => _getStorage().read('show_notifications') ?? true;
  set showNotifications(bool value) => _getStorage().write('show_notifications', value);

  bool get keepScreenOn => _getStorage().read('keep_screen_on') ?? false;
  set keepScreenOn(bool value) => _getStorage().write('keep_screen_on', value);

  // Estado del timer en background
  Map<String, dynamic>? get timerState => _getStorage().read('timer_state');
  set timerState(Map<String, dynamic>? value) => _getStorage().write('timer_state', value);

  void clearTimerState() => _getStorage().remove('timer_state');

  // Configuración de usuario
  String get userId => _getStorage().read('user_id') ?? '';
  set userId(String value) => _getStorage().write('user_id', value);

  bool get isFirstLaunch => _getStorage().read('is_first_launch') ?? true;
  set isFirstLaunch(bool value) => _getStorage().write('is_first_launch', value);

  // Configuración de anuncios
  bool get adsEnabled => _getStorage().read('ads_enabled') ?? true;
  set adsEnabled(bool value) => _getStorage().write('ads_enabled', value);

  // Limpiar almacenamiento
  Future<void> clearStorage() async {
    await _getStorage().erase();
  }

  // Obtener todos los datos
  Map<String, dynamic> getAllData() {
    return _getStorage().getValues();
  }

  // Guardar datos masivos
  Future<void> saveData(Map<String, dynamic> data) async {
    for (String key in data.keys) {
      _getStorage().write(key, data[key]);
    }
  }
}
