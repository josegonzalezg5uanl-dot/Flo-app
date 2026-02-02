import 'package:flutter/foundation.dart';
import '../models/productivity_block.dart';
import '../services/productivity_service.dart';
import '../services/google_sheets_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProductivityProvider extends ChangeNotifier {
  final ProductivityService _service;
  final GoogleSheetsService _sheetsService = GoogleSheetsService();
  
  List<ProductivityBlock> _allBlocks = [];
  List<ProductivityBlock> _todayBlocks = [];
  List<ProductivityBlock> _last7DaysBlocks = [];
  
  bool _isLoading = false;
  String? _error;
  bool _autoSyncEnabled = false;

  ProductivityProvider(this._service);

  // Getters
  List<ProductivityBlock> get allBlocks => _allBlocks;
  List<ProductivityBlock> get todayBlocks => _todayBlocks;
  List<ProductivityBlock> get last7DaysBlocks => _last7DaysBlocks;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get autoSyncEnabled => _autoSyncEnabled;
  bool get isSheetsConfigured => _sheetsService.isConfigured();
  String? get sheetsUrl => _sheetsService.getWebAppUrl();
  DateTime? get lastSyncTime => _sheetsService.getLastSyncTime();

  // Inicializar y cargar datos
  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _service.init();
      await _loadSheetsConfig();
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

  // Cargar configuración de Google Sheets
  Future<void> _loadSheetsConfig() async {
    final prefs = await SharedPreferences.getInstance();
    final url = prefs.getString('sheets_url');
    _autoSyncEnabled = prefs.getBool('auto_sync') ?? false;
    
    if (url != null && url.isNotEmpty) {
      _sheetsService.setWebAppUrl(url);
    }
  }

  // Configurar URL de Google Sheets
  Future<void> configureSheetsUrl(String? url) async {
    final prefs = await SharedPreferences.getInstance();
    if (url == null || url.isEmpty) {
      await prefs.remove('sheets_url');
      _sheetsService.setWebAppUrl('');
    } else {
      await prefs.setString('sheets_url', url);
      _sheetsService.setWebAppUrl(url);
    }
    notifyListeners();
  }

  // Sincronizar manualmente
  Future<void> syncToSheets() async {
    if (!_sheetsService.isConfigured()) {
      throw Exception('Google Sheets no está configurado');
    }
    
    try {
      // Enviar todos los bloques
      for (var block in _allBlocks) {
        await _sheetsService.sendBlockToSheets(block);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error al sincronizar: $e');
      }
      rethrow;
    }
  }

  // Habilitar/deshabilitar sincronización automática
  Future<void> setAutoSync(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('auto_sync', enabled);
    _autoSyncEnabled = enabled;
    notifyListeners();
  }

  // Probar conexión con Google Sheets
  Future<bool> testSheetsConnection() async {
    return await _sheetsService.testConnection();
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
      
      // Si la sincronización automática está habilitada, enviar a Sheets
      if (_autoSyncEnabled && _sheetsService.isConfigured()) {
        await _sheetsService.sendBlockToSheets(block);
      }
      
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

  // Sincronizar todos los bloques con Google Sheets
  Future<int> syncAllBlocksToSheets() async {
    if (!_sheetsService.isConfigured()) {
      return 0;
    }

    return await _sheetsService.sendMultipleBlocks(_allBlocks);
  }

  // Sincronizar solo bloques no sincronizados
  Future<int> syncUnsyncedBlocks() async {
    if (!_sheetsService.isConfigured()) {
      return 0;
    }

    // Por simplicidad, sincronizamos todos los bloques
    // En una implementación más avanzada, se podría llevar registro de cuáles ya se sincronizaron
    return await _sheetsService.sendMultipleBlocks(_allBlocks);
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
