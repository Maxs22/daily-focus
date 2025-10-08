import 'package:get/get.dart';

/// Servicio de sincronización simplificado (modo local)
class SyncService extends GetxService {
  static final SyncService _instance = SyncService._internal();
  factory SyncService() => _instance;
  SyncService._internal();

  final RxBool _isSyncing = false.obs;
  final RxBool _isAuthenticated = false.obs;

  // Getters
  bool get isSyncing => _isSyncing.value;
  bool get isAuthenticated => _isAuthenticated.value;

  @override
  Future<void> onInit() async {
    super.onInit();
    _isAuthenticated.value = false; // Modo local
    Get.log('✅ SyncService inicializado en modo local');
  }

  /// Inicializa la sincronización
  Future<void> initialize() async {
    try {
      _isAuthenticated.value = false; // Modo local
      Get.log('✅ SyncService inicializado en modo local');
    } catch (e) {
      Get.log('❌ Error inicializando SyncService: $e');
    }
  }

  /// Sincronización manual (modo local)
  Future<void> forceSync() async {
    if (_isSyncing.value) {
      Get.snackbar('Sincronización', 'Ya se está sincronizando...');
      return;
    }
    
    Get.snackbar('Sincronización', 'Modo local - no se requiere sincronización');
  }

  /// Verifica el estado de la conexión
  Future<bool> checkConnection() async {
    return false; // Sin conexión en modo local
  }

  /// Obtiene el estado de sincronización
  Map<String, dynamic> getSyncStatus() {
    return {
      'isAuthenticated': false,
      'isSyncing': false,
      'userId': 'local_mode',
      'lastSync': 'Modo local',
    };
  }
}

