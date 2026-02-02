import 'package:hive_flutter/hive_flutter.dart';

class BlockConfigService {
  static const String _boxName = 'block_config';
  late Box _box;

  // Bloques por defecto
  static const List<Map<String, String>> defaultBlocks = [
    {'name': 'Mañana', 'start': '07:00', 'end': '11:00'},
    {'name': 'Tarde', 'start': '11:00', 'end': '15:00'},
    {'name': 'Noche', 'start': '15:00', 'end': '19:00'},
  ];

  Future<void> init() async {
    _box = await Hive.openBox(_boxName);
    
    // Si no hay bloques configurados, usar los por defecto
    if (_box.get('blocks') == null) {
      await _box.put('blocks', defaultBlocks);
    }
  }

  // Obtener bloques configurados
  List<Map<String, String>> getBlocks() {
    final blocks = _box.get('blocks');
    if (blocks == null) {
      return List<Map<String, String>>.from(defaultBlocks);
    }
    return List<Map<String, String>>.from(
      (blocks as List).map((block) => Map<String, String>.from(block)),
    );
  }

  // Guardar bloques
  Future<void> saveBlocks(List<Map<String, String>> blocks) async {
    await _box.put('blocks', blocks);
  }

  // Actualizar un bloque específico
  Future<void> updateBlock(int index, Map<String, String> block) async {
    final blocks = getBlocks();
    if (index >= 0 && index < blocks.length) {
      blocks[index] = block;
      await saveBlocks(blocks);
    }
  }

  // Agregar un bloque
  Future<void> addBlock(Map<String, String> block) async {
    final blocks = getBlocks();
    blocks.add(block);
    await saveBlocks(blocks);
  }

  // Eliminar un bloque
  Future<void> deleteBlock(int index) async {
    final blocks = getBlocks();
    if (index >= 0 && index < blocks.length && blocks.length > 1) {
      blocks.removeAt(index);
      await saveBlocks(blocks);
    }
  }

  // Resetear a bloques por defecto
  Future<void> resetToDefault() async {
    await saveBlocks(List<Map<String, String>>.from(defaultBlocks));
  }

  // Obtener nombre del bloque por horario
  String getBlockName(String startTime, String endTime) {
    final blocks = getBlocks();
    for (final block in blocks) {
      if (block['start'] == startTime && block['end'] == endTime) {
        return block['name'] ?? 'Bloque';
      }
    }
    return 'Bloque Personalizado';
  }

  // Validar que no haya solapamiento de horarios
  bool validateBlocks(List<Map<String, String>> blocks) {
    for (int i = 0; i < blocks.length; i++) {
      final block1Start = _parseTime(blocks[i]['start']!);
      final block1End = _parseTime(blocks[i]['end']!);
      
      for (int j = i + 1; j < blocks.length; j++) {
        final block2Start = _parseTime(blocks[j]['start']!);
        final block2End = _parseTime(blocks[j]['end']!);
        
        // Verificar solapamiento
        if ((block1Start < block2End && block1End > block2Start) ||
            (block2Start < block1End && block2End > block1Start)) {
          return false;
        }
      }
    }
    return true;
  }

  // Convertir string de hora a minutos desde medianoche
  int _parseTime(String time) {
    final parts = time.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }
}
