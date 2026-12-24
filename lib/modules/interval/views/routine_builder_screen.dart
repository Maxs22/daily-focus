import 'package:flutter/material.dart';

import '../../../core/widgets/app_button.dart';
import '../models/exercise.dart';
import '../models/exercise_library.dart';
import '../models/interval_routine.dart';
import 'widgets/exercise_pose_widget.dart';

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
  late final Set<ExerciseSection> _open;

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
    _open = {
      ExerciseSection.values.first,
      for (final id in _selected)
        if (ExerciseLibrary.byId(id) case final e?) e.section,
    };
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _canFinish =>
      _name.text.trim().isNotEmpty && (!_show || _selected.isNotEmpty);

  int get _totalSeconds => IntervalRoutine(
        name: 'preview',
        exerciseIds: const [],
        workSeconds: _work,
        restSeconds: _rest,
        rounds: _rounds,
        prepSeconds: _prep,
      ).totalSeconds;

  String get _totalLabel {
    final t = _totalSeconds;
    return 'Total ${t ~/ 60}:${(t % 60).toString().padLeft(2, '0')} min';
  }

  void _toggle(String id) {
    setState(() {
      if (!_selected.remove(id)) _selected.add(id);
    });
  }

  Widget _stepper(String label, String unit, int value, int min, int max,
      int step, ValueChanged<int> onChanged, String id) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: theme.textTheme.bodyLarge)),
          IconButton.filledTonal(
            key: Key('$id-minus'),
            tooltip: 'Menos',
            icon: const Icon(Icons.remove),
            onPressed:
                value - step >= min ? () => onChanged(value - step) : null,
          ),
          SizedBox(
            width: 64,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '$value',
                  key: Key(id),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (unit.isNotEmpty)
                  Text(' $unit',
                      style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
          IconButton.filledTonal(
            key: Key('$id-plus'),
            tooltip: 'Más',
            icon: const Icon(Icons.add),
            onPressed:
                value + step <= max ? () => onChanged(value + step) : null,
          ),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration(ThemeData theme) => BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: .45),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      );

  Widget _section(ExerciseSection section) {
    final theme = Theme.of(context);
    final exercises = ExerciseLibrary.inSection(section);
    final open = _open.contains(section);
    final chosen = exercises.where((e) => _selected.contains(e.id)).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          key: Key('section-${section.name}'),
          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
          title: Text(section.label, style: theme.textTheme.titleSmall),
          // In the trailing slot so selecting never changes the header height.
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (chosen > 0) Text(chosen == 1 ? '1 elegido' : '$chosen elegidos'),
              const SizedBox(width: 8),
              Icon(open ? Icons.expand_less : Icons.expand_more),
            ],
          ),
          onTap: () => setState(() {
            if (!_open.remove(section)) _open.add(section);
          }),
        ),
        if (open)
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            padding: const EdgeInsets.only(bottom: 8),
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.4,
            children: [
              for (final e in exercises)
                _ExerciseTile(
                  key: Key('chip-${e.id}'),
                  id: e.id,
                  name: e.name,
                  order: _selected.indexOf(e.id) + 1,
                  onTap: () => _toggle(e.id),
                ),
            ],
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Armar rutina'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          TextField(
            key: const Key('name-field'),
            controller: _name,
            decoration: const InputDecoration(
              labelText: 'Nombre',
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
            decoration: _cardDecoration(theme),
            child: Column(
              children: [
                _stepper('Trabajo', 's', _work, 5, 300, 5,
                    (v) => setState(() => _work = v), 'work'),
                _stepper('Descanso', 's', _rest, 0, 300, 5,
                    (v) => setState(() => _rest = v), 'rest'),
                _stepper('Rondas', '', _rounds, 1, 50, 1,
                    (v) => setState(() => _rounds = v), 'rounds'),
                _stepper('Preparación', 's', _prep, 0, 30, 5,
                    (v) => setState(() => _prep = v), 'prep'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Material(
            color: theme.colorScheme.surfaceContainerHighest
                .withValues(alpha: .45),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
            clipBehavior: Clip.antiAlias,
            child: SwitchListTile(
              key: const Key('show-exercises-switch'),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              title: const Text('Mostrar ejercicios'),
              subtitle: const Text('Apagado: solo temporizador de intervalos'),
              value: _show,
              onChanged: (v) => setState(() => _show = v),
            ),
          ),
          if (_show) ...[
            const SizedBox(height: 20),
            Text('Ejercicios (${_selected.length})',
                style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text('Se hacen en el orden en que los elegís.',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 12),
            for (final section in ExerciseSection.values) _section(section),
          ],
        ],
      ),
      // Pinned so it is always reachable, however many exercises are shown.
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _totalLabel,
                key: const Key('builder-total'),
                style: theme.textTheme.titleSmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 8),
              AppButton.primary(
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
            ],
          ),
        ),
      ),
    );
  }
}

/// Fixed-size selectable exercise: selection only changes colors and the
/// order badge, so neighbors never move under the user's finger.
class _ExerciseTile extends StatelessWidget {
  const _ExerciseTile({
    super.key,
    required this.id,
    required this.name,
    required this.order,
    required this.onTap,
  });

  final String id;
  final String name;

  /// 1-based position in the routine, 0 when not selected.
  final int order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selected = order > 0;
    return Material(
      color: selected
          ? scheme.primary.withValues(alpha: .16)
          : scheme.surfaceContainerHighest.withValues(alpha: .45),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          width: 1.5,
          color: selected ? scheme.primary : scheme.outlineVariant,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Semantics(
          selected: selected,
          button: true,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                ExercisePoseWidget(exerciseId: id, animating: false, size: 40),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected ? scheme.primary : Colors.transparent,
                    border: Border.all(
                      width: 1.5,
                      color: selected ? scheme.primary : scheme.outline,
                    ),
                  ),
                  child: selected
                      ? Text(
                          '$order',
                          key: Key('order-$id'),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
