import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/pomodoro_controller.dart';
import '../../models/pomodoro_timer.dart';

class ControlButtonsWidget extends StatelessWidget {
  final PomodoroTimer timer;
  final PomodoroController controller;

  const ControlButtonsWidget({
    super.key,
    required this.timer,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Botón de detener
        if (timer.canStop)
          _buildControlButton(
            icon: Icons.stop,
            label: 'Detener',
            color: Get.theme.colorScheme.error,
            onTap: controller.stopTimer,
          ),
        
        // Botón de pausar/continuar
        if (timer.canPause || timer.canStart)
          _buildControlButton(
            icon: timer.isRunning ? Icons.pause : Icons.play_arrow,
            label: timer.isRunning ? 'Pausar' : 'Iniciar',
            color: timer.isRunning 
                ? Get.theme.colorScheme.tertiary
                : Get.theme.colorScheme.primary,
            onTap: timer.isRunning ? controller.pauseTimer : controller.startTimer,
          ),
        
        // Botón de reiniciar
        if (timer.isStopped)
          _buildControlButton(
            icon: Icons.refresh,
            label: 'Reiniciar',
            color: Get.theme.colorScheme.secondary,
            onTap: controller.resetTimer,
          ),
      ],
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: Get.theme.colorScheme.onPrimary,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: Get.textTheme.bodyMedium?.copyWith(
                color: Get.theme.colorScheme.onPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
