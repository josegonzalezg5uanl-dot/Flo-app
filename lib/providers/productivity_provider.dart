import 'package:flutter/foundation.dart';
import '../models/productivity_block.dart';
import '../services/productivity_service.dart';

class ProductivityProvider extends ChangeNotifier {
  final ProductivityService _service;
  
  List<ProductivityBlock> _allBlocks = [];
  List<ProductivityBlock> _todayBlocks = [];
  List<ProductivityBlock> _last7DaysBlocks = [];
  
  bool _isLoading = false;
  String? _error;

  ProductivityProvider(this._service);

  // Getters
  List<ProductivityBlock> get allBlocks => _allBlocks;
  List<ProductivityBlock> get todayBlocks => _todayBlocks;
  List<ProductivityBlock> get last7DaysBlocks => _last7DaysBlocks;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Inicializar y cargar datos
  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _service.init();
      await loadData();
      _error = null;
    } catch (e) {
      _error = 'Error al inicializar: $e';
      if (kDebugMode) {
        debugPrint(_error);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Cargar todos los datos
  Future<void> loadData() async {
    _allBlocks = _service.getAllBlocks();
    _todayBlocks = _service.getBlocksForDate(DateTime.now());
    _last7DaysBlocks = _service.getBlocksForLastNDays(7);
    notifyListeners();
  }

  // Guardar un bloque de productividad
  Future<bool> saveBlock(ProductivityBlock block) async {
    try {
      await _service.saveBlock(block);
      await loadData();
      _error = null;
      return true;
    } catch (e) {
      _error = 'Error al guardar: $e';
      if (kDebugMode) {
        debugPrint(_error);
      }
      notifyListeners();
      return false;
    }
  }

  // Eliminar un bloque
  Future<bool> deleteBlock(String id) async {
    try {
      await _service.deleteBlock(id);
      await loadData();
      _error = null;
      return true;
    } catch (e) {
      _error = 'Error al eliminar: $e';
      if (kDebugMode) {
        debugPrint(_error);
      }
      notifyListeners();
      return false;
    }
  }

  // Calcular promedio de productividad del día
  double getTodayAverage() {
    return _service.getDailyAverage(DateTime.now());
  }

  // Obtener promedio de un día específico
  double getDailyAverage(DateTime date) {
    return _service.getDailyAverage(date);
  }

  // Obtener el bloque horario más productivo
  TimeBlock? getMostProductiveTimeBlock() {
    return _service.getMostProductiveTimeBlock();
  }

  // Obtener promedios por bloque horario
  Map<TimeBlock, double> getAveragesByTimeBlock() {
    return _service.getAveragesByTimeBlock();
  }

  // Obtener la distracción más común
  FocusState? getMostCommonDistraction() {
    return _service.getMostCommonDistraction();
  }

  // Verificar si existe un bloque
  bool blockExists(DateTime date, TimeBlock timeBlock) {
    return _service.blockExists(date, timeBlock);
  }

  // Obtener bloques de un día específico
  List<ProductivityBlock> getBlocksForDate(DateTime date) {
    return _service.getBlocksForDate(date);
  }

  // Limpiar todos los datos
  Future<void> clearAllData() async {
    try {
      await _service.clearAll();
      await loadData();
      _error = null;
    } catch (e) {
      _error = 'Error al limpiar datos: $e';
      if (kDebugMode) {
        debugPrint(_error);
      }
      notifyListeners();
    }
  }
}
