import 'package:hive/hive.dart';
import 'task.dart';

part 'pomodoro_session.g.dart';

@HiveType(typeId: 4)
class PomodoroSession extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime startTime;

  @HiveField(2)
  final DateTime? endTime;

  @HiveField(3)
  final int duration; // en minutos

  @HiveField(4)
  final PomodoroType type;

  @HiveField(5)
  final bool completed;

  @HiveField(6)
  final String? notes;

  @HiveField(7)
  final TaskPriority? taskPriority; // Prioridad de la tarea (Q1-Q4)

  @HiveField(8)
  final String? taskId; // ID de la tarea asociada

  PomodoroSession({
    required this.id,
    required this.startTime,
    this.endTime,
    required this.duration,
    required this.type,
    required this.completed,
    this.notes,
    this.taskPriority,
    this.taskId,
  });

  String get dateKey =>
      '${startTime.year}-${startTime.month.toString().padLeft(2, '0')}-${startTime.day.toString().padLeft(2, '0')}';
}

@HiveType(typeId: 5)
enum PomodoroType {
  @HiveField(0)
  work, // Sesión de trabajo

  @HiveField(1)
  shortBreak, // Descanso corto

  @HiveField(2)
  longBreak, // Descanso largo
}

extension PomodoroTypeExtension on PomodoroType {
  String get label {
    switch (this) {
      case PomodoroType.work:
        return 'Trabajo';
      case PomodoroType.shortBreak:
        return 'Descanso Corto';
      case PomodoroType.longBreak:
        return 'Descanso Largo';
    }
  }

  int get defaultDuration {
    switch (this) {
      case PomodoroType.work:
        return 25; // 25 minutos
      case PomodoroType.shortBreak:
        return 5; // 5 minutos
      case PomodoroType.longBreak:
        return 15; // 15 minutos
    }
  }
}
