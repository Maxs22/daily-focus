import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/pomodoro_timer.dart';

class TimerTypeIndicatorWidget extends StatelessWidget {
  final PomodoroTimer timer;

  const TimerTypeIndicatorWidget({
    super.key,
    required this.timer,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Get.theme.colorScheme.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        timer.typeText,
        style: Get.textTheme.titleMedium?.copyWith(
          color: Get.theme.colorScheme.onPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
