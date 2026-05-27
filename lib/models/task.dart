class Task {
  int? id;
  String title;
  bool isCompleted;
  int pomodoroCount;
  int estimatedPomodoros;
  DateTime createdAt;
  DateTime updatedAt;

  Task({
    this.id,
    required this.title,
    this.isCompleted = false,
    this.pomodoroCount = 0,
    this.estimatedPomodoros = 1,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'is_completed': isCompleted ? 1 : 0,
      'pomodoro_count': pomodoroCount,
      'estimated_pomodoros': estimatedPomodoros,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as int?,
      title: map['title'] as String,
      isCompleted: (map['is_completed'] as int) == 1,
      pomodoroCount: map['pomodoro_count'] as int? ?? 0,
      estimatedPomodoros: map['estimated_pomodoros'] as int? ?? 1,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Task copyWith({
    int? id,
    String? title,
    bool? isCompleted,
    int? pomodoroCount,
    int? estimatedPomodoros,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      pomodoroCount: pomodoroCount ?? this.pomodoroCount,
      estimatedPomodoros: estimatedPomodoros ?? this.estimatedPomodoros,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
