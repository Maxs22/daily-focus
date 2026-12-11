import 'package:flutter/material.dart';

import '../models/exercise_library.dart';
import '../models/interval_routine.dart';
import 'package:daily_focus/core/widgets/app_button.dart';

/// Lets the user pick exercises and timings. "Listo" returns the routine to
/// the caller; saving and starting are the caller's job.
class RoutineBuilderScreen extends StatefulWidget {
  const RoutineBuilderScreen({super.key, this.initial});

  final IntervalRoutine? initial;

  @override
  State<RoutineBuilderScreen> createState() => _RoutineBuilderScreenState();
}

class _RoutineBuilderScreenState extends State<RoutineBuilderScreen> {
  late final TextEditingController _name;
  late List<String> _selected;
  late int _work;
  late int _rest;
  late int _rounds;
  late int _prep;
  late bool _show;

  @override
  void initState() {
    super.initState();
    final r = widget.initial;
    _name = TextEditingController(text: r?.name ?? 'Mi rutina');
    _selected = List.of(r?.exerciseIds ?? const <String>[]);
    _work = r?.workSeconds ?? 30;
    _rest = r?.restSeconds ?? 15;
    _rounds = r?.rounds ?? 8;
    _prep = r?.prepSeconds ?? 5;
    _show = r?.showExercises ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _canFinish =>
      _name.text.trim().isNotEmpty && (!_show || _selected.isNotEmpty);

  Widget _stepper(String label, int value, int min, int max, int step,
      ValueChanged<int> onChanged, String id) {
    return Row(
      children: [
        Expanded(child: Text(label)),
        IconButton(
          key: Key('$id-minus'),
          icon: const Icon(Icons.remove),
          onPressed: value - step >= min ? () => onChanged(value - step) : null,
        ),
        SizedBox(
          width: 48,
          child: Text('$value', key: Key(id), textAlign: TextAlign.center),
        ),
        IconButton(
          key: Key('$id-plus'),
          icon: const Icon(Icons.add),
          onPressed: value + step <= max ? () => onChanged(value + step) : null,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Armar rutina')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            key: const Key('name-field'),
            controller: _name,
            decoration: const InputDecoration(labelText: 'Nombre'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          _stepper('Trabajo (s)', _work, 5, 300, 5,
              (v) => setState(() => _work = v), 'work'),
          _stepper('Descanso (s)', _rest, 0, 300, 5,
              (v) => setState(() => _rest = v), 'rest'),
          _stepper('Rondas', _rounds, 1, 50, 1,
              (v) => setState(() => _rounds = v), 'rounds'),
          _stepper('Preparación (s)', _prep, 0, 30, 5,
              (v) => setState(() => _prep = v), 'prep'),
          SwitchListTile(
            key: const Key('show-exercises-switch'),
            contentPadding: EdgeInsets.zero,
            title: const Text('Mostrar ejercicios'),
            subtitle: const Text('Apagado: solo temporizador de intervalos'),
            value: _show,
            onChanged: (v) => setState(() => _show = v),
          ),
          if (_show) ...[
            const SizedBox(height: 8),
            Text('Ejercicios (${_selected.length})',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final e in ExerciseLibrary.all)
                  FilterChip(
                    key: Key('chip-${e.id}'),
                    label: Text(e.name),
                    selected: _selected.contains(e.id),
                    onSelected: (on) => setState(() {
                      if (on) {
                        _selected.add(e.id);
                      } else {
                        _selected.remove(e.id);
                      }
                    }),
                  ),
              ],
            ),
          ],
        ],
      ),
      // Pinned so it is always reachable, however many chips are shown.
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: AppButton.primary(
            key: const Key('done-button'),
            label: 'Listo',
            isExpanded: true,
            onPressed: _canFinish
                ? () => Navigator.of(context).pop(IntervalRoutine(
                      name: _name.text.trim(),
                      exerciseIds: _selected,
                      workSeconds: _work,
                      restSeconds: _rest,
                      rounds: _rounds,
                      prepSeconds: _prep,
                      showExercises: _show,
                    ))
                : null,
          ),
        ),
      ),
    );
  }
}
