import 'package:flutter/material.dart';
import 'daily_goal_progress_widget.dart';
import 'daily_stats_widget.dart';

class PomodoroProgressWidget extends StatelessWidget {
  const PomodoroProgressWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Progreso hacia meta diaria
        const DailyGoalProgressWidget(),
        
        const SizedBox(height: 12),
        
        // Estadísticas adicionales
        const DailyStatsWidget(),
      ],
    );
  }
}