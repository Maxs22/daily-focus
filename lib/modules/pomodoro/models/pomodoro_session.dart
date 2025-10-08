enum PomodoroType {
  pomodoro,
  shortBreak,
  longBreak,
}

class PomodoroSession {
  final int? id;
  final DateTime startTime;
  final DateTime? endTime;
  final int duration; // en minutos
  final PomodoroType type;
  final bool isCompleted;
  final String? taskDescription;
  final int? productivityRating; // 1-5
  final String? notes;
  final DateTime createdAt;

  PomodoroSession({
    this.id,
    required this.startTime,
    this.endTime,
    required this.duration,
    required this.type,
    this.isCompleted = false,
    this.taskDescription,
    this.productivityRating,
    this.notes,
    required this.createdAt,
  });

  // Convertir a Map para base de datos
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'start_time': startTime.toIso8601String(),
      'end_time': endTime?.toIso8601String(),
      'duration': duration,
      'type': type.name,
      'is_completed': isCompleted ? 1 : 0,
      'task_description': taskDescription,
      'productivity_rating': productivityRating,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Crear desde Map de base de datos
  factory PomodoroSession.fromMap(Map<String, dynamic> map) {
    return PomodoroSession(
      id: map['id'] as int?,
      startTime: DateTime.parse(map['start_time'] as String),
      endTime: map['end_time'] != null ? DateTime.parse(map['end_time'] as String) : null,
      duration: map['duration'] as int,
      type: PomodoroType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => PomodoroType.pomodoro,
      ),
      isCompleted: (map['is_completed'] as int) == 1,
      taskDescription: map['task_description'] as String?,
      productivityRating: map['productivity_rating'] as int?,
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  // Crear copia con cambios
  PomodoroSession copyWith({
    int? id,
    DateTime? startTime,
    DateTime? endTime,
    int? duration,
    PomodoroType? type,
    bool? isCompleted,
    String? taskDescription,
    int? productivityRating,
    String? notes,
    DateTime? createdAt,
  }) {
    return PomodoroSession(
      id: id ?? this.id,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      duration: duration ?? this.duration,
      type: type ?? this.type,
      isCompleted: isCompleted ?? this.isCompleted,
      taskDescription: taskDescription ?? this.taskDescription,
      productivityRating: productivityRating ?? this.productivityRating,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // Obtener duración en segundos
  int get durationInSeconds => duration * 60;

  // Obtener tiempo transcurrido
  Duration get elapsedTime {
    final end = endTime ?? DateTime.now();
    return end.difference(startTime);
  }

  // Verificar si la sesión está activa
  bool get isActive => !isCompleted && endTime == null;

  // Obtener tiempo restante
  Duration get remainingTime {
    if (isCompleted) return Duration.zero;
    final elapsed = elapsedTime;
    final total = Duration(minutes: duration);
    final remaining = total - elapsed;
    return remaining.isNegative ? Duration.zero : remaining;
  }

  // Obtener progreso (0.0 - 1.0)
  double get progress {
    final elapsed = elapsedTime.inSeconds;
    final total = durationInSeconds;
    return (elapsed / total).clamp(0.0, 1.0);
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

  @override
  String toString() {
    return 'PomodoroSession(id: $id, type: $type, duration: $duration, isCompleted: $isCompleted)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PomodoroSession && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
