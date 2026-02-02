import 'package:hive/hive.dart';

part 'task.g.dart';

@HiveType(typeId: 6)
class Task extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  TaskPriority priority;

  @HiveField(4)
  bool isCompleted;

  @HiveField(5)
  DateTime createdAt;

  @HiveField(6)
  DateTime? completedAt;

  @HiveField(7)
  String? blockId; // ID del bloque al que está asignada

  @HiveField(8)
  int? estimatedMinutes; // Tiempo estimado

  @HiveField(9)
  int? actualMinutes; // Tiempo real usado

  @HiveField(10)
  bool isTimerRunning; // Si el cronómetro está corriendo

  @HiveField(11)
  DateTime? timerStartTime; // Cuándo inició el cronómetro actual

  @HiveField(12)
  int accumulatedSeconds; // Segundos acumulados de sesiones anteriores

  @HiveField(13)
  List<String> subtaskIds; // IDs de subtareas

  @HiveField(14)
  String? parentTaskId; // ID de tarea padre (si es subtarea)

  @HiveField(15)
  int progressPercentage; // Progreso manual 0-100

  @HiveField(16)
  List<String> recommendedTools; // Herramientas/recursos recomendados

  @HiveField(17)
  int? predictedMinutes; // Tiempo predicho por IA

  @HiveField(18)
  String? difficultyLevel; // Fácil, Media, Difícil

  Task({
    required this.id,
    required this.title,
    this.description = '',
    required this.priority,
    this.isCompleted = false,
    required this.createdAt,
    this.completedAt,
    this.blockId,
    this.estimatedMinutes,
    this.actualMinutes,
    this.isTimerRunning = false,
    this.timerStartTime,
    this.accumulatedSeconds = 0,
    List<String>? subtaskIds,
    this.parentTaskId,
    this.progressPercentage = 0,
    List<String>? recommendedTools,
    this.predictedMinutes,
    this.difficultyLevel,
  }) : subtaskIds = subtaskIds ?? [],
       recommendedTools = recommendedTools ?? [];

  String get dateKey =>
      '${createdAt.year}-${createdAt.month.toString().padLeft(2, '0')}-${createdAt.day.toString().padLeft(2, '0')}';

  // Calcular tiempo total en segundos
  int get totalTimeSeconds {
    int total = accumulatedSeconds;
    if (isTimerRunning && timerStartTime != null) {
      total += DateTime.now().difference(timerStartTime!).inSeconds;
    }
    return total;
  }

  // Tiempo formateado HH:MM:SS
  String get formattedTime {
    final seconds = totalTimeSeconds;
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  // Iniciar cronómetro
  void startTimer() {
    isTimerRunning = true;
    timerStartTime = DateTime.now();
    save(); // Guardar en Hive
  }

  // Pausar cronómetro
  void pauseTimer() {
    if (isTimerRunning && timerStartTime != null) {
      accumulatedSeconds += DateTime.now().difference(timerStartTime!).inSeconds;
      isTimerRunning = false;
      timerStartTime = null;
      actualMinutes = (accumulatedSeconds / 60).ceil();
      save();
    }
  }

  // Resetear cronómetro
  void resetTimer() {
    isTimerRunning = false;
    timerStartTime = null;
    accumulatedSeconds = 0;
    actualMinutes = 0;
    save();
  }
}

// Matriz de Eisenhower (Cuadrantes de Prioridad)
@HiveType(typeId: 7)
enum TaskPriority {
  @HiveField(0)
  q1, // Importante y Urgente

  @HiveField(1)
  q2, // Importante y No Urgente

  @HiveField(2)
  q3, // No Importante pero Urgente

  @HiveField(3)
  q4, // No Importante ni Urgente
}

extension TaskPriorityExtension on TaskPriority {
  String get label {
    switch (this) {
      case TaskPriority.q1:
        return 'Q1: Importante y Urgente';
      case TaskPriority.q2:
        return 'Q2: Importante, No Urgente';
      case TaskPriority.q3:
        return 'Q3: No Importante, Urgente';
      case TaskPriority.q4:
        return 'Q4: No Importante, No Urgente';
    }
  }

  String get shortLabel {
    switch (this) {
      case TaskPriority.q1:
        return 'Q1';
      case TaskPriority.q2:
        return 'Q2';
      case TaskPriority.q3:
        return 'Q3';
      case TaskPriority.q4:
        return 'Q4';
    }
  }

  String get description {
    switch (this) {
      case TaskPriority.q1:
        return 'Hacer ahora - Crisis y emergencias';
      case TaskPriority.q2:
        return 'Planificar - Desarrollo y objetivos';
      case TaskPriority.q3:
        return 'Delegar - Interrupciones';
      case TaskPriority.q4:
        return 'Eliminar - Distracciones';
    }
  }

  // Colores para cada cuadrante
  int get colorValue {
    switch (this) {
      case TaskPriority.q1:
        return 0xFFFF5252; // Rojo - Urgente e Importante
      case TaskPriority.q2:
        return 0xFF00D9A3; // Verde - Importante
      case TaskPriority.q3:
        return 0xFFC107; // Amarillo - Urgente
      case TaskPriority.q4:
        return 0xFF9E9E9E; // Gris - Baja prioridad
    }
  }
}
