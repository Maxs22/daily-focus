import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/pomodoro_controller.dart';
import 'control_buttons_widget.dart';
import 'timer_type_selector_widget.dart';
import 'duration_adjuster_widget.dart';

class PomodoroControlsWidget extends StatelessWidget {
  const PomodoroControlsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final PomodoroController controller = Get.find();

    return Obx(() {
      final timer = controller.currentTimer;
      
      return Column(
        children: [
          // Botones principales
          ControlButtonsWidget(
            timer: timer,
            controller: controller,
          ),
          
          const SizedBox(height: 20),
          
          // Selector de tipo de timer
          TimerTypeSelectorWidget(
            timer: timer,
            controller: controller,
          ),
          
          const SizedBox(height: 20),
          
          // Ajustes de duración
          DurationAdjusterWidget(
            timer: timer,
            controller: controller,
          ),
        ],
      );
    });
  }
}