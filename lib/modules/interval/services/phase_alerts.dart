import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../models/interval_plan.dart';

/// One notification announcing a phase change, [delay] from now.
class PhaseAlert {
  const PhaseAlert({
    required this.delay,
    required this.title,
    required this.body,
    required this.timeout,
  });

  final Duration delay;
  final String title;
  final String body;

  /// Length of the announced phase; the notification dismisses itself then.
  final Duration timeout;
}

/// Alerts for every phase change still ahead of segment [index].
List<PhaseAlert> buildPhaseAlerts(
  List<IntervalSegment> segments,
  int index,
  int remaining,
  String Function(String exerciseId) nameOf,
) {
  final alerts = <PhaseAlert>[];
  var seconds = remaining;
  for (var i = index + 1; i < segments.length; i++) {
    final segment = segments[i];
    final work = segment.phase == IntervalPhase.work;
    final id = work ? segment.exerciseId : segment.nextExerciseId;
    alerts.add(PhaseAlert(
      delay: Duration(seconds: seconds),
      title: work ? 'Trabajo' : 'Descanso',
      body: id == null
          ? 'Ronda ${segment.round}'
          : work
              ? nameOf(id)
              : 'Sigue: ${nameOf(id)}',
      timeout: Duration(seconds: segment.seconds),
    ));
    seconds += segment.seconds;
  }
  alerts.add(PhaseAlert(
    delay: Duration(seconds: seconds),
    title: 'Rutina completa',
    body: '¡Buen trabajo!',
    timeout: const Duration(minutes: 5),
  ));
  return alerts;
}

abstract class PhaseAlertScheduler {
  /// Replaces whatever was scheduled before.
  Future<void> schedule(List<PhaseAlert> alerts);
  Future<void> cancel();
}

/// Exact alarms, so phase changes arrive with the screen off. Wearables such as
/// the Galaxy Fit3 mirror them and vibrate; the app's own beeps carry the sound.
class NotificationPhaseAlerts implements PhaseAlertScheduler {
  static const _firstId = 2000;
  static const _maxAlerts = 120;
  final _plugin = FlutterLocalNotificationsPlugin();

  // Serialized so a quick pause/resume cannot interleave two schedules.
  Future<void> _queue = Future.value();

  Future<void> _enqueue(Future<void> Function() work) =>
      _queue = _queue.then((_) => work()).catchError((Object error) {
        debugPrint('[PhaseAlerts] $error');
      });

  Future<void> _cancelAll() async {
    for (final pending in await _plugin.pendingNotificationRequests()) {
      if (pending.id >= _firstId && pending.id < _firstId + _maxAlerts) {
        await _plugin.cancel(pending.id);
      }
    }
  }

  @override
  Future<void> cancel() => _enqueue(_cancelAll);

  @override
  Future<void> schedule(List<PhaseAlert> alerts) {
    final start = tz.TZDateTime.now(tz.UTC);
    return _enqueue(() async {
      await _cancelAll();
      for (var i = 0; i < alerts.length && i < _maxAlerts; i++) {
        final alert = alerts[i];
        await _plugin.zonedSchedule(
          _firstId + i,
          alert.title,
          alert.body,
          start.add(alert.delay),
          NotificationDetails(
            android: AndroidNotificationDetails(
              'interval_phases',
              'Fases de intervalos',
              channelDescription: 'Avisa cada cambio de fase, también al reloj',
              // Vibrates without covering the workout with a banner.
              importance: Importance.defaultImportance,
              priority: Priority.defaultPriority,
              playSound: false,
              enableVibration: true,
              timeoutAfter: alert.timeout.inMilliseconds,
              category: AndroidNotificationCategory.workout,
              visibility: NotificationVisibility.public,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.alarmClock,
        );
      }
    });
  }
}
