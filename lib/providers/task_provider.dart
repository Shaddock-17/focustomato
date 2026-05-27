import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../services/database_service.dart';

class TaskProvider extends ChangeNotifier {
  List<Task> _tasks = [];

  List<Task> get tasks => List.unmodifiable(_tasks);
  List<Task> get activeTasks => _tasks.where((t) => !t.isCompleted).toList();
  List<Task> get completedTasks => _tasks.where((t) => t.isCompleted).toList();

  Future<void> loadTasks() async {
    final db = await DatabaseService().getDatabase();
    if (db == null) return;
    final maps = await db.query('tasks', orderBy: 'created_at DESC');
    _tasks = maps.map((m) => Task.fromMap(m)).toList();
    notifyListeners();
  }

  Future<void> addTask(String title, {int estimatedPomodoros = 1}) async {
    final task = Task(title: title, estimatedPomodoros: estimatedPomodoros);
    final db = await DatabaseService().getDatabase();
    if (db == null) return;
    final id = await db.insert('tasks', task.toMap());
    task.id = id;
    _tasks.insert(0, task);
    notifyListeners();
  }

  Future<void> updateTask(Task task) async {
    task.updatedAt = DateTime.now();
    final db = await DatabaseService().getDatabase();
    if (db != null) {
      await db.update('tasks', task.toMap(), where: 'id = ?', whereArgs: [task.id]);
    }
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
      notifyListeners();
    }
  }

  Future<void> toggleTask(Task task) async {
    task.isCompleted = !task.isCompleted;
    task.updatedAt = DateTime.now();
    final db = await DatabaseService().getDatabase();
    if (db != null) {
      await db.update('tasks', task.toMap(), where: 'id = ?', whereArgs: [task.id]);
    }
    notifyListeners();
  }

  Future<void> deleteTask(int id) async {
    final db = await DatabaseService().getDatabase();
    if (db != null) {
      await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
    }
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  Task? findById(int id) {
    try {
      return _tasks.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }
}
