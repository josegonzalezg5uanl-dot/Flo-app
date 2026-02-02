import 'package:hive/hive.dart';
import 'task.dart';

part 'productivity_block.g.dart';

@HiveType(typeId: 0)
class ProductivityBlock extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime date;

  @HiveField(2)
  final TimeBlock timeBlock;

  @HiveField(3)
  final int productivityLevel; // 1-5

  @HiveField(4)
  final FocusState focusState;

  @HiveField(5)
  final EnergyLevel energyLevel;

  @HiveField(6)
  final String mainAchievement;

  @HiveField(7)
  final TaskPriority? quadrant; // Cuadrante Q1, Q2, Q3, Q4

  ProductivityBlock({
    required this.id,
    required this.date,
    required this.timeBlock,
    required this.productivityLevel,
    required this.focusState,
    required this.energyLevel,
    required this.mainAchievement,
    this.quadrant,
  });

  // Para cálculos
  String get dateKey => 
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}

@HiveType(typeId: 1)
enum TimeBlock {
  @HiveField(0)
  morning, // 08:00-12:00

  @HiveField(1)
  afternoon, // 12:00-16:00

  @HiveField(2)
  evening, // 16:00-20:00
}

@HiveType(typeId: 2)
enum FocusState {
  @HiveField(0)
  none, // Ninguna distracción

  @HiveField(1)
  socialMedia, // Redes Sociales

  @HiveField(2)
  interruptions, // Interrupciones

  @HiveField(3)
  fatigue, // Fatiga
}

@HiveType(typeId: 3)
enum EnergyLevel {
  @HiveField(0)
  low, // Baja

  @HiveField(1)
  medium, // Media

  @HiveField(2)
  high, // Alta
}

// Extensiones para obtener información de UI
extension TimeBlockExtension on TimeBlock {
  String get label {
    switch (this) {
      case TimeBlock.morning:
        return '07:00 - 11:00';
      case TimeBlock.afternoon:
        return '11:00 - 15:00';
      case TimeBlock.evening:
        return '15:00 - 19:00';
    }
  }

  String get name {
    switch (this) {
      case TimeBlock.morning:
        return 'Mañana';
      case TimeBlock.afternoon:
        return 'Tarde';
      case TimeBlock.evening:
        return 'Noche';
    }
  }
}

extension FocusStateExtension on FocusState {
  String get label {
    switch (this) {
      case FocusState.none:
        return 'Ninguna';
      case FocusState.socialMedia:
        return 'Redes Sociales';
      case FocusState.interruptions:
        return 'Interrupciones';
      case FocusState.fatigue:
        return 'Fatiga';
    }
  }
}

extension EnergyLevelExtension on EnergyLevel {
  String get label {
    switch (this) {
      case EnergyLevel.low:
        return 'Baja';
      case EnergyLevel.medium:
        return 'Media';
      case EnergyLevel.high:
        return 'Alta';
    }
  }
}
