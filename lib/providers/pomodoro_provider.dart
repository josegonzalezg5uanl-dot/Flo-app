import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/pomodoro_session.dart';
import '../models/task.dart';
import '../services/pomodoro_service.dart';

class PomodoroProvider extends ChangeNotifier {
  final PomodoroService _service;

  // Estado del timer
  Timer? _timer;
  int _remainingSeconds = 0;
  int _initialSeconds = 1500; // Duración inicial por defecto: 25 minutos
  bool _isRunning = false;
  PomodoroType _currentType = PomodoroType.work;
  int _workSessionsCount = 0;
  TaskPriority _selectedPriority = TaskPriority.q2; // Prioridad por defecto (Q2 - Importante y No Urgente)

  // Sesiones
  List<PomodoroSession> _allSessions = [];
  List<PomodoroSession> _todaySessions = [];
  DateTime? _startTime; // Tiempo de inicio de la sesión actual

  PomodoroProvider(this._service);

  // Getters
  bool get isRunning => _isRunning;
  int get remainingSeconds => _remainingSeconds;
  int get initialSeconds => _initialSeconds;
  PomodoroType get currentType => _currentType;
  int get workSessionsCount => _workSessionsCount;
  List<PomodoroSession> get allSessions => _allSessions;
  List<PomodoroSession> get todaySessions => _todaySessions;
  int get currentStreak => _service.getCurrentStreak();
  TaskPriority get selectedPriority => _selectedPriority;
  
  String get formattedTime {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String get formattedInitialTime {
    final minutes = _initialSeconds ~/ 60;
    final seconds = _initialSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  double get progress {
    if (_initialSeconds == 0) return 0;
    return (_remainingSeconds / _initialSeconds).clamp(0.0, 1.0);
  }

  // Inicializar
  Future<void> init() async {
    await _service.init();
    await loadSessions();
    _remainingSeconds = _initialSeconds;
  }

  // Cargar sesiones
  Future<void> loadSessions() async {
    _allSessions = _service.getAllSessions();
    _todaySessions = _service.getTodaySessions();
    _workSessionsCount = _service.getTodayWorkSessionsCount();
    notifyListeners();
  }

  // Configurar duración personalizada (en minutos)
  void setDuration(int minutes) {
    if (_isRunning) return; // No cambiar duración mientras corre
    _initialSeconds = minutes * 60;
    _remainingSeconds = _initialSeconds;
    notifyListeners();
  }

  // Configurar duración personalizada (en segundos)
  void setDurationInSeconds(int seconds) {
    if (_isRunning) return;
    _initialSeconds = seconds;
    _remainingSeconds = _initialSeconds;
    notifyListeners();
  }

  // Iniciar timer
  void start() {
    if (_isRunning) return;

    _isRunning = true;
    _startTime = DateTime.now().subtract(Duration(seconds: _initialSeconds - _remainingSeconds));
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        _remainingSeconds--;
        notifyListeners();
      } else {
        _onTimerComplete();
      }
    });
    notifyListeners();
  }

  // Pausar timer
  void pause() {
    if (!_isRunning) return;

    _timer?.cancel();
    _isRunning = false;
    notifyListeners();
  }

  // Resetear timer
  void reset() {
    _timer?.cancel();
    _isRunning = false;
    _remainingSeconds = _initialSeconds;
    _startTime = null;
    notifyListeners();
  }

  // Cambiar tipo de sesión (mantenido para compatibilidad)
  void changeType(PomodoroType type) {
    if (_isRunning) return;

    _currentType = type;
    _initialSeconds = type.defaultDuration * 60;
    _remainingSeconds = _initialSeconds;
    notifyListeners();
  }

  // Establecer prioridad
  void setPriority(TaskPriority priority) {
    if (_isRunning) return; // No cambiar prioridad mientras corre el timer
    _selectedPriority = priority;
    notifyListeners();
  }

  // Cuando el timer se completa
  void _onTimerComplete() async {
    _timer?.cancel();
    _isRunning = false;

    // Calcular duración real en minutos
    final durationMinutes = (_initialSeconds / 60).ceil();

    // Guardar sesión completada
    final session = PomodoroSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      startTime: _startTime ?? DateTime.now().subtract(Duration(seconds: _initialSeconds)),
      endTime: DateTime.now(),
      duration: durationMinutes,
      type: _currentType,
      completed: true,
      taskPriority: _currentType == PomodoroType.work ? _selectedPriority : null,
    );

    await _service.saveSession(session);
    await loadSessions();

    // Reset para nueva sesión
    _remainingSeconds = _initialSeconds;
    _startTime = null;
    notifyListeners();
  }

  // Guardar sesión manual (cuando se pausa/detiene)
  Future<void> saveCurrentSession({bool completed = false}) async {
    if (_startTime == null) return;

    final elapsedSeconds = _initialSeconds - _remainingSeconds;
    final elapsedMinutes = (elapsedSeconds / 60).ceil();

    if (elapsedMinutes < 1) return; // No guardar si es menos de 1 minuto

    final session = PomodoroSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      startTime: _startTime!,
      endTime: DateTime.now(),
      duration: elapsedMinutes,
      type: _currentType,
      completed: completed,
      taskPriority: _currentType == PomodoroType.work ? _selectedPriority : null,
    );

    await _service.saveSession(session);
    await loadSessions();
    
    // Reset timer
    _remainingSeconds = _initialSeconds;
    _startTime = null;
    _isRunning = false;
    _timer?.cancel();
    notifyListeners();
  }

  // Obtener estadísticas de hoy
  Map<String, dynamic> getTodayStats() {
    final workSessions = _todaySessions
        .where((s) => s.completed && s.type == PomodoroType.work)
        .length;
    
    final totalWorkTime = _todaySessions
        .where((s) => s.completed && s.type == PomodoroType.work)
        .fold(0, (sum, s) => sum + s.duration);

    return {
      'workSessions': workSessions,
      'totalWorkTime': totalWorkTime,
      'streak': currentStreak,
    };
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
