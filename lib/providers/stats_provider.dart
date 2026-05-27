import 'package:flutter/foundation.dart';
import '../models/pomodoro_session.dart';
import '../services/database_service.dart';

class DailyStats {
  final DateTime date;
  final int completedPomodoros;
  final int totalFocusMinutes;

  DailyStats({
    required this.date,
    required this.completedPomodoros,
    required this.totalFocusMinutes,
  });
}

class StatsProvider extends ChangeNotifier {
  int _todayPomodoros = 0;
  int _totalFocusMinutes = 0;
  int _streakDays = 0;
  List<DailyStats> _weeklyStats = [];
  List<PomodoroSession> _recentSessions = [];

  int get todayPomodoros => _todayPomodoros;
  int get totalFocusMinutes => _totalFocusMinutes;
  int get streakDays => _streakDays;
  List<DailyStats> get weeklyStats => List.unmodifiable(_weeklyStats);
  List<PomodoroSession> get recentSessions => List.unmodifiable(_recentSessions);

  Future<void> loadStats() async {
    final db = await DatabaseService().getDatabase();
    if (db == null) return;

    final today = DateTime.now();
    final todayStart =
        DateTime(today.year, today.month, today.day).toIso8601String();
    final todayEnd =
        DateTime(today.year, today.month, today.day, 23, 59, 59)
            .toIso8601String();

    final todaySessions = await db.query(
      'sessions',
      where: "type = 'focus' AND is_completed = 1 AND started_at >= ? AND started_at <= ?",
      whereArgs: [todayStart, todayEnd],
    );
    _todayPomodoros = todaySessions.length;

    final allFocusSessions = await db.query(
      'sessions',
      where: "type = 'focus' AND is_completed = 1",
    );
    _totalFocusMinutes = allFocusSessions.fold<int>(
      0,
      (sum, s) => sum + ((s['duration_seconds'] as int) ~/ 60),
    );

    _streakDays = await _calculateStreak(db);

    _weeklyStats = [];
    for (int i = 6; i >= 0; i--) {
      final date = DateTime(today.year, today.month, today.day - i);
      final dayStart =
          DateTime(date.year, date.month, date.day).toIso8601String();
      final dayEnd =
          DateTime(date.year, date.month, date.day, 23, 59, 59)
              .toIso8601String();

      final daySessions = await db.query(
        'sessions',
        where: "type = 'focus' AND is_completed = 1 AND started_at >= ? AND started_at <= ?",
        whereArgs: [dayStart, dayEnd],
      );
      _weeklyStats.add(DailyStats(
        date: date,
        completedPomodoros: daySessions.length,
        totalFocusMinutes: daySessions.fold<int>(
          0,
          (sum, s) => sum + ((s['duration_seconds'] as int) ~/ 60),
        ),
      ));
    }

    final recentMaps = await db.query(
      'sessions',
      orderBy: 'started_at DESC',
      limit: 20,
    );
    _recentSessions =
        recentMaps.map((m) => PomodoroSession.fromMap(m)).toList();

    notifyListeners();
  }

  Future<int> _calculateStreak(dynamic db) async {
    int streak = 0;
    final today = DateTime.now();

    for (int i = 0; i < 365; i++) {
      final date = DateTime(today.year, today.month, today.day - i);
      final dayStart =
          DateTime(date.year, date.month, date.day).toIso8601String();
      final dayEnd =
          DateTime(date.year, date.month, date.day, 23, 59, 59)
              .toIso8601String();

      final sessions = await db.query(
        'sessions',
        where: "type = 'focus' AND is_completed = 1 AND started_at >= ? AND started_at <= ?",
        whereArgs: [dayStart, dayEnd],
      );

      if (sessions.isEmpty) break;
      streak++;
    }

    return streak;
  }
}
