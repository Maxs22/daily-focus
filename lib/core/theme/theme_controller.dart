import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/storage_service.dart';
import 'app_theme.dart';

/// Controller dedicado para gestión de temas
/// Separa la lógica de temas del SettingsController (Single Responsibility)
class ThemeController extends GetxController {
  // Inyección de dependencias lazy
  StorageService get _storage => Get.find<StorageService>();
  
  // Estado observable del tema - Violeta clarito por defecto, modo oscuro activado
  final Rx<Color> _primaryColor = AppTheme.defaultColor.obs;
  final RxBool _isDarkMode = true.obs;
  final RxString _themeColorHex = ''.obs;
  
  // Temas reactivos
  late final Rx<ThemeData> _lightTheme;
  late final Rx<ThemeData> _darkTheme;
  
  // Getters
  Color get primaryColor => _primaryColor.value;
  bool get isDarkMode => _isDarkMode.value;
  String get themeColorHex => _themeColorHex.value;
  
  // Getters de temas dinámicos (ahora reactivos)
  ThemeData get lightTheme => _lightTheme.value;
  ThemeData get darkTheme => _darkTheme.value;
  ThemeMode get themeMode => _isDarkMode.value ? ThemeMode.dark : ThemeMode.light;
  
  @override
  void onInit() {
    super.onInit();
    
    // Cargar configuración guardada PRIMERO (esto actualiza _themeColorHex)
    _loadThemeFromStorage();
    
    // Si no se cargó ningún color, usar el por defecto
    if (_themeColorHex.value.isEmpty) {
      _themeColorHex.value = '#${_primaryColor.value.value.toRadixString(16).substring(2).toUpperCase()}';
    }
    
    // Inicializar temas con el color cargado
    _lightTheme = Rx<ThemeData>(AppTheme.lightTheme(_primaryColor.value));
    _darkTheme = Rx<ThemeData>(AppTheme.darkTheme(_primaryColor.value));
    
    // Escuchar cambios en el color y actualizar temas automáticamente
    ever(_primaryColor, (color) {
      _lightTheme.value = AppTheme.lightTheme(color);
      _darkTheme.value = AppTheme.darkTheme(color);
      
      // Actualizar el tema activo en GetMaterialApp
      Get.changeTheme(_isDarkMode.value ? _darkTheme.value : _lightTheme.value);
    });
    
    // Escuchar cambios en el modo oscuro
    ever(_isDarkMode, (isDark) {
      Get.changeTheme(isDark ? _darkTheme.value : _lightTheme.value);
      Get.changeThemeMode(isDark ? ThemeMode.dark : ThemeMode.light);
      Get.log('Tema actualizado: ${isDark ? "Oscuro" : "Claro"}');
    });
  }
  
  /// Cargar tema guardado
  void _loadThemeFromStorage() {
    try {
      final colorHex = _storage.themeColor;
      _primaryColor.value = Color(int.parse(colorHex.replaceFirst('#', '0xFF')));
      _themeColorHex.value = colorHex;
      _isDarkMode.value = _storage.isDarkMode;
      
      Get.log('Tema cargado: $colorHex, Modo oscuro: ${_isDarkMode.value}');
    } catch (e) {
      Get.log('Error cargando tema: $e');
    }
  }
  
  /// Cambiar color del tema
  void changeThemeColor(String colorHex) {
    try {
      final color = Color(int.parse(colorHex.replaceFirst('#', '0xFF')));
      _primaryColor.value = color;
      _themeColorHex.value = colorHex;
      _storage.themeColor = colorHex;
      
      // Regenerar los temas con el nuevo color
      _lightTheme.value = AppTheme.lightTheme(color);
      _darkTheme.value = AppTheme.darkTheme(color);
      
      // Forzar actualización inmediata del tema
      Get.changeTheme(_isDarkMode.value ? _darkTheme.value : _lightTheme.value);
      
      Get.log('Color cambiado a: $colorHex');
    } catch (e) {
      Get.log('Error cambiando color: $e');
    }
  }
  
  /// Cambiar modo oscuro/claro
  void toggleDarkMode([bool? value]) {
    _isDarkMode.value = value ?? !_isDarkMode.value;
    _storage.isDarkMode = _isDarkMode.value;
    
    // Actualizar tema completo
    Get.changeTheme(_isDarkMode.value ? _darkTheme.value : _lightTheme.value);
    Get.changeThemeMode(themeMode);
    
    Get.log('Modo oscuro: ${_isDarkMode.value}');
  }
  
  /// Establecer modo de tema directamente
  void setThemeMode(ThemeMode mode) {
    _isDarkMode.value = mode == ThemeMode.dark;
    _storage.isDarkMode = _isDarkMode.value;
    
    // Actualizar tema completo
    Get.changeTheme(_isDarkMode.value ? _darkTheme.value : _lightTheme.value);
    Get.changeThemeMode(mode);
    
    Get.log('Modo de tema establecido: ${mode.name}');
  }
  
  /// Restablecer tema por defecto
  void resetToDefaultTheme() {
    _primaryColor.value = const Color(0xFF9C27B0); // Violeta
    _themeColorHex.value = '#9C27B0';
    _isDarkMode.value = false;
    _storage.themeColor = '#9C27B0';
    _storage.isDarkMode = false;
    
    Get.changeThemeMode(ThemeMode.light);
    
    Get.snackbar(
      'Tema Restablecido',
      'Se ha aplicado el tema por defecto',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
    
    // El tema se actualiza automáticamente mediante ever()
  }
  
  /// Forzar actualización del tema actual
  void updateTheme() {
    Get.changeTheme(_isDarkMode.value ? _darkTheme.value : _lightTheme.value);
  }
}

