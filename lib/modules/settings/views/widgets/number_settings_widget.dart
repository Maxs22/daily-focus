import 'package:flutter/material.dart';
import '../../controllers/settings_controller.dart';
import 'package:get/get.dart';

class NumberSettingsWidget extends StatelessWidget {
  const NumberSettingsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final SettingsController controller = Get.find();

    return Column(
      children: [
        // Configuración de Pomodoros hasta descanso
        Obx(() => _buildNumberSetting(
          context,
          title: 'CANTIDAD DE POMODOROS',
          subtitle: 'HASTA DESCANSO',
          currentValue: () => controller.pomodorosUntilLongBreak,
          onChanged: controller.updatePomodorosUntilLongBreak,
          min: 1,
          max: 10,
        )),
        
        const SizedBox(height: 16),
        
        // Meta diaria
        Obx(() => _buildNumberSetting(
          context,
          title: 'META DIARIA',
          subtitle: 'POMODOROS POR DÍA',
          currentValue: () => controller.dailyGoal,
          onChanged: controller.updateDailyGoal,
          min: 1,
          max: 20,
        )),
      ],
    );
  }

  Widget _buildNumberSetting(
    BuildContext context, {
    required String title,
    required String subtitle,
    required int Function() currentValue,
    required Function(int) onChanged,
    required int min,
    required int max,
  }) {
    final value = currentValue();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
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
          const SizedBox(height: 12),
          
          Row(
            children: [
              // Número grande
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    value.toString(),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onPrimary,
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
                      context,
                      icon: Icons.remove,
                      onTap: () {
                        final current = currentValue();
                        if (current > min) onChanged(current - 1);
                      },
                      enabled: value > min,
                    ),
                    const SizedBox(width: 8),
                    _buildAdjustButton(
                      context,
                      icon: Icons.add,
                      onTap: () {
                        final current = currentValue();
                        if (current < max) onChanged(current + 1);
                      },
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

  Widget _buildAdjustButton(
    BuildContext context, {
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
              ? Theme.of(context).colorScheme.primary 
              : Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(
          icon,
          color: enabled 
              ? Theme.of(context).colorScheme.onPrimary 
              : Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.5),
          size: 20,
        ),
      ),
    );
  }
}