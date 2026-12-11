import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:daily_focus/core/widgets/app_button.dart';

class TaskDialog extends StatefulWidget {
  final String? currentTask;
  
  const TaskDialog({super.key, this.currentTask});

  @override
  State<TaskDialog> createState() => _TaskDialogState();
}

class _TaskDialogState extends State<TaskDialog> {
  late TextEditingController _controller;
  bool _isCommonPomodoro = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentTask);
    _isCommonPomodoro = widget.currentTask == null || widget.currentTask!.isEmpty;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(
            Icons.task_alt,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 12),
          const Text('¿En qué vas a trabajar?'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Opción: Pomodoro común
          CheckboxListTile(
            value: _isCommonPomodoro,
            onChanged: (value) {
              setState(() {
                _isCommonPomodoro = value ?? false;
                if (_isCommonPomodoro) {
                  _controller.clear();
                }
              });
            },
            title: const Text('Pomodoro común'),
            subtitle: const Text('Sin tarea específica'),
            contentPadding: EdgeInsets.zero,
          ),
          
          const SizedBox(height: 16),
          
          // Campo de tarea
          TextField(
            controller: _controller,
            enabled: !_isCommonPomodoro,
            decoration: InputDecoration(
              labelText: 'Nombre de la tarea',
              hintText: 'Ej: Estudiar matemáticas, Programar app...',
              prefixIcon: const Icon(Icons.edit_note),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            maxLength: 100,
            textCapitalization: TextCapitalization.sentences,
          ),
        ],
      ),
      actions: [
        AppButton.text(
          label: 'Cancelar',
          onPressed: () => Get.back(),
        ),
        AppButton.primary(
          label: 'Iniciar',
          onPressed: () {
            if (_isCommonPomodoro) {
              Get.back(result: null); // Sin tarea
            } else if (_controller.text.trim().isNotEmpty) {
              Get.back(result: _controller.text.trim());
            } else {
              Get.snackbar(
                'Tarea requerida',
                'Por favor ingresa un nombre para la tarea',
                snackPosition: SnackPosition.BOTTOM,
              );
            }
          },
        ),
      ],
    );
  }
}

