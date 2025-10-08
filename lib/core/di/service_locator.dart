import 'package:get/get.dart';

/// Interface para servicios inicializables
abstract class InitializableService {
  Future<void> initialize();
}

/// Service Locator que maneja la inyección de dependencias
/// Sigue el principio de Inversión de Dependencias (SOLID)
class ServiceLocator {
  static final ServiceLocator _instance = ServiceLocator._internal();
  factory ServiceLocator() => _instance;
  ServiceLocator._internal();

  final Map<Type, dynamic> _services = {};
  final Map<Type, Future<void> Function()> _initializers = {};

  /// Registra un servicio con su inicializador
  void registerService<T>(T service, {Future<void> Function()? initializer}) {
    _services[T] = service;
    if (initializer != null) {
      _initializers[T] = initializer;
    }
  }

  /// Registra un servicio lazy
  void registerLazyService<T>(T Function() factory, {Future<void> Function()? initializer}) {
    Get.lazyPut<T>(factory, fenix: true);
    if (initializer != null) {
      _initializers[T] = initializer;
    }
  }

  /// Obtiene un servicio registrado
  T get<T>() {
    if (_services.containsKey(T)) {
      return _services[T] as T;
    }
    return Get.find<T>();
  }

  /// Verifica si un servicio está registrado
  bool isRegistered<T>() {
    return _services.containsKey(T) || Get.isRegistered<T>();
  }

  /// Inicializa todos los servicios registrados
  Future<void> initializeAllServices() async {
    final List<Future<void>> initializations = [];

    for (final entry in _initializers.entries) {
      initializations.add(_initializeService(entry.key, entry.value));
    }

    await Future.wait(initializations);
  }

  /// Inicializa un servicio específico
  Future<void> _initializeService(Type serviceType, Future<void> Function() initializer) async {
    try {
      await initializer();
      print('✅ Service $serviceType initialized successfully');
    } catch (e) {
      print('❌ Failed to initialize service $serviceType: $e');
      rethrow;
    }
  }

  /// Limpia todos los servicios
  void reset() {
    _services.clear();
    _initializers.clear();
    Get.reset();
  }
}
