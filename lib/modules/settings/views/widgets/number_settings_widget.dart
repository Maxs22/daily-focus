import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/settings_controller.dart';

class NumberSettingsWidget extends StatelessWidget {
  const NumberSettingsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final SettingsController controller = Get.find();

    return Column(
      children: [
        // Configuración de Pomodoros hasta descanso
        Obx(() => _buildNumberSetting(
          title: 'CANTIDAD DE POMODOROS',
          subtitle: 'HASTA DESCANSO',
          value: controller.pomodorosUntilLongBreak,
          onChanged: controller.updatePomodorosUntilLongBreak,
          min: 1,
          max: 10,
        )),
        
        const SizedBox(height: 16),
        
        // Meta diaria
        Obx(() => _buildNumberSetting(
          title: 'META DIARIA',
          subtitle: 'POMODOROS POR DÍA',
          value: controller.dailyGoal,
          onChanged: controller.updateDailyGoal,
          min: 1,
          max: 20,
        )),
      ],
    );
  }

  Widget _buildNumberSetting({
    required String title,
    required String subtitle,
    required int value,
    required Function(int) onChanged,
    required int min,
    required int max,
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
          const SizedBox(height: 12),
          
          Row(
            children: [
              // Número grande
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Get.theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    value.toString(),
                    style: Get.textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              
              const SizedBox(width: 16),
              
              // Controles
              Expanded(
                child: Row(
                  children: [
                    _buildAdjustButton(
                      icon: Icons.remove,
                      onTap: () => onChanged(value - 1),
                      enabled: value > min,
                    ),
                    const SizedBox(width: 8),
                    _buildAdjustButton(
                      icon: Icons.add,
                      onTap: () => onChanged(value + 1),
                      enabled: value < max,
                    ),
                  ],
                ),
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
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: enabled 
              ? Get.theme.colorScheme.primary 
              : Colors.grey.withOpacity(0.3),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(
          icon,
          color: enabled ? Colors.white : Colors.grey,
          size: 20,
        ),
      ),
    );
  }
}
