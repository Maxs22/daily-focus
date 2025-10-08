import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/settings_controller.dart';

class ToggleSettingsWidget extends StatelessWidget {
  const ToggleSettingsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final SettingsController controller = Get.find();

    return Column(
      children: [
        // Configuraciones de toggle
        Obx(() => _buildToggleSetting(
          title: 'MODO OSCURO',
          subtitle: 'Activar tema oscuro',
          value: controller.isDarkMode,
          onChanged: controller.updateDarkMode,
          icon: Icons.dark_mode,
        )),
        
        const SizedBox(height: 12),
        
        Obx(() => _buildToggleSetting(
          title: 'SONIDOS',
          subtitle: 'Reproducir sonidos en la app',
          value: controller.playSounds,
          onChanged: controller.updatePlaySounds,
          icon: Icons.volume_up,
        )),
        
        const SizedBox(height: 12),
        
        Obx(() => _buildToggleSetting(
          title: 'VIBRACIÓN',
          subtitle: 'Vibrar en notificaciones',
          value: controller.vibrationEnabled,
          onChanged: controller.updateVibration,
          icon: Icons.vibration,
        )),
        
        const SizedBox(height: 12),
        
        Obx(() => _buildToggleSetting(
          title: 'INICIAR RECESOS AUTOMÁTICAMENTE',
          subtitle: 'Comenzar descansos sin confirmación',
          value: controller.autoStartBreaks,
          onChanged: controller.updateAutoStartBreaks,
          icon: Icons.play_circle_outline,
        )),
        
        const SizedBox(height: 12),
        
        Obx(() => _buildToggleSetting(
          title: 'INICIAR POMODORO AUTOMÁTICAMENTE',
          subtitle: 'Comenzar trabajo sin confirmación',
          value: controller.autoStartPomodoros,
          onChanged: controller.updateAutoStartPomodoros,
          icon: Icons.play_circle_filled,
        )),
        
        const SizedBox(height: 12),
        
        Obx(() => _buildToggleSetting(
          title: 'MOSTRAR NOTIFICACIÓN',
          subtitle: 'Recibir notificaciones del timer',
          value: controller.showNotifications,
          onChanged: controller.updateShowNotifications,
          icon: Icons.notifications_active,
        )),
        
        const SizedBox(height: 12),
        
        Obx(() => _buildToggleSetting(
          title: 'MANTENER LA PANTALLA ENCENDIDA',
          subtitle: 'Evitar que la pantalla se apague durante el timer',
          value: controller.keepScreenOn,
          onChanged: controller.updateKeepScreenOn,
          icon: Icons.screen_lock_portrait,
        )),
        
        // Anuncios - REMOVIDO (siempre habilitados)
      ],
    );
  }

  Widget _buildToggleSetting({
    required String title,
    required String subtitle,
    required bool value,
    required Function(bool) onChanged,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Get.theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Get.theme.colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          // Icono
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: value 
                  ? Get.theme.colorScheme.primary.withOpacity(0.1)
                  : Colors.grey.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: value 
                  ? Get.theme.colorScheme.primary
                  : Colors.grey,
              size: 20,
            ),
          ),
          
          const SizedBox(width: 12),
          
          // Texto
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Get.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  style: Get.textTheme.bodySmall?.copyWith(
                    color: Get.theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          
          // Toggle
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Get.theme.colorScheme.primary,
          ),
        ],
      ),
    );
  }
}
