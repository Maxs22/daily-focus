import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/pomodoro_controller.dart';

class DailyStatsWidget extends StatelessWidget {
  const DailyStatsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final PomodoroController controller = Get.find();

    return Obx(() {
      final workTimeMinutes = controller.totalWorkTimeToday;
      final breakTimeMinutes = controller.totalBreakTimeToday;
      
      return Row(
        children: [
          Expanded(
            child: _buildStatItem(
              icon: Icons.work,
              label: 'Trabajo',
              value: _formatMinutes(workTimeMinutes),
              color: Get.theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildStatItem(
              icon: Icons.coffee,
              label: 'Descanso',
              value: _formatMinutes(breakTimeMinutes),
              color: Get.theme.colorScheme.secondary,
            ),
          ),
        ],
      );
    });
  }

  String _formatMinutes(int totalMinutes) {
    if (totalMinutes < 60) {
      return '${totalMinutes}m';
    }
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    if (minutes == 0) {
      return '${hours}h';
    }
    return '${hours}h ${minutes}m';
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 16,
                color: color,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: Get.textTheme.bodySmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Get.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: Get.theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
