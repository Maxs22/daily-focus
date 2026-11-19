import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/settings_controller.dart';

class DurationSettingsWidget extends StatelessWidget {
  const DurationSettingsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final SettingsController controller = Get.find();

    return Obx(() => Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'DURACIONES',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            
            // Configuración de duraciones
            _buildDurationCard(
              context,
              title: 'POMODORO',
              currentDuration: () => controller.pomodoroDuration,
              onChanged: controller.updatePomodoroDuration,
              color: Theme.of(context).colorScheme.primary,
            ),
            
            const SizedBox(height: 12),
            
            _buildDurationCard(
              context,
              title: 'RECESO',
              currentDuration: () => controller.shortBreakDuration,
              onChanged: controller.updateShortBreakDuration,
              color: Theme.of(context).colorScheme.secondary,
            ),
            
            const SizedBox(height: 12),
            
            _buildDurationCard(
              context,
              title: 'DESCANSO',
              currentDuration: () => controller.longBreakDuration,
              onChanged: controller.updateLongBreakDuration,
              color: Theme.of(context).colorScheme.tertiary,
            ),
          ],
        ),
      ),
    ));
  }

  Widget _buildDurationCard(
    BuildContext context, {
    required String title,
    required int Function() currentDuration,
    required Function(int) onChanged,
    required Color color,
  }) {
    final duration = currentDuration();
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
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onPrimary,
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
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                Text(
                  '$duration minutos',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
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
                context,
                icon: Icons.remove,
                onTap: () {
                  final current = currentDuration();
                  if (current > 1) onChanged(current - 1);
                },
                enabled: duration > 1,
              ),
              const SizedBox(width: 8),
              _buildAdjustButton(
                context,
                icon: Icons.add,
                onTap: () {
                  final current = currentDuration();
                  if (current < 60) onChanged(current + 1);
                },
                enabled: duration < 60,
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
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: enabled 
              ? Theme.of(context).colorScheme.primary 
              : Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(
          icon,
          size: 16,
          color: enabled 
              ? Theme.of(context).colorScheme.onPrimary 
              : Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.5),
        ),
      ),
    );
  }
}
