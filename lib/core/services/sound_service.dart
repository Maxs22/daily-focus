import 'package:vibration/vibration.dart';
import 'package:get/get.dart';
import 'storage_service.dart';

/// Servicio para manejar vibraciones del Pomodoro
/// Usa solo vibración del sistema (no requiere archivos de audio)
class SoundService {
  static final SoundService _instance = SoundService._internal();
  factory SoundService() => _instance;
  SoundService._internal();
  
  // Inyección de dependencias lazy
  StorageService get _storage => Get.find<StorageService>();
  
  bool _isInitialized = false;
  bool? _hasVibrator;

  Future<void> init() async {
    if (_isInitialized) return;
    
    try {
      // Verificar si el dispositivo tiene vibrador
      _hasVibrator = await Vibration.hasVibrator();
      
      _isInitialized = true;
      Get.log('SoundService (vibración) inicializado correctamente');
    } catch (e) {
      Get.log('Error al inicializar SoundService: $e');
    }
  }

  /// Reproducir sonido de Pomodoro completado
  /// Usa vibración del sistema (no requiere archivos de audio)
  Future<void> playPomodoroCompleteSound() async {
    if (!_storage.playSounds) return;
    
    // Usar vibración en lugar de sonido
    // Los sonidos del sistema son más confiables con vibración
    await vibratePomodoro();
  }

  /// Reproducir sonido de descanso completado
  /// Usa vibración del sistema (no requiere archivos de audio)
  Future<void> playBreakCompleteSound() async {
    if (!_storage.playSounds) return;
    
    // Usar vibración en lugar de sonido
    await vibrateBreak();
  }

  /// Reproducir sonido al iniciar timer
  /// Usa vibración del sistema (no requiere archivos de audio)
  Future<void> playStartSound() async {
    if (!_storage.playSounds) return;
    
    // Usar vibración en lugar de sonido
    await vibrateStart();
  }

  /// Reproducir sonido de tick (cada segundo)
  /// Deshabilitado para no ser molesto
  Future<void> playTickSound() async {
    // Deshabilitado - sería muy molesto vibrar cada segundo
    return;
  }

  /// Vibrar al completar Pomodoro
  Future<void> vibratePomodoro() async {
    // Ahora respeta tanto playSounds como enableVibration
    if (!_storage.playSounds && !_storage.enableVibration) return;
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
    // Ahora respeta tanto playSounds como enableVibration
    if (!_storage.playSounds && !_storage.enableVibration) return;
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
    // Ahora respeta tanto playSounds como enableVibration
    if (!_storage.playSounds && !_storage.enableVibration) return;
    if (_hasVibrator != true) return;
    
    try {
      await Vibration.vibrate(duration: 100, amplitude: 150);
    } catch (e) {
      Get.log('Error al vibrar: $e');
    }
  }

  /// Reproducir sonido de prueba
  /// Solo usa vibración del sistema
  Future<void> playTestSound() async {
    try {
      // Usar patrón de vibración de prueba
      await vibratePomodoro();
    } catch (e) {
      Get.log('Error al probar sonido/vibración: $e');
    }
  }

  /// Detener cualquier vibración en curso
  Future<void> stop() async {
    try {
      await Vibration.cancel();
    } catch (e) {
      Get.log('Error al detener vibración: $e');
    }
  }

  /// Liberar recursos
  void dispose() {
    // No hay recursos que liberar
  }
}


