import 'dart:async';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import '../models/pomodoro_session.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';
import '../utils/constants.dart';

enum TimerPhase { focus, shortBreak, longBreak }

class TimerProvider extends ChangeNotifier {
  TimerPhase _phase = TimerPhase.focus;
  int _remainingSeconds = AppConstants.focusSeconds;
  bool _isRunning = false;
  int _completedSessions = 0;
  int? _selectedTaskId;
  Timer? _timer;
  DateTime? _startedAt;
  int _totalSessionSeconds = 0;

  TimerPhase get phase => _phase;
  int get remainingSeconds => _remainingSeconds;
  bool get isRunning => _isRunning;
  int get completedSessions => _completedSessions;
  int? get selectedTaskId => _selectedTaskId;
  int get totalSessionSeconds => _totalSessionSeconds;

  double get progress {
    if (_totalSessionSeconds == 0) return 1.0;
    return _remainingSeconds / _totalSessionSeconds;
  }

  Color get phaseColor {
    switch (_phase) {
      case TimerPhase.focus:
        return AppConstants.focusColor;
      case TimerPhase.shortBreak:
        return AppConstants.shortBreakColor;
      case TimerPhase.longBreak:
        return AppConstants.longBreakColor;
    }
  }

  String get phaseLabel {
    switch (_phase) {
      case TimerPhase.focus:
        return '专注';
      case TimerPhase.shortBreak:
        return '短休';
      case TimerPhase.longBreak:
        return '长休';
    }
  }

  int get totalSecondsForPhase {
    switch (_phase) {
      case TimerPhase.focus:
        return AppConstants.focusSeconds;
      case TimerPhase.shortBreak:
        return AppConstants.shortBreakSeconds;
      case TimerPhase.longBreak:
        return AppConstants.longBreakSeconds;
    }
  }

  void setSelectedTaskId(int? taskId) {
    _selectedTaskId = taskId;
    notifyListeners();
  }

  void selectPhase(TimerPhase phase) {
    if (_isRunning) return;
    _phase = phase;
    _totalSessionSeconds = totalSecondsForPhase;
    _remainingSeconds = _totalSessionSeconds;
    notifyListeners();
  }

  void start() {
    if (_isRunning) return;
    _isRunning = true;
    _startedAt = DateTime.now();
    _totalSessionSeconds = totalSecondsForPhase;
    if (_remainingSeconds == 0) {
      _remainingSeconds = _totalSessionSeconds;
    }
    _ticker();
    notifyListeners();
  }

  void pause() {
    _isRunning = false;
    _timer?.cancel();
    notifyListeners();
  }

  void reset() {
    _isRunning = false;
    _timer?.cancel();
    _remainingSeconds = totalSecondsForPhase;
    _totalSessionSeconds = totalSecondsForPhase;
    notifyListeners();
  }

  void skip() {
    _isRunning = false;
    _timer?.cancel();
    _recordSession(isCompleted: false);
    _moveToNextPhase();
    notifyListeners();
  }

  void _ticker() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_isRunning) {
        _timer?.cancel();
        return;
      }
      if (_remainingSeconds > 0) {
        _remainingSeconds--;
        notifyListeners();
      }
      if (_remainingSeconds == 0) {
        _timerComplete();
      }
    });
  }

  void _timerComplete() {
    _isRunning = false;
    _timer?.cancel();

    if (_phase == TimerPhase.focus) {
      _completedSessions++;
      _recordSession(isCompleted: true);
      _incrementTaskPomodoro();
    } else {
      _recordSession(isCompleted: true);
    }

    try {
      NotificationService().showTimerEnd(
        title: _phase == TimerPhase.focus ? '专注完成！' : '休息结束！',
        body: _phase == TimerPhase.focus ? '干得好，休息一下吧。' : '休息完了，可以开始新的番茄了。',
      );
    } catch (_) {}

    _moveToNextPhase();
    notifyListeners();
  }

  void _incrementTaskPomodoro() {
    if (_selectedTaskId == null) return;
    DatabaseService().getDatabase().then((db) {
      if (db != null) {
        db.execute(
          'UPDATE tasks SET pomodoro_count = pomodoro_count + 1 WHERE id = ?',
          [_selectedTaskId],
        );
      }
    });
  }

  Future<void> _recordSession({required bool isCompleted}) async {
    final db = await DatabaseService().getDatabase();
    if (db == null) return;
    final session = PomodoroSession(
      type: _phase.name,
      durationSeconds: _totalSessionSeconds - _remainingSeconds,
      taskId: _phase == TimerPhase.focus ? _selectedTaskId : null,
      startedAt: _startedAt ?? DateTime.now(),
      endedAt: DateTime.now(),
      isCompleted: isCompleted,
    );
    await db.insert('sessions', session.toMap());
  }

  void _moveToNextPhase() {
    if (_phase == TimerPhase.focus) {
      if (_completedSessions % AppConstants.sessionsBeforeLongBreak == 0) {
        _phase = TimerPhase.longBreak;
      } else {
        _phase = TimerPhase.shortBreak;
      }
    } else {
      _phase = TimerPhase.focus;
    }
    _remainingSeconds = totalSecondsForPhase;
    _totalSessionSeconds = totalSecondsForPhase;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
