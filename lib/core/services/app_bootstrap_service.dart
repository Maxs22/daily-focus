import 'package:get/get.dart';
import 'storage_service.dart';
import 'notification_service.dart';
import 'database_service.dart';
import 'ads_service.dart';
import 'sound_service.dart';

/// Servicio responsable de la inicialización completa de la aplicación
/// Sigue el patrón Bootstrap y principios SOLID
class AppBootstrapService extends GetxService {
  final RxBool _isInitialized = false.obs;
  final RxString _initializationStatus = 'Iniciando...'.obs;
  final RxDouble _initializationProgress = 0.0.obs;

  bool get isInitialized => _isInitialized.value;
  String get initializationStatus => _initializationStatus.value;
  double get initializationProgress => _initializationProgress.value;

  /// Inicializa todos los servicios críticos de la aplicación
  Future<void> initializeApp() async {
    try {
      print('🚀 Starting Daily Focus bootstrap process');

      await _initializeCriticalServices();
      await _initializeAppServices();
      await _initializeOptionalServices();

      _isInitialized.value = true;
      _initializationStatus.value = 'Aplicación inicializada correctamente';
      _initializationProgress.value = 1.0;

      print('✅ Daily Focus bootstrap completed successfully');
    } catch (e) {
      print('❌ Error during application bootstrap: $e');
      _initializationStatus.value = 'Error en inicialización: $e';
      // No rethrow para permitir que la app funcione sin servicios opcionales
    }
  }

  /// Inicializa servicios críticos que deben estar disponibles inmediatamente
  Future<void> _initializeCriticalServices() async {
    _updateStatus('Inicializando servicios críticos...', 0.1);

    // 1. StorageService - PRIMERO para configuraciones
    await _initializeService<StorageService>(() => StorageService(), 'StorageService', 0.2);

    // 2. DatabaseService
    await _initializeService<DatabaseService>(() => DatabaseService(), 'DatabaseService', 0.4);

    // 3. NotificationService
    await _initializeService<NotificationService>(() => NotificationService(), 'NotificationService', 0.5);

    // 4. SoundService - Para audio y vibración
    await _initializeService<SoundService>(() => SoundService(), 'SoundService', 0.6);

    print('✅ Critical services initialized');
  }

  /// Inicializa servicios de la aplicación
  Future<void> _initializeAppServices() async {
    _updateStatus('Inicializando servicios de aplicación...', 0.8);

    // 5. AdsService (opcional)
    try {
      await _initializeService<AdsService>(() => AdsService(), 'AdsService', 0.9);
    } catch (e) {
      print('⚠️ AdsService no disponible: $e');
    }

    print('✅ App services initialized');
  }

  /// Inicializa servicios opcionales
  Future<void> _initializeOptionalServices() async {
    _updateStatus('Preparando servicios opcionales...', 0.95);
    print('✅ Optional services processed');
  }

  /// Helper para inicializar un servicio individual
  Future<T> _initializeService<T>(T Function() serviceFactory, String serviceName, double progress) async {
    try {
      // Solo registrar si no existe
      if (!Get.isRegistered<T>()) {
        _updateStatus('Inicializando $serviceName...', progress);
        final service = serviceFactory();
        
        // Inicializar el servicio si tiene método init
        if (service is StorageService) {
          await service.init();
        } else if (service is DatabaseService) {
          await service.database; // Inicializar base de datos
        } else if (service is NotificationService) {
          await service.init();
        } else if (service is SoundService) {
          await service.init();
        } else if (service is AdsService) {
          await service.init();
        }
        
        Get.put(service, permanent: true);
        print('✅ $serviceName initialized');
      } else {
        print('ℹ️  $serviceName already registered');
      }

      return Get.find<T>();
    } catch (e) {
      print('❌ Error initializing $serviceName: $e');
      rethrow;
    }
  }

  /// Actualiza el estado de inicialización
  void _updateStatus(String status, double progress) {
    _initializationStatus.value = status;
    _initializationProgress.value = progress;
  }

  /// Verifica si todos los servicios críticos están disponibles
  bool areCriticalServicesAvailable() {
    return Get.isRegistered<StorageService>() &&
        Get.isRegistered<DatabaseService>() &&
        Get.isRegistered<NotificationService>() &&
        Get.isRegistered<SoundService>();
  }

  /// Obtiene información de debug sobre el estado de inicialización
  Map<String, dynamic> getBootstrapInfo() {
    return {
      'isInitialized': _isInitialized.value,
      'initializationStatus': _initializationStatus.value,
      'initializationProgress': _initializationProgress.value,
      'criticalServicesAvailable': areCriticalServicesAvailable(),
      'registeredServices': _getRegisteredServices(),
    };
  }

  /// Obtiene lista de servicios registrados
  List<String> _getRegisteredServices() {
    final services = <String>[];

    if (Get.isRegistered<StorageService>()) services.add('StorageService');
    if (Get.isRegistered<DatabaseService>()) services.add('DatabaseService');
    if (Get.isRegistered<NotificationService>()) services.add('NotificationService');
    if (Get.isRegistered<SoundService>()) services.add('SoundService');
    if (Get.isRegistered<AdsService>()) services.add('AdsService');

    return services;
  }

  /// Reinicializa la aplicación (útil para testing)
  Future<void> reinitializeApp() async {
    print('🔄 Reinitializing application...');

    _isInitialized.value = false;
    _initializationStatus.value = 'Reinicializando...';
    _initializationProgress.value = 0.0;

    // Limpiar servicios existentes
    Get.reset();

    // Reinicializar
    await initializeApp();
  }
}
