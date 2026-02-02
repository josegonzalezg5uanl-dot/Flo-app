import 'package:flutter/foundation.dart';
import '../services/block_config_service.dart';

class BlockConfigProvider extends ChangeNotifier {
  final BlockConfigService _service;

  List<Map<String, String>> _blocks = [];

  BlockConfigProvider(this._service);

  List<Map<String, String>> get blocks => _blocks;

  // Inicializar
  Future<void> init() async {
    await _service.init();
    _blocks = _service.getBlocks();
    notifyListeners();
  }

  // Recargar bloques
  void loadBlocks() {
    _blocks = _service.getBlocks();
    notifyListeners();
  }

  // Guardar bloques
  Future<void> saveBlocks(List<Map<String, String>> blocks) async {
    if (_service.validateBlocks(blocks)) {
      await _service.saveBlocks(blocks);
      _blocks = blocks;
      notifyListeners();
      return;
    }
    throw Exception('Los bloques se solapan. Por favor, verifica los horarios.');
  }

  // Actualizar un bloque
  Future<void> updateBlock(int index, Map<String, String> block) async {
    final updatedBlocks = List<Map<String, String>>.from(_blocks);
    updatedBlocks[index] = block;
    
    if (_service.validateBlocks(updatedBlocks)) {
      await _service.updateBlock(index, block);
      _blocks = updatedBlocks;
      notifyListeners();
      return;
    }
    throw Exception('El bloque se solapa con otro. Por favor, verifica los horarios.');
  }

  // Agregar un bloque
  Future<void> addBlock(Map<String, String> block) async {
    final updatedBlocks = List<Map<String, String>>.from(_blocks)..add(block);
    
    if (_service.validateBlocks(updatedBlocks)) {
      await _service.addBlock(block);
      _blocks = updatedBlocks;
      notifyListeners();
      return;
    }
    throw Exception('El bloque se solapa con otro. Por favor, verifica los horarios.');
  }

  // Eliminar un bloque
  Future<void> deleteBlock(int index) async {
    if (_blocks.length <= 1) {
      throw Exception('Debe haber al menos un bloque configurado.');
    }
    
    await _service.deleteBlock(index);
    _blocks = _service.getBlocks();
    notifyListeners();
  }

  // Resetear a bloques por defecto
  Future<void> resetToDefault() async {
    await _service.resetToDefault();
    _blocks = _service.getBlocks();
    notifyListeners();
  }

  // Obtener nombre del bloque por horario
  String getBlockName(String startTime, String endTime) {
    return _service.getBlockName(startTime, endTime);
  }
}
