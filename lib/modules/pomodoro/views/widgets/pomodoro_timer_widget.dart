import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/pomodoro_controller.dart';
import 'timer_type_indicator_widget.dart';
import 'timer_circle_widget.dart';

class PomodoroTimerWidget extends StatelessWidget {
  const PomodoroTimerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final PomodoroController controller = Get.find();

    return Obx(() {
      final timer = controller.currentTimer;
      
      return Column(
        children: [
          // Indicador de tipo de timer
          TimerTypeIndicatorWidget(timer: timer),
          
          const SizedBox(height: 30),
          
          // Círculo del timer con tiempo dentro
          TimerCircleWidget(
            timer: timer,
            controller: controller,
          ),
        ],
      );
    });
  }
}