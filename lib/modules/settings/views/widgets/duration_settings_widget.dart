import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/settings_controller.dart';

class DurationSettingsWidget extends StatelessWidget {
  const DurationSettingsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final SettingsController controller = Get.find();

    return Card(
      color: Get.theme.cardColor,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'DURACIONES',
              style: Get.theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: Get.theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            
            // Configuración de duraciones
            _buildDurationCard(
              title: 'POMODORO',
              duration: controller.pomodoroDuration,
              onChanged: controller.updatePomodoroDuration,
              color: Get.theme.colorScheme.primary,
            ),
            
            const SizedBox(height: 12),
            
            _buildDurationCard(
              title: 'RECESO',
              duration: controller.shortBreakDuration,
              onChanged: controller.updateShortBreakDuration,
              color: Get.theme.colorScheme.secondary,
            ),
            
            const SizedBox(height: 12),
            
            _buildDurationCard(
              title: 'DESCANSO',
              duration: controller.longBreakDuration,
              onChanged: controller.updateLongBreakDuration,
              color: Get.theme.colorScheme.tertiary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDurationCard({
    required String title,
    required int duration,
    required Function(int) onChanged,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Icono y título
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                duration.toString(),
                style: Get.textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          
          const SizedBox(width: 12),
          
          // Título
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Get.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                Text(
                  '$duration minutos',
                  style: Get.textTheme.bodySmall?.copyWith(
                    color: Get.theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          
          // Controles de ajuste
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildAdjustButton(
                icon: Icons.remove,
                onTap: () => onChanged(duration - 1),
                enabled: duration > 1,
              ),
              const SizedBox(width: 8),
              _buildAdjustButton(
                icon: Icons.add,
                onTap: () => onChanged(duration + 1),
                enabled: duration < 60,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAdjustButton({
    required IconData icon,
    required VoidCallback onTap,
    required bool enabled,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: enabled ? Get.theme.colorScheme.primary : Colors.grey.withOpacity(0.3),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(
          icon,
          size: 16,
          color: enabled ? Colors.white : Colors.grey,
        ),
      ),
    );
  }
}
