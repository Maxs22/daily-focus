import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../core/services/ads_service.dart';
import '../controllers/pomodoro_controller.dart';
import '../models/pomodoro_timer.dart';
import 'widgets/pomodoro_timer_widget.dart';
import 'widgets/pomodoro_controls_widget.dart';
import 'widgets/pomodoro_progress_widget.dart';
import 'widgets/task_title_widget.dart';

class PomodoroHomeScreen extends StatelessWidget {
  const PomodoroHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final PomodoroController controller = Get.find();
    
    // Intentar obtener AdsService, puede no estar disponible
    AdsService? adsService;
    try {
      adsService = Get.find<AdsService>();
    } catch (e) {
      // AdsService no está disponible
    }

    // Padding consistente
    const double horizontalPadding = 20.0;
    const double verticalSpacing = 24.0;

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        
        // Si el timer está corriendo, mostrar diálogo
        if (controller.currentTimer.isRunning) {
          final shouldExit = await _showExitDialog(context, controller);
          if (shouldExit == true) {
            SystemNavigator.pop();
          }
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: SafeArea(
          child: Column(
            children: [
              // Contenido principal
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: 16,
                  ),
                  child: Column(
                    children: [
                      // Título y contador de tarea
                      const TaskTitleWidget(),
                      
                      const SizedBox(height: verticalSpacing),
                      
                      // Progreso hacia meta diaria
                      PomodoroProgressWidget(),
                      
                      const SizedBox(height: verticalSpacing),
                      
                      // Timer principal
                      PomodoroTimerWidget(),
                      
                      const SizedBox(height: verticalSpacing),
                      
                      // Controles del timer
                      PomodoroControlsWidget(),
                      
                      const SizedBox(height: verticalSpacing),
                      
                      // Información de sesión actual
                      _buildSessionInfo(controller),
                      
                      const SizedBox(height: verticalSpacing),
                      
                      // Anuncio banner (discreto)
                      if (adsService != null) 
                        Center(child: adsService.buildPomodoroBannerAd()),
                      
                      const SizedBox(height: 90), // Espacio para la barra de navegación
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Mostrar diálogo al presionar atrás con timer corriendo
  Future<bool?> _showExitDialog(BuildContext context, PomodoroController controller) async {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Row(
          children: [
            Icon(
              Iconsax.warning_2_copy,
              color: Get.theme.colorScheme.tertiary,
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text('Pomodoro en Progreso'),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '¿Qué deseas hacer con el timer actual?',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Get.theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Iconsax.timer_copy,
                    color: Get.theme.colorScheme.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tiempo restante',
                          style: TextStyle(
                            fontSize: 12,
                            color: Get.theme.colorScheme.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                        Text(
                          controller.currentTimer.formattedTime,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'El timer seguirá corriendo en segundo plano y recibirás una notificación cuando termine.',
              style: TextStyle(
                fontSize: 12,
                color: Get.theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
        actions: [
          // Cancelar timer y salir
          TextButton.icon(
            onPressed: () {
              controller.stopTimer();
              Navigator.of(dialogContext).pop(true);
            },
            icon: Icon(
              Iconsax.close_circle_copy,
              size: 18,
              color: Get.theme.colorScheme.error,
            ),
            label: Text(
              'Cancelar Timer',
              style: TextStyle(color: Get.theme.colorScheme.error),
            ),
          ),
          // Continuar en background
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(dialogContext).pop(true);
            },
            icon: const Icon(Iconsax.play_circle_copy, size: 18),
            label: const Text('Continuar en Background'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Get.theme.colorScheme.primary,
              foregroundColor: Get.theme.colorScheme.onPrimary,
            ),
          ),
        ],
        actionsAlignment: MainAxisAlignment.spaceBetween,
      ),
    );
  }

  Widget _buildSessionInfo(PomodoroController controller) {
    return Obx(() {
      final timer = controller.currentTimer;
      
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sesión Actual',
                style: Get.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              
              Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Get.theme.colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    timer.typeText,
                    style: Get.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              
              if (timer.taskDescription != null && timer.taskDescription!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Tarea: ${timer.taskDescription}',
                  style: Get.textTheme.bodySmall?.copyWith(
                    color: Get.theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ],
              
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Duración: ${timer.formattedTotalTime}',
                    style: Get.textTheme.bodySmall,
                  ),
                  Text(
                    'Estado: ${timer.stateText}',
                    style: Get.textTheme.bodySmall?.copyWith(
                      color: _getStateColor(timer.state),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    });
  }

  Color _getStateColor(TimerState state) {
    switch (state) {
      case TimerState.stopped:
        return Get.theme.colorScheme.onSurfaceVariant;
      case TimerState.running:
        return Get.theme.colorScheme.primary;
      case TimerState.paused:
        return Get.theme.colorScheme.tertiary;
      case TimerState.completed:
        return Get.theme.colorScheme.secondary;
    }
  }
}
