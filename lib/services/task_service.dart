import 'package:hive_flutter/hive_flutter.dart';
import '../models/task.dart';

class TaskService {
  static const String _boxName = 'tasks';
  late Box<Task> _box;

  Future<void> init() async {
    _box = await Hive.openBox<Task>(_boxName);
  }

  // Guardar una tarea
  Future<void> saveTask(Task task) async {
    await _box.put(task.id, task);
  }

  // Obtener todas las tareas
  List<Task> getAllTasks() {
    return _box.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  // Obtener tareas por estado
  List<Task> getTasksByStatus(bool completed) {
    return _box.values
        .where((task) => task.isCompleted == completed)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  // Obtener tareas por prioridad
  List<Task> getTasksByPriority(TaskPriority priority) {
    return _box.values
        .where((task) => task.priority == priority)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  // Obtener tareas pendientes
  List<Task> getPendingTasks() {
    return getTasksByStatus(false);
  }

  // Obtener tareas completadas
  List<Task> getCompletedTasks() {
    return getTasksByStatus(true);
  }

  // Obtener tareas del día
  List<Task> getTodayTasks() {
    final today = DateTime.now();
    final dateKey = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    
    return _box.values
        .where((task) => task.dateKey == dateKey)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  // Obtener tarea por ID
  Task? getTaskById(String id) {
    return _box.get(id);
  }

  // Actualizar tarea
  Future<void> updateTask(Task task) async {
    await _box.put(task.id, task);
  }

  // Marcar tarea como completada
  Future<void> toggleTaskCompletion(String taskId) async {
    final task = _box.get(taskId);
    if (task != null) {
      task.isCompleted = !task.isCompleted;
      task.completedAt = task.isCompleted ? DateTime.now() : null;
      await task.save();
    }
  }

  // Eliminar tarea
  Future<void> deleteTask(String id) async {
    await _box.delete(id);
  }

  // Eliminar todas las tareas completadas
  Future<void> deleteCompletedTasks() async {
    final completedIds = _box.values
        .where((task) => task.isCompleted)
        .map((task) => task.id)
        .toList();
    
    for (final id in completedIds) {
      await _box.delete(id);
    }
  }

  // Obtener estadísticas
  Map<String, dynamic> getStats() {
    final allTasks = getAllTasks();
    final pending = allTasks.where((t) => !t.isCompleted).length;
    final completed = allTasks.where((t) => t.isCompleted).length;
    
    final byPriority = {
      'q1': allTasks.where((t) => t.priority == TaskPriority.q1 && !t.isCompleted).length,
      'q2': allTasks.where((t) => t.priority == TaskPriority.q2 && !t.isCompleted).length,
      'q3': allTasks.where((t) => t.priority == TaskPriority.q3 && !t.isCompleted).length,
      'q4': allTasks.where((t) => t.priority == TaskPriority.q4 && !t.isCompleted).length,
    };

    return {
      'total': allTasks.length,
      'pending': pending,
      'completed': completed,
      'byPriority': byPriority,
    };
  }
}
