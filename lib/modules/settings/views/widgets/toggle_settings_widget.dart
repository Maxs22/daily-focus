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
          context,
          title: 'MODO OSCURO',
          subtitle: 'Activar tema oscuro',
          value: controller.isDarkMode,
          onChanged: controller.updateDarkMode,
          icon: Icons.dark_mode,
        )),
        
        const SizedBox(height: 12),
        
        Obx(() => _buildToggleSetting(
          context,
          title: 'SONIDOS',
          subtitle: 'Reproducir sonidos en la app',
          value: controller.playSounds,
          onChanged: controller.updatePlaySounds,
          icon: Icons.volume_up,
        )),
        
        const SizedBox(height: 12),
        
        Obx(() => _buildToggleSetting(
          context,
          title: 'VIBRACIÓN',
          subtitle: 'Vibrar en notificaciones',
          value: controller.vibrationEnabled,
          onChanged: controller.updateVibration,
          icon: Icons.vibration,
        )),
        
        const SizedBox(height: 12),
        
        Obx(() => _buildToggleSetting(
          context,
          title: 'INICIAR RECESOS AUTOMÁTICAMENTE',
          subtitle: 'Comenzar descansos sin confirmación',
          value: controller.autoStartBreaks,
          onChanged: controller.updateAutoStartBreaks,
          icon: Icons.play_circle_outline,
        )),
        
        const SizedBox(height: 12),
        
        Obx(() => _buildToggleSetting(
          context,
          title: 'INICIAR POMODORO AUTOMÁTICAMENTE',
          subtitle: 'Comenzar trabajo sin confirmación',
          value: controller.autoStartPomodoros,
          onChanged: controller.updateAutoStartPomodoros,
          icon: Icons.play_circle_filled,
        )),
        
        const SizedBox(height: 12),
        
        Obx(() => _buildToggleSetting(
          context,
          title: 'MOSTRAR NOTIFICACIÓN',
          subtitle: 'Recibir notificaciones del timer',
          value: controller.showNotifications,
          onChanged: controller.updateShowNotifications,
          icon: Icons.notifications_active,
        )),
        
        const SizedBox(height: 12),
        
        Obx(() => _buildToggleSetting(
          context,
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

  Widget _buildToggleSetting(
    BuildContext context, {
    required String title,
    required String subtitle,
    required bool value,
    required Function(bool) onChanged,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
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
                  ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
                  : Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: value 
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurfaceVariant,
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
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          
          // Toggle
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Theme.of(context).colorScheme.primary,
          ),
        ],
      ),
    );
  }
}