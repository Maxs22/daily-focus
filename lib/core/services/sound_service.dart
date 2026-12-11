import 'package:audioplayers/audioplayers.dart';
import 'package:vibration/vibration.dart';
import 'package:get/get.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../../modules/interval/models/interval_cue_sounds.dart';
import '../../modules/interval/models/interval_plan.dart';
import 'storage_service.dart';

/// Servicio para manejar sonidos y vibraciones del Pomodoro
class SoundService {
  static final SoundService _instance = SoundService._internal();
  factory SoundService() => _instance;
  SoundService._internal();
  
  // Inyección de dependencias lazy
  StorageService get _storage => Get.find<StorageService>();
  
  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;
  bool? _hasVibrator;

  Future<void> init() async {
    if (_isInitialized) return;
    
    try {
      // Verificar si el dispositivo tiene vibrador
      _hasVibrator = await Vibration.hasVibrator();
      
      _isInitialized = true;
      Get.log('SoundService inicializado correctamente');
    } catch (e) {
      Get.log('Error al inicializar SoundService: $e');
    }
  }

  /// Reproducir sonido de Pomodoro completado usando notificación instantánea
  Future<void> playPomodoroCompleteSound() async {
    if (!_storage.playSounds) return;
    
    try {
      // Usar notificación local silenciosa pero con sonido
      const androidDetails = AndroidNotificationDetails(
        'pomodoro_sound',
        'Sonidos Pomodoro',
        channelDescription: 'Sonidos al completar pomodoros',
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
        enableVibration: false, // La vibración la manejamos por separado
        sound: RawResourceAndroidNotificationSound('notification'),
        timeoutAfter: 100, // Auto-descartar después de 100ms
      );
      
      const iOSDetails = DarwinNotificationDetails(
        presentSound: true,
        sound: 'default',
      );
      
      const details = NotificationDetails(
        android: androidDetails,
        iOS: iOSDetails,
      );
      
      // Mostrar y ocultar rápidamente
      await _notificationsPlugin.show(
        9999, // ID temporal
        '', // Sin título
        '', // Sin mensaje
        details,
      );
      
      // Cancelar inmediatamente (el sonido ya se reprodujo)
      await Future.delayed(const Duration(milliseconds: 100));
      await _notificationsPlugin.cancel(9999);
      
      // También vibrar si está activado
      if (_storage.enableVibration) {
        await vibratePomodoro();
      }
    } catch (e) {
      Get.log('Error al reproducir sonido de Pomodoro: $e');
      // Fallback: solo vibrar
      if (_storage.enableVibration) {
        await vibratePomodoro();
      }
    }
  }

  /// Reproducir sonido de descanso completado
  Future<void> playBreakCompleteSound() async {
    if (!_storage.playSounds) return;
    
    try {
      // Sonido más suave para descansos
      const androidDetails = AndroidNotificationDetails(
        'break_sound',
        'Sonidos Descanso',
        channelDescription: 'Sonidos al completar descansos',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        playSound: true,
        enableVibration: false,
        sound: RawResourceAndroidNotificationSound('notification'),
        timeoutAfter: 100,
      );
      
      const iOSDetails = DarwinNotificationDetails(
        presentSound: true,
        sound: 'default',
      );
      
      const details = NotificationDetails(
        android: androidDetails,
        iOS: iOSDetails,
      );
      
      await _notificationsPlugin.show(9998, '', '', details);
      await Future.delayed(const Duration(milliseconds: 100));
      await _notificationsPlugin.cancel(9998);
      
      // También vibrar si está activado
      if (_storage.enableVibration) {
        await vibrateBreak();
      }
    } catch (e) {
      Get.log('Error al reproducir sonido de descanso: $e');
      if (_storage.enableVibration) {
        await vibrateBreak();
      }
    }
  }

  // One player per cue so a countdown beep never cuts a phase sound.
  final Map<IntervalCue, AudioPlayer> _cuePlayers = {};

  // Short sound effect that lowers other audio (music) instead of stopping it.
  static final AudioContext _cueAudioContext = AudioContext(
    android: const AudioContextAndroid(
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.assistanceSonification,
      audioFocus: AndroidAudioFocus.gainTransientMayDuck,
    ),
    iOS: AudioContextIOS(
      category: AVAudioSessionCategory.playback,
      options: const {AVAudioSessionOptions.duckOthers},
    ),
  );

  Future<AudioPlayer> _cuePlayer(IntervalCue cue) async {
    final existing = _cuePlayers[cue];
    if (existing != null) return existing;
    final player = AudioPlayer();
    await player.setAudioContext(_cueAudioContext);
    await player.setReleaseMode(ReleaseMode.stop);
    _cuePlayers[cue] = player;
    return player;
  }

  /// Aviso del entrenamiento por intervalos: beep corto en la cuenta 3-2-1,
  /// tono largo al empezar el ejercicio, doble tono al descansar y melodía
  /// al terminar. Respeta los ajustes de sonido y vibración.
  Future<void> playIntervalCue(IntervalCue cue) async {
    if (_storage.playSounds) {
      try {
        final player = await _cuePlayer(cue);
        await player.stop();
        await player.play(AssetSource(intervalCueSound(cue)), volume: 1.0);
      } catch (e) {
        Get.log('Error al reproducir aviso de intervalo: $e');
      }
    }
    if (!_storage.enableVibration) return;
    switch (cue) {
      case IntervalCue.countdown:
        await vibrateButton();
        break;
      case IntervalCue.workStart:
        await vibrateStart();
        break;
      case IntervalCue.restStart:
        await vibrateBreak();
        break;
      case IntervalCue.finished:
        await vibratePomodoro();
        break;
    }
  }

  /// Reproducir sonido al iniciar timer
  Future<void> playStartSound() async {
    if (!_storage.playSounds) return;
    
    try {
      const androidDetails = AndroidNotificationDetails(
        'start_sound',
        'Sonidos Inicio',
        channelDescription: 'Sonidos al iniciar timers',
        importance: Importance.low,
        priority: Priority.low,
        playSound: true,
        enableVibration: false,
        sound: RawResourceAndroidNotificationSound('notification'),
        timeoutAfter: 50,
      );
      
      const iOSDetails = DarwinNotificationDetails(
        presentSound: true,
        sound: 'default',
      );
      
      const details = NotificationDetails(
        android: androidDetails,
        iOS: iOSDetails,
      );
      
      await _notificationsPlugin.show(9997, '', '', details);
      await Future.delayed(const Duration(milliseconds: 50));
      await _notificationsPlugin.cancel(9997);
      
      // También vibrar si está activado
      if (_storage.enableVibration) {
        await vibrateStart();
      }
    } catch (e) {
      Get.log('Error al reproducir sonido de inicio: $e');
      if (_storage.enableVibration) {
        await vibrateStart();
      }
    }
  }

  /// Reproducir sonido de tick (cada segundo)
  /// Deshabilitado para no ser molesto
  Future<void> playTickSound() async {
    // Deshabilitado - sería muy molesto
    return;
  }

  /// Vibrar al completar Pomodoro
  Future<void> vibratePomodoro() async {
    if (!_storage.enableVibration) return;
    if (_hasVibrator != true) return;
    
    try {
      // Patrón de vibración: largo-corto-largo (éxito)
      await Vibration.vibrate(
        pattern: [0, 500, 200, 300, 200, 500],
        intensities: [0, 255, 0, 200, 0, 255],
      );
    } catch (e) {
      Get.log('Error al vibrar: $e');
    }
  }

  /// Vibrar al completar descanso
  Future<void> vibrateBreak() async {
    if (!_storage.enableVibration) return;
    if (_hasVibrator != true) return;
    
    try {
      // Patrón de vibración: dos cortos (notificación suave)
      await Vibration.vibrate(
        pattern: [0, 200, 100, 200],
        intensities: [0, 150, 0, 150],
      );
    } catch (e) {
      Get.log('Error al vibrar: $e');
    }
  }

  /// Vibración simple al tocar botones
  Future<void> vibrateButton() async {
    if (!_storage.enableVibration) return;
    if (_hasVibrator != true) return;
    
    try {
      await Vibration.vibrate(duration: 50, amplitude: 100);
    } catch (e) {
      Get.log('Error al vibrar: $e');
    }
  }

  /// Vibración al iniciar timer
  Future<void> vibrateStart() async {
    if (!_storage.enableVibration) return;
    if (_hasVibrator != true) return;
    
    try {
      await Vibration.vibrate(duration: 100, amplitude: 150);
    } catch (e) {
      Get.log('Error al vibrar: $e');
    }
  }

  /// Reproducir sonido de prueba
  Future<void> playTestSound() async {
    try {
      await playPomodoroCompleteSound();
    } catch (e) {
      Get.log('Error al probar sonido/vibración: $e');
    }
  }

  /// Detener cualquier vibración en curso
  Future<void> stop() async {
    try {
      await Vibration.cancel();
      // Cancelar cualquier notificación temporal de sonido
      await _notificationsPlugin.cancel(9999);
      await _notificationsPlugin.cancel(9998);
      await _notificationsPlugin.cancel(9997);
    } catch (e) {
      Get.log('Error al detener sonido/vibración: $e');
    }
  }

  /// Liberar recursos
  void dispose() {
    // No hay recursos que liberar para notificaciones
  }
}