import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/settings_controller.dart';
import 'sound_card_widget.dart';

class SoundSettingsWidget extends StatelessWidget {
  const SoundSettingsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final SettingsController controller = Get.find();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'TEMAS DE SONIDO',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            
            // Sonido de notificación
            SoundCardWidget(
              title: 'SONIDO DE NOTIFICACIÓN',
              currentSound: controller.notificationSound,
              onChanged: controller.updateNotificationSound,
              icon: Icons.notifications,
            ),
            
            const SizedBox(height: 12),
            
            // Sonido de alarma
            SoundCardWidget(
              title: 'SONIDO DE ALARMA',
              currentSound: controller.alarmSound,
              onChanged: controller.updateAlarmSound,
              icon: Icons.alarm,
            ),
          ],
        ),
      ),
    );
  }
}