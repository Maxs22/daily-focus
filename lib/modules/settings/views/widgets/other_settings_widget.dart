import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'number_settings_widget.dart';
import 'toggle_settings_widget.dart';
import 'reset_button_widget.dart';

class OtherSettingsWidget extends StatelessWidget {
  const OtherSettingsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Get.theme.cardColor,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'OTROS AJUSTES',
              style: Get.theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: Get.theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            
            // Configuraciones numéricas
            const NumberSettingsWidget(),
            
            const SizedBox(height: 20),
            
            // Configuraciones de toggle
            const ToggleSettingsWidget(),
            
            const SizedBox(height: 20),
            
            // Botón de restablecer
            const ResetButtonWidget(),
          ],
        ),
      ),
    );
  }
}