import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/pomodoro_controller.dart';

class DailyGoalProgressWidget extends StatelessWidget {
  const DailyGoalProgressWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final PomodoroController controller = Get.find();

    return Obx(() {
      final progress = controller.dailyGoalProgress;
      final completed = controller.completedPomodorosToday;
      final goal = controller.dailyGoal;
      final isAchieved = controller.isDailyGoalAchieved;
      
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Título y progreso
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Meta Diaria',
                    style: Get.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: isAchieved 
                          ? Get.theme.colorScheme.primary
                          : Get.theme.colorScheme.secondary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$completed/$goal',
                      style: Get.textTheme.bodySmall?.copyWith(
                        color: Get.theme.colorScheme.onPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Barra de progreso
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Get.theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isAchieved 
                        ? Get.theme.colorScheme.primary
                        : Get.theme.colorScheme.secondary,
                  ),
                  minHeight: 8,
                ),
              ),
              
              const SizedBox(height: 8),
              
              // Porcentaje y estado
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${(progress * 100).toInt()}% completado',
                    style: Get.textTheme.bodySmall?.copyWith(
                      color: Get.theme.colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                  if (isAchieved)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.celebration,
                          size: 16,
                          color: Get.theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '¡Completado!',
                          style: Get.textTheme.bodySmall?.copyWith(
                            color: Get.theme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      );
    });
  }
}
