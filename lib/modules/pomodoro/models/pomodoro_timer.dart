import 'pomodoro_session.dart';

enum TimerState {
  stopped,
  running,
  paused,
  completed,
}

class PomodoroTimer {
  final TimerState state;
  final int totalSeconds;
  final int remainingSeconds;
  final PomodoroType type;
  final String? taskDescription;
  final DateTime? startTime;
  final int completedPomodoros;
  final int completedBreaks;

  PomodoroTimer({
    required this.state,
    required this.totalSeconds,
    required this.remainingSeconds,
    required this.type,
    this.taskDescription,
    this.startTime,
    this.completedPomodoros = 0,
    this.completedBreaks = 0,
  });

  // Crear timer inicial
  factory PomodoroTimer.initial({
    required PomodoroType type,
    required int durationInMinutes,
    String? taskDescription,
  }) {
    return PomodoroTimer(
      state: TimerState.stopped,
      totalSeconds: durationInMinutes * 60,
      remainingSeconds: durationInMinutes * 60,
      type: type,
      taskDescription: taskDescription,
    );
  }

  static const Object _unchanged = Object();

  // Crear copia con cambios; null permite limpiar los campos opcionales.
  PomodoroTimer copyWith({
    TimerState? state,
    int? totalSeconds,
    int? remainingSeconds,
    PomodoroType? type,
    Object? taskDescription = _unchanged,
    Object? startTime = _unchanged,
    int? completedPomodoros,
    int? completedBreaks,
  }) {
    return PomodoroTimer(
      state: state ?? this.state,
      totalSeconds: totalSeconds ?? this.totalSeconds,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      type: type ?? this.type,
      taskDescription: identical(taskDescription, _unchanged)
          ? this.taskDescription
          : taskDescription as String?,
      startTime: identical(startTime, _unchanged)
          ? this.startTime
          : startTime as DateTime?,
      completedPomodoros: completedPomodoros ?? this.completedPomodoros,
      completedBreaks: completedBreaks ?? this.completedBreaks,
    );
  }

  // Obtener progreso (0.0 - 1.0)
  double get progress {
    if (totalSeconds == 0) return 0.0;
    return (totalSeconds - remainingSeconds) / totalSeconds;
  }

  // Obtener tiempo formateado (MM:SS)
  String get formattedTime {
    final minutes = remainingSeconds ~/ 60;
    final seconds = remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  // Obtener tiempo total formateado
  String get formattedTotalTime {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  // Verificar si está corriendo
  bool get isRunning => state == TimerState.running;

  // Verificar si está pausado
  bool get isPaused => state == TimerState.paused;

  // Verificar si está detenido
  bool get isStopped => state == TimerState.stopped;

  // Verificar si está completado
  bool get isCompleted => state == TimerState.completed;

  // Verificar si puede iniciarse
  bool get canStart => state == TimerState.stopped || state == TimerState.paused;

  // Verificar si puede pausarse
  bool get canPause => state == TimerState.running;

  // Verificar si puede detenerse
  bool get canStop => state == TimerState.running || state == TimerState.paused;

  // Obtener duración transcurrida
  Duration get elapsedDuration {
    if (startTime == null) return Duration.zero;
    return DateTime.now().difference(startTime!);
  }

  // Obtener texto del estado
  String get stateText {
    switch (state) {
      case TimerState.stopped:
        return 'Detenido';
      case TimerState.running:
        return 'Corriendo';
      case TimerState.paused:
        return 'Pausado';
      case TimerState.completed:
        return 'Completado';
    }
  }

  // Obtener texto del tipo
  String get typeText {
    switch (type) {
      case PomodoroType.pomodoro:
        return 'POMODORO';
      case PomodoroType.shortBreak:
        return 'RECESO CORTO';
      case PomodoroType.longBreak:
        return 'DESCANSO LARGO';
    }
  }

  // Obtener color del tipo
  String get typeColor {
    switch (type) {
      case PomodoroType.pomodoro:
        return '#4CAF50';
      case PomodoroType.shortBreak:
        return '#2196F3';
      case PomodoroType.longBreak:
        return '#FF9800';
    }
  }

  // Obtener siguiente tipo de timer
  PomodoroType get nextType => getNextType();

  PomodoroType getNextType({int pomodorosUntilLongBreak = 4}) {
    if (type == PomodoroType.pomodoro) {
      // El contador del timer representa los pomodoros anteriores al actual.
      final interval = pomodorosUntilLongBreak > 0 ? pomodorosUntilLongBreak : 4;
      return (completedPomodoros + 1) % interval == 0
          ? PomodoroType.longBreak 
          : PomodoroType.shortBreak;
    } else {
      // Después de cualquier descanso, volver a Pomodoro
      return PomodoroType.pomodoro;
    }
  }

  // Obtener duración sugerida para el siguiente timer
  int getNextDuration({
    required int pomodoroMinutes,
    required int shortBreakMinutes,
    required int longBreakMinutes,
    int pomodorosUntilLongBreak = 4,
  }) {
    switch (getNextType(pomodorosUntilLongBreak: pomodorosUntilLongBreak)) {
      case PomodoroType.pomodoro:
        return pomodoroMinutes;
      case PomodoroType.shortBreak:
        return shortBreakMinutes;
      case PomodoroType.longBreak:
        return longBreakMinutes;
    }
  }

  @override
  String toString() {
    return 'PomodoroTimer(state: $state, type: $type, remaining: $formattedTime, progress: ${(progress * 100).toStringAsFixed(1)}%)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PomodoroTimer &&
        other.state == state &&
        other.totalSeconds == totalSeconds &&
        other.remainingSeconds == remainingSeconds &&
        other.type == type &&
        other.taskDescription == taskDescription &&
        other.startTime == startTime &&
        other.completedPomodoros == completedPomodoros &&
        other.completedBreaks == completedBreaks;
  }

  @override
  int get hashCode {
    return Object.hash(
      state, totalSeconds, remainingSeconds, type,
      taskDescription, startTime, completedPomodoros, completedBreaks,
    );
  }
}
