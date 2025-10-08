import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/pomodoro_controller.dart';
import '../../models/pomodoro_timer.dart';
import '../../models/pomodoro_session.dart';

class TimerTypeSelectorWidget extends StatelessWidget {
  final PomodoroTimer timer;
  final PomodoroController controller;

  const TimerTypeSelectorWidget({
    super.key,
    required this.timer,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Get.theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        children: [
          _buildTypeButton(
            type: PomodoroType.pomodoro,
            label: 'Pomodoro',
            isSelected: timer.type == PomodoroType.pomodoro,
            onTap: () => controller.changeTimerType(PomodoroType.pomodoro),
          ),
          _buildTypeButton(
            type: PomodoroType.shortBreak,
            label: 'Receso',
            isSelected: timer.type == PomodoroType.shortBreak,
            onTap: () => controller.changeTimerType(PomodoroType.shortBreak),
          ),
          _buildTypeButton(
            type: PomodoroType.longBreak,
            label: 'Descanso',
            isSelected: timer.type == PomodoroType.longBreak,
            onTap: () => controller.changeTimerType(PomodoroType.longBreak),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeButton({
    required PomodoroType type,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final color = _getTypeColor(type);
    
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: Get.textTheme.bodyMedium?.copyWith(
              color: isSelected ? Get.theme.colorScheme.onPrimary : color,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Color _getTypeColor(PomodoroType type) {
    // Usar el color primario del tema para todos los tipos
    final themeColor = Get.theme.colorScheme.primary;
    
    switch (type) {
      case PomodoroType.pomodoro:
        return themeColor;
      case PomodoroType.shortBreak:
        return themeColor.withValues(alpha: 0.7);
      case PomodoroType.longBreak:
        return themeColor.withValues(alpha: 0.85);
    }
  }
}
