import 'package:flutter/material.dart';

import '../models/interval_presets.dart';
import '../models/interval_routine.dart';
import '../services/get_storage_routine_store.dart';
import '../services/routine_repository.dart';
import 'interval_workout_screen.dart';
import 'routine_builder_screen.dart';

/// Entry point of the interval mode: presets, saved routines and the builder.
class IntervalHomeScreen extends StatefulWidget {
  IntervalHomeScreen({super.key, RoutineRepository? repository})
      : repository =
            repository ?? RoutineRepository(GetStorageRoutineStore());

  final RoutineRepository repository;

  @override
  State<IntervalHomeScreen> createState() => _IntervalHomeScreenState();
}

class _IntervalHomeScreenState extends State<IntervalHomeScreen> {
  late List<IntervalRoutine> _saved;

  @override
  void initState() {
    super.initState();
    _saved = widget.repository.list();
  }

  void _open(IntervalRoutine routine) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => IntervalWorkoutScreen(routine: routine),
    ));
  }

  Future<void> _create() async {
    final routine = await Navigator.of(context).push<IntervalRoutine>(
      MaterialPageRoute(builder: (_) => const RoutineBuilderScreen()),
    );
    if (routine == null || !mounted) return;
    widget.repository.save(routine);
    setState(() => _saved = widget.repository.list());
    _open(routine);
  }

  void _delete(IntervalRoutine routine) {
    widget.repository.delete(routine.name);
    setState(() => _saved = widget.repository.list());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Intervalos')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          FilledButton.icon(
            key: const Key('create-routine'),
            onPressed: _create,
            icon: const Icon(Icons.add),
            label: const Text('Armar rutina'),
          ),
          const SizedBox(height: 16),
          Text('Rutinas listas', style: theme.textTheme.titleMedium),
          for (final p in IntervalPresets.all)
            ListTile(
              key: Key('preset-${p.id}'),
              contentPadding: EdgeInsets.zero,
              title: Text(p.title),
              subtitle: Text(p.subtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _open(p.routine),
            ),
          if (_saved.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Mis rutinas', style: theme.textTheme.titleMedium),
            for (final r in _saved)
              ListTile(
                key: Key('saved-${r.name}'),
                contentPadding: EdgeInsets.zero,
                title: Text(r.name),
                subtitle: Text(
                    '${r.workSeconds}s / ${r.restSeconds}s x ${r.rounds}'),
                onTap: () => _open(r),
                trailing: IconButton(
                  key: Key('delete-${r.name}'),
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _delete(r),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
