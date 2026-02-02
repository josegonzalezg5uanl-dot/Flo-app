import 'package:hive_flutter/hive_flutter.dart';
import '../models/productivity_block.dart';
import '../models/task.dart';

class ProductivityService {
  static const String _boxName = 'productivity_blocks';
  late Box<ProductivityBlock> _box;

  Future<void> init() async {
    await Hive.initFlutter();
    
    // Registrar adaptadores
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(ProductivityBlockAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(TimeBlockAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(FocusStateAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(EnergyLevelAdapter());
    }
    if (!Hive.isAdapterRegistered(6)) {
      Hive.registerAdapter(TaskAdapter());
    }
    if (!Hive.isAdapterRegistered(7)) {
      Hive.registerAdapter(TaskPriorityAdapter());
    }
    
    _box = await Hive.openBox<ProductivityBlock>(_boxName);
  }

  // Guardar un bloque de productividad
  Future<void> saveBlock(ProductivityBlock block) async {
    await _box.put(block.id, block);
  }

  // Obtener todos los bloques
  List<ProductivityBlock> getAllBlocks() {
    return _box.values.toList();
  }

  // Obtener bloques de un día específico
  List<ProductivityBlock> getBlocksForDate(DateTime date) {
    final dateKey = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return _box.values
        .where((block) => block.dateKey == dateKey)
        .toList()
      ..sort((a, b) => a.timeBlock.index.compareTo(b.timeBlock.index));
  }

  // Obtener bloques de los últimos N días
  List<ProductivityBlock> getBlocksForLastNDays(int days) {
    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    return _box.values
        .where((block) => block.date.isAfter(cutoffDate))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  // Calcular promedio de productividad de un día
  double getDailyAverage(DateTime date) {
    final blocks = getBlocksForDate(date);
    if (blocks.isEmpty) return 0.0;
    
    final sum = blocks.fold<int>(0, (sum, block) => sum + block.productivityLevel);
    return sum / blocks.length;
  }

  // Obtener el bloque horario más productivo
  TimeBlock? getMostProductiveTimeBlock() {
    final blocks = getAllBlocks();
    if (blocks.isEmpty) return null;

    final Map<TimeBlock, List<int>> productivityByBlock = {
      TimeBlock.morning: [],
      TimeBlock.afternoon: [],
      TimeBlock.evening: [],
    };

    for (var block in blocks) {
      productivityByBlock[block.timeBlock]!.add(block.productivityLevel);
    }

    TimeBlock? mostProductiveBlock;
    double highestAverage = 0.0;

    productivityByBlock.forEach((timeBlock, levels) {
      if (levels.isNotEmpty) {
        final average = levels.reduce((a, b) => a + b) / levels.length;
        if (average > highestAverage) {
          highestAverage = average;
          mostProductiveBlock = timeBlock;
        }
      }
    });

    return mostProductiveBlock;
  }

  // Obtener promedios por bloque horario
  Map<TimeBlock, double> getAveragesByTimeBlock() {
    final blocks = getAllBlocks();
    
    final Map<TimeBlock, List<int>> productivityByBlock = {
      TimeBlock.morning: [],
      TimeBlock.afternoon: [],
      TimeBlock.evening: [],
    };

    for (var block in blocks) {
      productivityByBlock[block.timeBlock]!.add(block.productivityLevel);
    }

    return productivityByBlock.map((timeBlock, levels) {
      if (levels.isEmpty) return MapEntry(timeBlock, 0.0);
      final average = levels.reduce((a, b) => a + b) / levels.length;
      return MapEntry(timeBlock, average);
    });
  }

  // Obtener la distracción más común
  FocusState? getMostCommonDistraction() {
    final blocks = getAllBlocks();
    if (blocks.isEmpty) return null;

    final Map<FocusState, int> distractionCounts = {};
    
    for (var block in blocks) {
      if (block.focusState != FocusState.none) {
        distractionCounts[block.focusState] = 
            (distractionCounts[block.focusState] ?? 0) + 1;
      }
    }

    if (distractionCounts.isEmpty) return null;

    return distractionCounts.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;
  }

  // Verificar si ya existe un bloque para la fecha y hora específicas
  bool blockExists(DateTime date, TimeBlock timeBlock) {
    final dateKey = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return _box.values.any(
      (block) => block.dateKey == dateKey && block.timeBlock == timeBlock,
    );
  }

  // Eliminar un bloque
  Future<void> deleteBlock(String id) async {
    await _box.delete(id);
  }

  // Limpiar todos los datos (para desarrollo/testing)
  Future<void> clearAll() async {
    await _box.clear();
  }
}
