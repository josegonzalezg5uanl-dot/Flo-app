import 'package:hive_flutter/hive_flutter.dart';
import '../models/pomodoro_session.dart';

class PomodoroService {
  static const String _boxName = 'pomodoro_sessions';
  late Box<PomodoroSession> _box;

  Future<void> init() async {
    // Registrar adaptadores si no están registrados
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(PomodoroSessionAdapter());
    }
    if (!Hive.isAdapterRegistered(5)) {
      Hive.registerAdapter(PomodoroTypeAdapter());
    }
    
    _box = await Hive.openBox<PomodoroSession>(_boxName);
  }

  // Guardar una sesión de pomodoro
  Future<void> saveSession(PomodoroSession session) async {
    await _box.put(session.id, session);
  }

  // Obtener todas las sesiones
  List<PomodoroSession> getAllSessions() {
    return _box.values.toList()
      ..sort((a, b) => b.startTime.compareTo(a.startTime));
  }

  // Obtener sesiones de un día específico
  List<PomodoroSession> getSessionsForDate(DateTime date) {
    final dateKey = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return _box.values
        .where((session) => session.dateKey == dateKey)
        .toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
  }

  // Obtener sesiones de hoy
  List<PomodoroSession> getTodaySessions() {
    return getSessionsForDate(DateTime.now());
  }

  // Obtener sesiones completadas de hoy
  List<PomodoroSession> getTodayCompletedSessions() {
    return getTodaySessions().where((s) => s.completed).toList();
  }

  // Contar pomodoros de trabajo completados hoy
  int getTodayWorkSessionsCount() {
    return getTodaySessions()
        .where((s) => s.completed && s.type == PomodoroType.work)
        .length;
  }

  // Calcular tiempo total de trabajo hoy (en minutos)
  int getTodayTotalWorkTime() {
    return getTodaySessions()
        .where((s) => s.completed && s.type == PomodoroType.work)
        .fold(0, (sum, session) => sum + session.duration);
  }

  // Obtener sesiones de los últimos N días
  List<PomodoroSession> getSessionsForLastNDays(int days) {
    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    return _box.values
        .where((session) => session.startTime.isAfter(cutoffDate))
        .toList()
      ..sort((a, b) => b.startTime.compareTo(a.startTime));
  }

  // Calcular racha de días con al menos un pomodoro completado
  int getCurrentStreak() {
    final sessions = getAllSessions();
    if (sessions.isEmpty) return 0;

    int streak = 0;
    DateTime currentDate = DateTime.now();
    
    while (true) {
      final dateKey = '${currentDate.year}-${currentDate.month.toString().padLeft(2, '0')}-${currentDate.day.toString().padLeft(2, '0')}';
      final hasSessions = sessions.any(
        (s) => s.dateKey == dateKey && s.completed && s.type == PomodoroType.work,
      );
      
      if (!hasSessions) break;
      
      streak++;
      currentDate = currentDate.subtract(const Duration(days: 1));
      
      // Límite de seguridad
      if (streak > 365) break;
    }
    
    return streak;
  }

  // Eliminar una sesión
  Future<void> deleteSession(String id) async {
    await _box.delete(id);
  }

  // Limpiar todas las sesiones
  Future<void> clearAll() async {
    await _box.clear();
  }
}
