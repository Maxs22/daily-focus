import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/pomodoro_timer.dart';

class TimerDisplayWidget extends StatelessWidget {
  final PomodoroTimer timer;

  const TimerDisplayWidget({
    super.key,
    required this.timer,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Tiempo restante
        _buildTimeDisplay(),
        
        const SizedBox(height: 16),
        
        // Progreso del timer
        _buildProgressBar(),
      ],
    );
  }

  Widget _buildTimeDisplay() {
    return Text(
      timer.formattedTime,
      style: Get.textTheme.displayMedium?.copyWith(
        fontWeight: FontWeight.w300,
        color: Get.theme.colorScheme.onSurface,
      ),
    );
  }

  Widget _buildProgressBar() {
    return Container(
      width: double.infinity,
      height: 4,
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(2),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: timer.progress,
        child: Container(
          decoration: BoxDecoration(
            color: Color(int.parse(timer.typeColor.replaceFirst('#', '0xFF'))),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }
}
