import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/pomodoro_controller.dart';
import '../../models/pomodoro_timer.dart';

class DurationAdjusterWidget extends StatelessWidget {
  final PomodoroTimer timer;
  final PomodoroController controller;

  const DurationAdjusterWidget({
    super.key,
    required this.timer,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    if (timer.isRunning) return const SizedBox.shrink();
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Get.theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            'Ajustar Duración',
            style: Get.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildDurationButton(
                label: '-5',
                onTap: () => _adjustDuration(-5),
              ),
              _buildDurationDisplay(),
              _buildDurationButton(
                label: '+5',
                onTap: () => _adjustDuration(5),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDurationButton({
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: Get.theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
          borderRadius: BorderRadius.circular(25),
        ),
        child: Center(
          child: Text(
            label,
            style: Get.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: Get.theme.colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDurationDisplay() {
    final minutes = timer.totalSeconds ~/ 60;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Color(int.parse(timer.typeColor.replaceFirst('#', '0xFF'))),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$minutes min',
        style: Get.textTheme.titleMedium?.copyWith(
          color: Get.theme.colorScheme.onPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  void _adjustDuration(int minutes) {
    final currentMinutes = timer.totalSeconds ~/ 60;
    final newMinutes = (currentMinutes + minutes).clamp(1, 60);
    controller.updateTimerDuration(newMinutes);
  }
}
