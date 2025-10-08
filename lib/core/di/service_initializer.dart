import 'package:get_storage/get_storage.dart';
import '../services/storage_service.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';
import '../services/ads_service.dart';
import '../services/update_service.dart';
import 'service_locator.dart';

/// Clase responsable de inicializar todos los servicios de la aplicación
/// Sigue el principio de Responsabilidad Única (SOLID)
class ServiceInitializer {
  static final ServiceInitializer _instance = ServiceInitializer._internal();
  factory ServiceInitializer() => _instance;
  ServiceInitializer._internal();

  final ServiceLocator _locator = ServiceLocator();

  /// Inicializa todos los servicios críticos de la aplicación
  Future<void> initializeCriticalServices() async {
    print('🚀 Starting critical services initialization...');

    try {
      // 1. Inicializar GetStorage (prerequisito)
      await _initializeGetStorage();

      // 2. Servicios críticos
      await _registerStorageService();
      await _registerDatabaseService();
      await _registerNotificationService();
      await _registerUpdateService();

      // 3. Inicializar todos los servicios registrados
      await _locator.initializeAllServices();

      print('✅ Critical services initialized successfully');
    } catch (e) {
      print('❌ Failed to initialize critical services: $e');
      rethrow;
    }
  }

  /// Inicializa servicios opcionales
  Future<void> initializeOptionalServices() async {
    print('🔄 Starting optional services initialization...');

    try {
      await _registerAdsService();
      await _locator.initializeAllServices();

      print('✅ Optional services initialized successfully');
    } catch (e) {
      print('⚠️ Optional services failed (app will continue): $e');
      // No rethrow para servicios opcionales
    }
  }

  /// Inicializa GetStorage
  Future<void> _initializeGetStorage() async {
    try {
      await GetStorage.init();
      print('✅ GetStorage initialized');
    } catch (e) {
      throw Exception('Failed to initialize GetStorage: $e');
    }
  }

  /// Registra StorageService
  Future<void> _registerStorageService() async {
    final service = StorageService();
    _locator.registerService<StorageService>(
      service,
      initializer: () => service.init(),
    );
  }

  /// Registra DatabaseService
  Future<void> _registerDatabaseService() async {
    final service = DatabaseService();
    _locator.registerService<DatabaseService>(
      service,
      initializer: () => service.database,
    );
  }

  /// Registra NotificationService
  Future<void> _registerNotificationService() async {
    final service = NotificationService();
    _locator.registerService<NotificationService>(
      service,
      initializer: () => service.init(),
    );
  }

  /// Registra AdsService (opcional)
  Future<void> _registerAdsService() async {
    try {
      final service = AdsService();
      _locator.registerService<AdsService>(
        service,
        initializer: () => service.init(),
      );
    } catch (e) {
      print('⚠️ AdsService not available: $e');
    }
  }

  /// Registra UpdateService
  Future<void> _registerUpdateService() async {
    try {
      final service = UpdateService();
      _locator.registerService<UpdateService>(
        service,
        initializer: () => service.onInit(),
      );
    } catch (e) {
      print('⚠️ UpdateService not available: $e');
    }
  }

  /// Obtiene un servicio del locator
  T getService<T>() {
    return _locator.get<T>();
  }

  /// Verifica si un servicio está disponible
  bool isServiceAvailable<T>() {
    return _locator.isRegistered<T>();
  }

  /// Limpia todos los servicios
  void reset() {
    _locator.reset();
  }
}
