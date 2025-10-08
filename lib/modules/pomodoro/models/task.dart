/// Modelo de tarea para seguimiento de Pomodoros
class Task {
  final int? id;
  final String title;
  final String? description;
  final String? category;
  final int priority;
  final int estimatedPomodoros;
  final int completedPomodoros;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime updatedAt;

  Task({
    this.id,
    required this.title,
    this.description,
    this.category,
    this.priority = 1,
    this.estimatedPomodoros = 1,
    this.completedPomodoros = 0,
    this.isCompleted = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  /// Crear Task desde Map (base de datos)
  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String?,
      category: map['category'] as String?,
      priority: map['priority'] as int? ?? 1,
      estimatedPomodoros: map['estimated_pomodoros'] as int? ?? 1,
      completedPomodoros: map['completed_pomodoros'] as int? ?? 0,
      isCompleted: (map['is_completed'] as int?) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  /// Convertir Task a Map (para base de datos)
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'description': description,
      'category': category,
      'priority': priority,
      'estimated_pomodoros': estimatedPomodoros,
      'completed_pomodoros': completedPomodoros,
      'is_completed': isCompleted ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Crear copia con cambios
  Task copyWith({
    int? id,
    String? title,
    String? description,
    String? category,
    int? priority,
    int? estimatedPomodoros,
    int? completedPomodoros,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      estimatedPomodoros: estimatedPomodoros ?? this.estimatedPomodoros,
      completedPomodoros: completedPomodoros ?? this.completedPomodoros,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Progreso de la tarea (0.0 - 1.0)
  double get progress {
    if (estimatedPomodoros == 0) return 0.0;
    return (completedPomodoros / estimatedPomodoros).clamp(0.0, 1.0);
  }

  /// Porcentaje de progreso
  int get progressPercentage => (progress * 100).round();

  /// Verificar si la tarea está vencida (más pomodoros de los estimados)
  bool get isOverdue => completedPomodoros > estimatedPomodoros;

  /// Tiempo estimado total en minutos (asumiendo 25 min por pomodoro)
  int get estimatedTimeMinutes => estimatedPomodoros * 25;

  /// Tiempo trabajado en minutos
  int get workedTimeMinutes => completedPomodoros * 25;

  @override
  String toString() {
    return 'Task(id: $id, title: $title, pomodoros: $completedPomodoros/$estimatedPomodoros, completed: $isCompleted)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Task && other.id == id && other.title == title;
  }

  @override
  int get hashCode => Object.hash(id, title);
}

