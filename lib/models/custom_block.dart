import 'package:hive/hive.dart';

part 'custom_block.g.dart';

@HiveType(typeId: 8)
class CustomBlock extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  DateTime startTime; // Hora de inicio

  @HiveField(3)
  DateTime endTime; // Hora de fin

  @HiveField(4)
  List<String> taskIds; // IDs de tareas asignadas

  @HiveField(5)
  bool isRecurring; // Si se repite diariamente

  @HiveField(6)
  DateTime createdAt;

  @HiveField(7)
  int? productivityLevel; // 1-5 (evaluación opcional)

  @HiveField(8)
  String? notes; // Notas adicionales

  CustomBlock({
    required this.id,
    required this.name,
    required this.startTime,
    required this.endTime,
    this.taskIds = const [],
    this.isRecurring = false,
    required this.createdAt,
    this.productivityLevel,
    this.notes,
  });

  // Duración del bloque en minutos
  int get durationMinutes {
    return endTime.difference(startTime).inMinutes;
  }

  // Formato de hora
  String get timeRange {
    final startHour = startTime.hour.toString().padLeft(2, '0');
    final startMinute = startTime.minute.toString().padLeft(2, '0');
    final endHour = endTime.hour.toString().padLeft(2, '0');
    final endMinute = endTime.minute.toString().padLeft(2, '0');
    return '$startHour:$startMinute - $endHour:$endMinute';
  }

  String get dateKey =>
      '${startTime.year}-${startTime.month.toString().padLeft(2, '0')}-${startTime.day.toString().padLeft(2, '0')}';

  // Verificar si el bloque está activo ahora
  bool get isActiveNow {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day, startTime.hour, startTime.minute);
    final todayEnd = DateTime(now.year, now.month, now.day, endTime.hour, endTime.minute);
    return now.isAfter(todayStart) && now.isBefore(todayEnd);
  }
}
