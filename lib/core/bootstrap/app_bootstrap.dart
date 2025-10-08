import 'package:daily_focus/core/services/update_service.dart';
import 'package:get/get.dart';
import '../di/service_initializer.dart';

/// Estado de inicialización de la aplicación
enum BootstrapState {
  initializing,
  criticalServicesReady,
  optionalServicesReady,
  fullyInitialized,
  failed,
}

/// Clase principal que maneja el bootstrap de la aplicación
/// Sigue el principio de Abierto/Cerrado (SOLID) - abierto para extensión, cerrado para modificación
class AppBootstrap extends GetxController {
  static final AppBootstrap _instance = AppBootstrap._internal();
  factory AppBootstrap() => _instance;
  AppBootstrap._internal();

  final Rx<BootstrapState> _state = BootstrapState.initializing.obs;
  final RxString _statusMessage = 'Inicializando aplicación...'.obs;
  final RxDouble _progress = 0.0.obs;

  BootstrapState get state => _state.value;
  String get statusMessage => _statusMessage.value;
  double get progress => _progress.value;
  bool get isInitialized => _state.value == BootstrapState.fullyInitialized;

  final ServiceInitializer _serviceInitializer = ServiceInitializer();

  /// Inicializa la aplicación completa
  Future<void> initialize() async {
    try {
      await _initializeCriticalPhase();
      await _initializeOptionalPhase();
      await _finalizeInitialization();

      _state.value = BootstrapState.fullyInitialized;
      _statusMessage.value = 'Aplicación lista';
      _progress.value = 1.0;

      print('🎉 App bootstrap completed successfully');
    } catch (e) {
      _state.value = BootstrapState.failed;
      _statusMessage.value = 'Error en inicialización: $e';
      print('💥 App bootstrap failed: $e');
      rethrow;
    }
  }

  /// Fase crítica - servicios esenciales
  Future<void> _initializeCriticalPhase() async {
    _state.value = BootstrapState.initializing;
    _statusMessage.value = 'Inicializando servicios críticos...';
    _progress.value = 0.1;

    await _serviceInitializer.initializeCriticalServices();

    _state.value = BootstrapState.criticalServicesReady;
    _statusMessage.value = 'Servicios críticos listos';
    _progress.value = 0.5;
  }

  /// Fase opcional - servicios no esenciales
  Future<void> _initializeOptionalPhase() async {
    _statusMessage.value = 'Inicializando servicios opcionales...';
    _progress.value = 0.7;

    await _serviceInitializer.initializeOptionalServices();

    _state.value = BootstrapState.optionalServicesReady;
    _statusMessage.value = 'Servicios opcionales listos';
    _progress.value = 0.9;
  }

  /// Finaliza la inicialización
  Future<void> _finalizeInitialization() async {
    _statusMessage.value = 'Finalizando inicialización...';
    _progress.value = 0.95;

    // Aquí se pueden agregar tareas finales como:
    // - Configurar temas
    // - Inicializar controladores
    // - Cargar datos iniciales
    // - Verificar actualizaciones en background

    await Future.delayed(const Duration(milliseconds: 100)); // Simular trabajo final
    
    // Verificar actualizaciones en background (no bloquea la app)
    _checkForUpdatesInBackground();
  }

  /// Verifica actualizaciones en background sin bloquear la app
  void _checkForUpdatesInBackground() {
    try {
      if (isServiceAvailable<UpdateService>()) {
        final updateService = getService<UpdateService>();
        // Verificar actualizaciones silenciosamente después de 5 segundos
        Future.delayed(const Duration(seconds: 5), () {
          updateService.checkForUpdatesSilently();
        });
        print('🔄 Verificación de actualizaciones programada');
      }
    } catch (e) {
      print('⚠️ No se pudo programar verificación de actualizaciones: $e');
    }
  }

  /// Obtiene un servicio
  T getService<T>() {
    return _serviceInitializer.getService<T>();
  }

  /// Verifica si un servicio está disponible
  bool isServiceAvailable<T>() {
    return _serviceInitializer.isServiceAvailable<T>();
  }

  /// Reinicia la aplicación
  Future<void> reset() async {
    _serviceInitializer.reset();
    _state.value = BootstrapState.initializing;
    _statusMessage.value = 'Reiniciando...';
    _progress.value = 0.0;
    
    await initialize();
  }

  /// Información de debug
  Map<String, dynamic> getDebugInfo() {
    return {
      'state': _state.value.toString(),
      'statusMessage': _statusMessage.value,
      'progress': _progress.value,
      'isInitialized': isInitialized,
    };
  }
}
