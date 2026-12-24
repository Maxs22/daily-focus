import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/ads_service.dart';
import '../../../core/widgets/app_button.dart';
import '../models/interval_presets.dart';
import '../models/interval_routine.dart';
import '../services/get_storage_routine_store.dart';
import '../services/routine_repository.dart';
import 'interval_workout_screen.dart';
import 'routine_builder_screen.dart';
import 'widgets/routine_card.dart';

/// Entry point of the interval mode: presets, saved routines and the builder.
class IntervalHomeScreen extends StatefulWidget {
  IntervalHomeScreen({
    super.key,
    RoutineRepository? repository,
    Future<void> Function()? onSelectionConfirmed,
  })  : repository =
            repository ?? RoutineRepository(GetStorageRoutineStore()),
        onSelectionConfirmed =
            onSelectionConfirmed ?? _showSelectionInterstitial;

  final RoutineRepository repository;

  /// Runs once the user confirms an exercise selection (after "Listo"), and
  /// before the summary opens. Never runs for presets, saved routines, a
  /// cancelled builder, the Start button or during a workout.
  final Future<void> Function() onSelectionConfirmed;

  static Future<void> _showSelectionInterstitial() async {
    if (!Get.isRegistered<AdsService>()) return;
    await Get.find<AdsService>().showSelectionInterstitial();
  }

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
    if (Get.isRegistered<AdsService>()) {
      // Warm up the interstitial while the user picks exercises.
      Get.find<AdsService>().preloadInterstitial();
    }
    final routine = await Navigator.of(context).push<IntervalRoutine>(
      MaterialPageRoute(builder: (_) => const RoutineBuilderScreen()),
    );
    if (routine == null || !mounted) return;
    widget.repository.save(routine);
    setState(() => _saved = widget.repository.list());
    try {
      await widget.onSelectionConfirmed();
    } catch (_) {
      // An ad problem must never block the user from continuing.
    }
    if (!mounted) return;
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
      appBar: AppBar(title: const Text('Intervalos'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          AppButton.primary(
            key: const Key('create-routine'),
            label: 'Armar rutina',
            icon: Icons.add,
            isExpanded: true,
            onPressed: _create,
          ),
          if (_saved.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text('Mis rutinas', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            for (final r in _saved) ...[
              RoutineCard(
                key: Key('saved-${r.name}'),
                title: r.name,
                subtitle:
                    '${r.workSeconds} s trabajo / ${r.restSeconds} s descanso x ${r.rounds}',
                totalSeconds: r.totalSeconds,
                playKey: Key('play-${r.name}'),
                onOpen: () => _open(r),
                deleteKey: Key('delete-${r.name}'),
                onDelete: () => _delete(r),
              ),
              const SizedBox(height: 12),
            ],
          ],
          const SizedBox(height: 12),
          Text('Rutinas listas', style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          for (final p in IntervalPresets.all) ...[
            RoutineCard(
              key: Key('preset-${p.id}'),
              title: p.title,
              subtitle: p.subtitle,
              totalSeconds: p.routine.totalSeconds,
              playKey: Key('play-${p.id}'),
              onOpen: () => _open(p.routine),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
