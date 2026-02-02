import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/productivity_block.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GoogleSheetsService {
  // URL del Google Apps Script Web App
  // Los usuarios deben reemplazar esto con su propia URL de Apps Script
  String? _webAppUrl;
  DateTime? _lastSyncTime;

  // Configurar la URL del Web App de Google Sheets
  void setWebAppUrl(String url) {
    _webAppUrl = url;
  }

  String? getWebAppUrl() {
    return _webAppUrl;
  }

  DateTime? getLastSyncTime() {
    return _lastSyncTime;
  }

  void _updateLastSyncTime() async {
    _lastSyncTime = DateTime.now();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_sync_time', _lastSyncTime!.toIso8601String());
  }

  Future<void> loadLastSyncTime() async {
    final prefs = await SharedPreferences.getInstance();
    final syncTimeStr = prefs.getString('last_sync_time');
    if (syncTimeStr != null) {
      _lastSyncTime = DateTime.parse(syncTimeStr);
    }
  }

  bool isConfigured() {
    return _webAppUrl != null && _webAppUrl!.isNotEmpty;
  }

  // Enviar un bloque de productividad a Google Sheets
  Future<bool> sendBlockToSheets(ProductivityBlock block) async {
    if (!isConfigured()) {
      return false;
    }

    try {
      final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
      
      final data = {
        'fecha': dateFormat.format(block.date),
        'bloque': block.timeBlock.name,
        'horario': block.timeBlock.label,
        'productividad': block.productivityLevel.toString(),
        'enfoque': block.focusState.label,
        'energia': block.energyLevel.label,
        'logro': block.mainAchievement,
      };

      final response = await http.post(
        Uri.parse(_webAppUrl!),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(data),
      );

      if (response.statusCode == 200) {
        _updateLastSyncTime();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Enviar múltiples bloques a Google Sheets
  Future<int> sendMultipleBlocks(List<ProductivityBlock> blocks) async {
    if (!isConfigured()) {
      return 0;
    }

    int successCount = 0;
    
    for (var block in blocks) {
      final success = await sendBlockToSheets(block);
      if (success) {
        successCount++;
      }
      // Pequeña pausa para no sobrecargar la API
      await Future.delayed(const Duration(milliseconds: 500));
    }

    return successCount;
  }

  // Probar la conexión con Google Sheets
  Future<bool> testConnection() async {
    if (!isConfigured()) {
      return false;
    }

    try {
      final response = await http.get(
        Uri.parse(_webAppUrl!),
      ).timeout(const Duration(seconds: 10));

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
