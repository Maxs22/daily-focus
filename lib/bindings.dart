import 'package:get/get.dart';
import 'core/bootstrap/app_bootstrap.dart';
import 'core/services/ads_service.dart';
import 'modules/pomodoro/controllers/pomodoro_controller.dart';
import 'modules/settings/controllers/settings_controller.dart';

/// Bindings que registra controladores y dependencias de la aplicación
/// Sigue el principio de Responsabilidad Única (SOLID)
class AppBindings extends Bindings {
  @override
  void dependencies() {
    final bootstrap = Get.find<AppBootstrap>();
    
    //! CONTROLLERS
    // Registrar controladores principales
    Get.lazyPut<PomodoroController>(
      () => PomodoroController(),
      fenix: true,
    );

    Get.lazyPut<SettingsController>(
      () => SettingsController(),
      fenix: true,
    );

    //! ADS SERVICE (solo si está disponible)
    if (bootstrap.isServiceAvailable<AdsService>()) {
      Get.lazyPut<AdsService>(
        () => bootstrap.getService<AdsService>(),
        fenix: true,
      );
    }
  }
}
