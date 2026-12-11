import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/settings_controller.dart';
import 'package:daily_focus/core/widgets/app_button.dart';

class ResetButtonWidget extends StatelessWidget {
  const ResetButtonWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final SettingsController controller = Get.find();

    return AppButton.outline(
      label: 'Restablecer Configuración',
      icon: Icons.restore,
      isDestructive: true,
      isExpanded: true,
      onPressed: () => _showResetDialog(controller),
    );
  }

  void _showResetDialog(SettingsController controller) {
    Get.dialog(
      AlertDialog(
        title: const Text('Restablecer Configuración'),
        content: const Text(
          '¿Estás seguro de que quieres restablecer toda la configuración a los valores por defecto? Esta acción no se puede deshacer.',
        ),
        actions: [
          AppButton.text(
            label: 'Cancelar',
            onPressed: () => Get.back(),
          ),
          AppButton.primary(
            label: 'Restablecer',
            isDestructive: true,
            onPressed: () {
              Get.back();
              controller.resetToDefaults();
            },
          ),
        ],
      ),
    );
  }
}
