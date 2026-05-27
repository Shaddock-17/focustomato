class PomodoroSession {
  int? id;
  String type; // 'focus', 'short_break', 'long_break'
  int durationSeconds;
  int? taskId;
  DateTime startedAt;
  DateTime? endedAt;
  bool isCompleted;

  PomodoroSession({
    this.id,
    required this.type,
    required this.durationSeconds,
    this.taskId,
    DateTime? startedAt,
    this.endedAt,
    this.isCompleted = false,
  }) : startedAt = startedAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'type': type,
      'duration_seconds': durationSeconds,
      'task_id': taskId,
      'started_at': startedAt.toIso8601String(),
      'ended_at': endedAt?.toIso8601String(),
      'is_completed': isCompleted ? 1 : 0,
    };
  }

  factory PomodoroSession.fromMap(Map<String, dynamic> map) {
    return PomodoroSession(
      id: map['id'] as int?,
      type: map['type'] as String,
      durationSeconds: map['duration_seconds'] as int,
      taskId: map['task_id'] as int?,
      startedAt: DateTime.parse(map['started_at'] as String),
      endedAt: map['ended_at'] != null
          ? DateTime.parse(map['ended_at'] as String)
          : null,
      isCompleted: (map['is_completed'] as int) == 1,
    );
  }
}
