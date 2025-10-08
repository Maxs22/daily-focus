import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../controllers/pomodoro_controller.dart';

class TaskTitleWidget extends StatelessWidget {
  const TaskTitleWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final PomodoroController controller = Get.find();
    final TextEditingController textController = TextEditingController();

    return Obx(() {
      final currentTitle = controller.currentTaskTitle;
      final sessionPomodoros = controller.sessionCompletedPomodoros;
      final sessionBreaks = controller.sessionCompletedBreaks;
      final isRunning = controller.currentTimer.isRunning;

      // Actualizar el texto del controller si cambia
      if (textController.text != currentTitle) {
        textController.text = currentTitle;
        textController.selection = TextSelection.fromPosition(
          TextPosition(offset: currentTitle.length),
        );
      }

      return Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Iconsax.task_square_copy,
                    size: 20,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Tarea Actual',
                    style: Get.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const Spacer(),
                  if (currentTitle.isNotEmpty)
                    IconButton(
                      icon: const Icon(Iconsax.refresh_copy, size: 20),
                      tooltip: 'Reiniciar sesión',
                      onPressed: isRunning
                          ? null
                          : () {
                              _showResetDialog(context, controller);
                            },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Input para título de tarea
              TextField(
                controller: textController,
                enabled: !isRunning,
                decoration: InputDecoration(
                  hintText: 'Ej: Estudiar matemáticas, Programar app...',
                  prefixIcon: const Icon(Iconsax.edit_2_copy, size: 20),
                  suffixIcon: currentTitle.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Iconsax.close_circle_copy, size: 20),
                          onPressed: isRunning
                              ? null
                              : () {
                                  textController.clear();
                                  controller.setTaskTitle('');
                                },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                onSubmitted: (value) {
                  if (value.trim().isNotEmpty) {
                    // Crear tarea en la base de datos
                    controller.createTask(value.trim());
                  }
                },
                onChanged: (value) {
                  // Solo actualizar el título sin resetear la sesión
                  controller.updateTaskTitle(value);
                },
                maxLines: 1,
                textInputAction: TextInputAction.done,
              ),
              
              const SizedBox(height: 12),
              
              // Contador de sesión y botón de completar
              if (currentTitle.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _buildSessionCounter(
                              context,
                              icon: Iconsax.flash_1_copy,
                              label: 'Pomodoros',
                              count: sessionPomodoros,
                              color: Get.theme.colorScheme.primary,
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 30,
                            color: Theme.of(context).dividerColor,
                          ),
                          Expanded(
                            child: _buildSessionCounter(
                              context,
                              icon: Iconsax.coffee_copy,
                              label: 'Descansos',
                              count: sessionBreaks,
                              color: Get.theme.colorScheme.secondary,
                            ),
                          ),
                        ],
                      ),
                      
                      // Botón de completar tarea
                      if (sessionPomodoros > 0 && !isRunning) ...[
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => _showCompleteTaskDialog(context, controller),
                            icon: const Icon(Iconsax.tick_circle_copy, size: 20),
                            label: const Text('Completar Tarea'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Get.theme.colorScheme.primary,
                              foregroundColor: Get.theme.colorScheme.onPrimary,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    });
  }

  Widget _buildSessionCounter(
    BuildContext context, {
    required IconData icon,
    required String label,
    required int count,
    required Color color,
  }) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 4),
            Text(
              '$count',
              style: Get.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Get.textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }

  void _showResetDialog(BuildContext context, PomodoroController controller) {
    Get.dialog(
      AlertDialog(
        title: const Text('Reiniciar Sesión'),
        content: const Text(
          '¿Deseas reiniciar la sesión actual? Esto borrará el contador de pomodoros y descansos.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              controller.resetSession();
              Get.back();
              Get.snackbar(
                'Sesión reiniciada',
                'Contador de pomodoros y descansos reseteado',
                snackPosition: SnackPosition.BOTTOM,
                duration: const Duration(seconds: 2),
              );
            },
            child: const Text('Reiniciar'),
          ),
        ],
      ),
    );
  }

  void _showCompleteTaskDialog(BuildContext context, PomodoroController controller) {
    final sessionPomodoros = controller.sessionCompletedPomodoros;
    final taskTitle = controller.currentTaskTitle;
    final totalMinutes = controller.sessionTotalWorkTime;
    
    Get.dialog(
      AlertDialog(
        title: Row(
          children: [
            Icon(
              Iconsax.task_square_copy,
              color: Get.theme.colorScheme.primary,
            ),
            const SizedBox(width: 8),
            const Text('Completar Tarea'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '¿Deseas marcar esta tarea como completada?',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Get.theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Iconsax.document_text_copy,
                        size: 16,
                        color: Get.theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          taskTitle,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Iconsax.flash_1_copy,
                        size: 16,
                        color: Get.theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$sessionPomodoros pomodoros completados',
                        style: TextStyle(
                          color: Get.theme.colorScheme.onSurface.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Iconsax.timer_1_copy,
                        size: 16,
                        color: Get.theme.colorScheme.secondary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$totalMinutes minutos de trabajo',
                        style: TextStyle(
                          color: Get.theme.colorScheme.onSurface.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Esta tarea se guardará en tu historial.',
              style: TextStyle(
                fontSize: 12,
                color: Get.theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              Get.back();
              await controller.completeCurrentTask();
            },
            icon: const Icon(Iconsax.tick_circle_copy, size: 18),
            label: const Text('Completar'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Get.theme.colorScheme.primary,
              foregroundColor: Get.theme.colorScheme.onPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

