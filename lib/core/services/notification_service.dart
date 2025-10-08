import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:timezone/timezone.dart' as tz;
import 'storage_service.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  
  // Inyección de dependencias lazy (SOLID - Dependency Inversion)
  StorageService get _storage => Get.find<StorageService>();

  Future<void> init() async {
    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
      // Configuración para despertar el dispositivo
    );
    
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    
    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );
    
    // Solicitar permisos de notificación
    await _requestPermissions();
  }
  
  /// Solicitar permisos de notificación
  Future<void> _requestPermissions() async {
    // Android 13+ requiere permiso explícito
    final androidPlugin = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    
    if (androidPlugin != null) {
      await androidPlugin.requestNotificationsPermission();
      await androidPlugin.requestExactAlarmsPermission();
    }
    
    // iOS permisos
    final iosPlugin = _notifications.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    
    if (iosPlugin != null) {
      await iosPlugin.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    }
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Manejar cuando el usuario toca una notificación
    Get.log('Notificación tocada: ${response.payload}');
  }

  /// Programar notificación para despertar la app
  Future<void> scheduleTimerNotification({
    required int id,
    required String title,
    required String body,
    required Duration delay,
  }) async {
    if (!_storage.showNotifications) return;

    final scheduledTime = tz.TZDateTime.now(tz.local).add(delay);

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'pomodoro_timer_channel',
      'Timer Pomodoro',
      channelDescription: 'Notificaciones de timer en segundo plano',
      importance: Importance.max,
      priority: Priority.max,
      icon: '@mipmap/ic_launcher',
      playSound: true,
      enableVibration: true,
      fullScreenIntent: true, // Despertar pantalla
      category: AndroidNotificationCategory.alarm,
      visibility: NotificationVisibility.public,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.timeSensitive,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.zonedSchedule(
      id,
      title,
      body,
      scheduledTime,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle, // Funciona aunque esté en reposo
    );
  }

  Future<void> showPomodoroCompleteNotification() async {
    if (!_storage.showNotifications) return;

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'pomodoro_channel',
      'Notificaciones Pomodoro',
      channelDescription: 'Notificaciones para completar sesiones Pomodoro',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      playSound: true,
      enableVibration: true,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      1,
      '¡Pomodoro completado! 🍅',
      '¡Excelente trabajo! Es hora de tomar un descanso.',
      details,
      payload: 'pomodoro_complete',
    );
  }

  Future<void> showBreakCompleteNotification() async {
    if (!_storage.showNotifications) return;

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'pomodoro_channel',
      'Notificaciones Pomodoro',
      channelDescription: 'Notificaciones para completar descansos',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      2,
      '¡Descanso terminado! ⏰',
      '¡Es hora de volver al trabajo!',
      details,
      payload: 'break_complete',
    );
  }

  Future<void> showDailyGoalAchievedNotification() async {
    if (!_storage.showNotifications) return;

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'pomodoro_channel',
      'Notificaciones Pomodoro',
      channelDescription: 'Notificaciones para metas diarias',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      3,
      '¡Meta diaria alcanzada! 🎉',
      '¡Felicitaciones! Has completado tu objetivo del día.',
      details,
      payload: 'daily_goal_achieved',
    );
  }

  Future<void> scheduleBreakReminder(int minutes) async {
    if (!_storage.showNotifications) return;

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'pomodoro_channel',
      'Notificaciones Pomodoro',
      channelDescription: 'Recordatorios de descanso',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      4,
      '¡Hora de descansar! 😴',
      'Has estado trabajando por un tiempo. ¿Por qué no tomas un descanso?',
      details,
      payload: 'break_reminder',
    );
  }

  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }
}
