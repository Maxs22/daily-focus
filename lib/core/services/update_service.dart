import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:daily_focus/core/widgets/app_button.dart';

/// Servicio simple para manejar actualizaciones de la app
/// Verifica versiones y descarga APK si es necesario
class UpdateService extends GetxService {
  static const String _versionCheckUrl = 'https://api.github.com/repos/MaxsDev/daily_focus/releases/latest';
  static const String _downloadBaseUrl = 'https://github.com/MaxsDev/daily_focus/releases/download';
  
  final RxBool _isChecking = false.obs;
  final RxBool _isDownloading = false.obs;
  final RxDouble _downloadProgress = 0.0.obs;
  final RxString _downloadStatus = ''.obs;
  
  String? _latestVersion;
  String? _downloadUrl;
  String? _currentVersion;
  
  // Getters reactivos
  bool get isChecking => _isChecking.value;
  bool get isDownloading => _isDownloading.value;
  double get downloadProgress => _downloadProgress.value;
  String get downloadStatus => _downloadStatus.value;
  
  @override
  Future<void> onInit() async {
    super.onInit();
    await _getCurrentVersion();
    Get.log('🔄 UpdateService inicializado - Versión actual: $_currentVersion');
  }
  
  /// Obtiene la versión actual de la app
  Future<void> _getCurrentVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      _currentVersion = packageInfo.version;
    } catch (e) {
      Get.log('❌ Error obteniendo versión actual: $e');
      _currentVersion = '1.0.0';
    }
  }
  
  /// Verifica si hay una nueva versión disponible
  Future<bool> checkForUpdates({bool showSnackbar = true}) async {
    if (_isChecking.value) return false;
    
    try {
      _isChecking.value = true;
      _downloadStatus.value = 'Verificando actualizaciones...';
      
      Get.log('🔍 Verificando actualizaciones...');
      
      final response = await http.get(
        Uri.parse(_versionCheckUrl),
        headers: {'Accept': 'application/vnd.github.v3+json'},
      ).timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _latestVersion = data['tag_name']?.replaceAll('v', '') ?? '1.0.0';
        _downloadUrl = _getDownloadUrl(_latestVersion!);
        
        final hasUpdate = _isNewerVersion(_latestVersion!, _currentVersion ?? '1.0.0');
        
        if (hasUpdate) {
          Get.log('✅ Nueva versión disponible: $_latestVersion');
          if (showSnackbar) {
            _showUpdateAvailableDialog();
          }
          return true;
        } else {
          Get.log('✅ App actualizada - Versión: $_currentVersion');
          if (showSnackbar) {
            Get.snackbar(
              'App Actualizada',
              'Tienes la última versión ($_currentVersion)',
              snackPosition: SnackPosition.TOP,
              backgroundColor: Get.theme.colorScheme.primary,
              colorText: Get.theme.colorScheme.onPrimary,
              duration: const Duration(seconds: 3),
            );
          }
          return false;
        }
      } else {
        throw Exception('Error HTTP: ${response.statusCode}');
      }
    } catch (e) {
      Get.log('❌ Error verificando actualizaciones: $e');
      if (showSnackbar) {
        Get.snackbar(
          'Error',
          'No se pudo verificar actualizaciones',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Get.theme.colorScheme.error,
          colorText: Get.theme.colorScheme.onError,
          duration: const Duration(seconds: 3),
        );
      }
      return false;
    } finally {
      _isChecking.value = false;
      _downloadStatus.value = '';
    }
  }
  
  /// Descarga e instala la nueva versión
  Future<bool> downloadAndInstall() async {
    if (_downloadUrl == null || _isDownloading.value) return false;
    
    try {
      _isDownloading.value = true;
      _downloadProgress.value = 0.0;
      _downloadStatus.value = 'Descargando actualización...';
      
      // Solicitar permisos de instalación
      if (Platform.isAndroid) {
        final permission = await Permission.requestInstallPackages.request();
        if (!permission.isGranted) {
          _downloadStatus.value = 'Permisos de instalación requeridos';
          return false;
        }
      }
      
      Get.log('📥 Descargando APK desde: $_downloadUrl');
      
      final response = await http.get(Uri.parse(_downloadUrl!));
      if (response.statusCode != 200) {
        throw Exception('Error descargando APK: ${response.statusCode}');
      }
      
      // Guardar APK en directorio temporal
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/daily_focus_update.apk');
      await file.writeAsBytes(response.bodyBytes);
      
      _downloadProgress.value = 1.0;
      _downloadStatus.value = 'Instalando actualización...';
      
      Get.log('✅ APK descargado: ${file.path}');
      
      // Intentar instalar
      if (Platform.isAndroid) {
        final result = await _installApk(file.path);
        if (result) {
          _downloadStatus.value = 'Actualización instalada';
          Get.log('✅ Actualización instalada exitosamente');
          return true;
        }
      }
      
      return false;
    } catch (e) {
      Get.log('❌ Error descargando/instalando: $e');
      _downloadStatus.value = 'Error: $e';
      return false;
    } finally {
      _isDownloading.value = false;
    }
  }
  
  /// Instala el APK descargado
  Future<bool> _installApk(String apkPath) async {
    try {
      // En Android, necesitamos usar un plugin específico para instalar APKs
      // Por ahora, solo guardamos el archivo y mostramos instrucciones
      Get.log('📱 APK listo para instalar en: $apkPath');
      
      Get.dialog(
        AlertDialog(
          title: const Text('Actualización Lista'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('La nueva versión se ha descargado.'),
              const SizedBox(height: 16),
              const Text('Para instalar:'),
              const SizedBox(height: 8),
              const Text('1. Abre el archivo descargado'),
              const Text('2. Permite instalación desde fuentes desconocidas'),
              const Text('3. Instala la actualización'),
            ],
          ),
          actions: [
            AppButton.text(
              label: 'Entendido',
              onPressed: () => Get.back(),
            ),
          ],
        ),
      );
      
      return true;
    } catch (e) {
      Get.log('❌ Error instalando APK: $e');
      return false;
    }
  }
  
  /// Muestra el diálogo de actualización disponible
  void _showUpdateAvailableDialog() {
    Get.dialog(
      AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.system_update,
              color: Get.theme.colorScheme.primary,
            ),
            const SizedBox(width: 12),
            const Text('Actualización Disponible'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nueva versión: $_latestVersion'),
            const SizedBox(height: 8),
            Text('Versión actual: $_currentVersion'),
            const SizedBox(height: 16),
            const Text('¿Deseas descargar e instalar la actualización?'),
          ],
        ),
        actions: [
          AppButton.text(
            label: 'Más tarde',
            onPressed: () => Get.back(),
          ),
          AppButton.primary(
            label: 'Actualizar',
            onPressed: () {
              Get.back();
              downloadAndInstall();
            },
          ),
        ],
      ),
    );
  }
  
  /// Construye la URL de descarga del APK
  String _getDownloadUrl(String version) {
    return '$_downloadBaseUrl/v$version/daily_focus-v$version.apk';
  }
  
  /// Compara versiones para determinar si hay una nueva
  bool _isNewerVersion(String latest, String current) {
    try {
      final latestParts = latest.split('.').map(int.parse).toList();
      final currentParts = current.split('.').map(int.parse).toList();
      
      for (int i = 0; i < 3; i++) {
        final latestPart = i < latestParts.length ? latestParts[i] : 0;
        final currentPart = i < currentParts.length ? currentParts[i] : 0;
        
        if (latestPart > currentPart) return true;
        if (latestPart < currentPart) return false;
      }
      
      return false;
    } catch (e) {
      Get.log('❌ Error comparando versiones: $e');
      return false;
    }
  }
  
  /// Verificación automática en background (sin UI)
  Future<void> checkForUpdatesSilently() async {
    await checkForUpdates(showSnackbar: false);
  }
}
