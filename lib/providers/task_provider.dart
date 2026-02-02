import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../services/task_service.dart';

class TaskProvider extends ChangeNotifier {
  final TaskService _service;

  List<Task> _allTasks = [];
  List<Task> _pendingTasks = [];
  List<Task> _completedTasks = [];
  TaskPriority? _filterPriority;
  bool _showCompleted = false;
  Timer? _timerUpdateTimer;

  TaskProvider(this._service) {
    // Actualizar UI cada segundo para mostrar cronómetros activos
    _timerUpdateTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_allTasks.any((task) => task.isTimerRunning)) {
        notifyListeners();
      }
    });
  }

  // Getters
  List<Task> get allTasks => _allTasks;
  List<Task> get pendingTasks => _pendingTasks;
  List<Task> get completedTasks => _completedTasks;
  TaskPriority? get filterPriority => _filterPriority;
  bool get showCompleted => _showCompleted;

  List<Task> get displayedTasks {
    List<Task> tasks = _showCompleted ? _completedTasks : _pendingTasks;
    
    if (_filterPriority != null) {
      tasks = tasks.where((task) => task.priority == _filterPriority).toList();
    }
    
    return tasks;
  }

  Map<String, dynamic> get stats => _service.getStats();

  // Tareas con cronómetro activo
  List<Task> get tasksWithActiveTimer {
    return _allTasks.where((task) => task.isTimerRunning).toList();
  }

  // Inicializar
  Future<void> init() async {
    await _service.init();
    await loadTasks();
  }

  // Cargar tareas
  Future<void> loadTasks() async {
    _allTasks = _service.getAllTasks();
    _pendingTasks = _service.getPendingTasks();
    _completedTasks = _service.getCompletedTasks();
    notifyListeners();
  }

  // Crear tarea
  Future<void> createTask({
    required String title,
    String description = '',
    required TaskPriority priority,
    int? estimatedMinutes,
    String? parentTaskId,
    List<String>? recommendedTools,
    String? difficultyLevel,
  }) async {
    final task = Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      description: description,
      priority: priority,
      createdAt: DateTime.now(),
      estimatedMinutes: estimatedMinutes,
      parentTaskId: parentTaskId,
      recommendedTools: recommendedTools,
      predictedMinutes: estimatedMinutes,
      difficultyLevel: difficultyLevel,
    );

    await _service.saveTask(task);
    
    // Si es subtarea, agregar al padre
    if (parentTaskId != null) {
      final parent = getTaskById(parentTaskId);
      if (parent != null) {
        parent.subtaskIds.add(task.id);
        await _service.updateTask(parent);
      }
    }
    
    await loadTasks();
  }

  // Actualizar tarea
  Future<void> updateTask(Task task) async {
    await _service.updateTask(task);
    await loadTasks();
  }

  // Toggle completado
  Future<void> toggleTaskCompletion(String taskId) async {
    final task = getTaskById(taskId);
    if (task != null) {
      // Pausar cronómetro si está corriendo
      if (task.isTimerRunning) {
        task.pauseTimer();
      }
      
      await _service.toggleTaskCompletion(taskId);
      await loadTasks();
    }
  }

  // Eliminar tarea
  Future<void> deleteTask(String taskId) async {
    final task = getTaskById(taskId);
    if (task != null) {
      // Eliminar subtareas primero
      for (var subtaskId in task.subtaskIds) {
        await _service.deleteTask(subtaskId);
      }
      
      // Si es subtarea, remover del padre
      if (task.parentTaskId != null) {
        final parent = getTaskById(task.parentTaskId!);
        if (parent != null) {
          parent.subtaskIds.remove(taskId);
          await _service.updateTask(parent);
        }
      }
    }
    
    await _service.deleteTask(taskId);
    await loadTasks();
  }

  // Eliminar tareas completadas
  Future<void> deleteCompletedTasks() async {
    await _service.deleteCompletedTasks();
    await loadTasks();
  }

  // Cambiar filtro de prioridad
  void setFilterPriority(TaskPriority? priority) {
    _filterPriority = priority;
    notifyListeners();
  }

  // Toggle mostrar completadas
  void toggleShowCompleted() {
    _showCompleted = !_showCompleted;
    notifyListeners();
  }

  // Obtener tareas por prioridad
  List<Task> getTasksByPriority(TaskPriority priority) {
    return _pendingTasks.where((task) => task.priority == priority).toList();
  }

  // Obtener tarea por ID
  Task? getTaskById(String id) {
    return _service.getTaskById(id);
  }

  // ============ CRONÓMETRO FUNCTIONS ============
  
  // Iniciar cronómetro de una tarea
  void startTaskTimer(String taskId) {
    final task = getTaskById(taskId);
    if (task != null && !task.isCompleted) {
      task.startTimer();
      notifyListeners();
    }
  }

  // Pausar cronómetro de una tarea
  void pauseTaskTimer(String taskId) {
    final task = getTaskById(taskId);
    if (task != null) {
      task.pauseTimer();
      notifyListeners();
    }
  }

  // Resetear cronómetro de una tarea
  void resetTaskTimer(String taskId) {
    final task = getTaskById(taskId);
    if (task != null) {
      task.resetTimer();
      notifyListeners();
    }
  }

  // ============ SUBTAREAS FUNCTIONS ============
  
  // Obtener subtareas de una tarea
  List<Task> getSubtasks(String parentTaskId) {
    final parent = getTaskById(parentTaskId);
    if (parent == null) return [];
    
    return parent.subtaskIds
        .map((id) => getTaskById(id))
        .where((task) => task != null)
        .cast<Task>()
        .toList();
  }

  // Crear subtareas automáticamente usando IA (simulación)
  Future<void> generateSubtasks(String parentTaskId) async {
    final parent = getTaskById(parentTaskId);
    if (parent == null) return;

    // Simulación de división inteligente de tareas
    final subtasks = _generateSmartSubtasks(parent);
    
    for (var subtaskTitle in subtasks) {
      await createTask(
        title: subtaskTitle,
        description: 'Subtarea de: ${parent.title}',
        priority: parent.priority,
        parentTaskId: parentTaskId,
      );
    }
  }

  // NUEVO: Crear subtareas con contexto del usuario
  Future<void> generateSubtasksWithContext(
    String parentTaskId,
    Map<String, dynamic> context,
  ) async {
    final parent = getTaskById(parentTaskId);
    if (parent == null) return;

    // Generar subtareas basadas en el contexto proporcionado
    final subtasks = _generateContextualSubtasks(parent, context);
    
    for (var subtaskTitle in subtasks) {
      await createTask(
        title: subtaskTitle,
        description: 'Subtarea de: ${parent.title}',
        priority: parent.priority,
        parentTaskId: parentTaskId,
      );
    }
  }

  // Lógica de división inteligente CON CONTEXTO
  List<String> _generateContextualSubtasks(Task parent, Map<String, dynamic> context) {
    final taskType = context['taskType'] as String?;
    final complexity = context['complexity'] as int;
    final preferredSteps = context['preferredSteps'] as int;
    final skills = context['skills'] as List;
    final resources = context['resources'] as List;
    final dependencies = context['dependencies'] as String;
    final hasDeadline = context['hasDeadline'] as bool;

    List<String> steps = [];

    // Generar pasos basados en el tipo de tarea
    switch (taskType) {
      case 'project':
        steps = _generateProjectSteps(complexity, skills, resources);
        break;
      case 'study':
        steps = _generateStudySteps(complexity, skills);
        break;
      case 'writing':
        steps = _generateWritingSteps(complexity);
        break;
      case 'creative':
        steps = _generateCreativeSteps(complexity);
        break;
      case 'technical':
        steps = _generateTechnicalSteps(complexity, skills);
        break;
      case 'analysis':
        steps = _generateAnalysisSteps(complexity);
        break;
      case 'meeting':
        steps = _generateMeetingSteps(complexity);
        break;
      default:
        steps = _generateGenericSteps(complexity);
    }

    // Agregar pasos adicionales basados en dependencias
    if (dependencies.isNotEmpty) {
      steps.insert(0, '✓ Verificar requisitos previos: $dependencies');
    }

    // Agregar paso de deadline si aplica
    if (hasDeadline) {
      steps.add('⏰ Revisión final antes de la fecha límite');
    }

    // Ajustar cantidad de pasos al preferido
    steps = _adjustStepsCount(steps, preferredSteps);

    // Numerar los pasos
    return steps.asMap().entries.map((entry) {
      return '${entry.key + 1}. ${entry.value}';
    }).toList();
  }

  List<String> _generateProjectSteps(int complexity, List skills, List resources) {
    List<String> steps = ['Definir objetivos y alcance del proyecto'];

    if (skills.contains('Investigación')) {
      steps.add('Investigar y recopilar información relevante');
    }

    if (skills.contains('Diseño')) {
      steps.add('Diseñar la estructura y arquitectura');
    }

    steps.add('Planificar timeline y recursos necesarios');

    if (resources.contains('Colaboración')) {
      steps.add('Coordinar con equipo y asignar tareas');
    }

    steps.add('Implementar/Desarrollar la solución');

    if (complexity >= 4) {
      steps.add('Realizar pruebas intermedias');
    }

    steps.add('Probar y validar resultados');
    steps.add('Documentar el proceso');
    
    if (resources.contains('Aprobaciones')) {
      steps.add('Obtener aprobaciones necesarias');
    }

    steps.add('Entrega final y cierre');

    return steps;
  }

  List<String> _generateStudySteps(int complexity, List skills) {
    List<String> steps = ['Revisar el material y contenido general'];

    if (skills.contains('Organización')) {
      steps.add('Organizar y estructurar el temario');
    }

    steps.add('Leer y tomar notas detalladas');

    if (complexity >= 3) {
      steps.add('Crear resúmenes y mapas conceptuales');
    }

    if (skills.contains('Análisis')) {
      steps.add('Analizar conceptos complejos');
    }

    steps.add('Practicar con ejercicios');
    steps.add('Repasar puntos difíciles');
    
    if (complexity >= 4) {
      steps.add('Estudiar con técnicas activas (flashcards, etc)');
    }

    steps.add('Autoevaluación y examen de práctica');

    return steps;
  }

  List<String> _generateWritingSteps(int complexity) {
    List<String> steps = [
      'Definir tema y objetivo del escrito',
      'Investigar fuentes y referencias',
      'Crear esquema y estructura',
    ];

    if (complexity >= 4) {
      steps.add('Outline detallado por secciones');
    }

    steps.addAll([
      'Escribir primer borrador',
      'Revisar contenido y estructura',
      'Editar gramática y estilo',
    ]);

    if (complexity >= 3) {
      steps.add('Obtener feedback de terceros');
    }

    steps.add('Versión final con formato');

    return steps;
  }

  List<String> _generateCreativeSteps(int complexity) {
    return [
      'Brainstorming e inspiración',
      'Investigar referencias y tendencias',
      'Crear bocetos o prototipos iniciales',
      'Desarrollar el concepto principal',
      if (complexity >= 4) 'Iteraciones y refinamiento',
      'Producción/Ejecución final',
      'Revisión crítica',
      'Ajustes finales y detalles',
    ];
  }

  List<String> _generateTechnicalSteps(int complexity, List skills) {
    List<String> steps = ['Análisis de requisitos técnicos'];

    if (skills.contains('Investigación')) {
      steps.add('Investigar tecnologías y herramientas');
    }

    steps.addAll([
      'Diseño de la arquitectura técnica',
      'Configurar entorno de desarrollo',
    ]);

    if (complexity >= 4) {
      steps.add('Implementación por módulos');
    } else {
      steps.add('Implementación de la solución');
    }

    steps.addAll([
      'Pruebas unitarias y de integración',
      'Debugging y optimización',
      'Documentación técnica',
    ]);

    if (complexity >= 4) {
      steps.add('Despliegue y configuración');
    }

    return steps;
  }

  List<String> _generateAnalysisSteps(int complexity) {
    return [
      'Definir objetivos del análisis',
      'Recopilar datos e información',
      'Limpiar y organizar datos',
      if (complexity >= 3) 'Análisis exploratorio de datos',
      'Aplicar métodos de análisis',
      if (complexity >= 4) 'Validar resultados con múltiples enfoques',
      'Interpretar hallazgos',
      'Crear visualizaciones',
      'Documentar conclusiones y recomendaciones',
    ];
  }

  List<String> _generateMeetingSteps(int complexity) {
    return [
      'Definir objetivos de la reunión/evento',
      'Crear agenda detallada',
      'Preparar materiales y presentaciones',
      if (complexity >= 3) 'Coordinar con participantes',
      'Ensayar si es necesario',
      if (complexity >= 4) 'Preparar plan B y contingencias',
      'Verificar logística (lugar, tech, etc)',
      'Ejecutar reunión/evento',
      'Recopilar feedback y seguimiento',
    ];
  }

  List<String> _generateGenericSteps(int complexity) {
    return [
      'Entender y definir claramente la tarea',
      'Investigar y recopilar información',
      'Planificar enfoque y estrategia',
      'Ejecutar la tarea principal',
      if (complexity >= 3) 'Revisión intermedia',
      'Refinamiento y ajustes',
      'Revisión final',
      if (complexity >= 4) 'Validación de calidad',
      'Completar y entregar',
    ];
  }

  List<String> _adjustStepsCount(List<String> steps, int targetCount) {
    if (steps.length == targetCount) return steps;

    if (steps.length > targetCount) {
      // Reducir pasos: mantener los más importantes
      // Mantener primero y último, luego distribuir el resto
      List<String> adjusted = [steps.first];
      
      int toKeep = targetCount - 2; // -2 porque ya tenemos primero y último
      double step = (steps.length - 2) / toKeep;
      
      for (int i = 0; i < toKeep; i++) {
        int index = 1 + (i * step).round();
        if (index < steps.length - 1) {
          adjusted.add(steps[index]);
        }
      }
      
      adjusted.add(steps.last);
      return adjusted;
    } else {
      // Agregar pasos genéricos
      List<String> adjusted = List.from(steps);
      while (adjusted.length < targetCount) {
        int insertIndex = (adjusted.length / 2).floor();
        adjusted.insert(insertIndex, 'Revisión y validación intermedia');
      }
      return adjusted;
    }
  }

  // Lógica de división inteligente de tareas
  List<String> _generateSmartSubtasks(Task parent) {
    final title = parent.title.toLowerCase();
    
    // Reglas basadas en palabras clave
    if (title.contains('proyecto') || title.contains('desarrollar') || title.contains('crear')) {
      return [
        '1. Planificación y diseño inicial',
        '2. Investigación y recopilación de recursos',
        '3. Desarrollo/Implementación principal',
        '4. Pruebas y correcciones',
        '5. Revisión final y entrega',
      ];
    }
    
    if (title.contains('estudiar') || title.contains('aprender') || title.contains('curso')) {
      return [
        '1. Revisar material del tema',
        '2. Tomar notas importantes',
        '3. Hacer ejercicios prácticos',
        '4. Repasar conceptos clave',
        '5. Autoevaluación',
      ];
    }
    
    if (title.contains('escribir') || title.contains('redactar') || title.contains('informe')) {
      return [
        '1. Esquema y estructura',
        '2. Investigación de fuentes',
        '3. Primer borrador',
        '4. Revisión y edición',
        '5. Formato final',
      ];
    }
    
    if (title.contains('reunión') || title.contains('presentación')) {
      return [
        '1. Preparar agenda/guión',
        '2. Crear material de apoyo',
        '3. Ensayar presentación',
        '4. Verificar logística',
      ];
    }
    
    // División genérica por tiempo estimado
    if (parent.estimatedMinutes != null && parent.estimatedMinutes! > 60) {
      final parts = (parent.estimatedMinutes! / 30).ceil();
      return List.generate(
        parts,
        (i) => '${i + 1}. Bloque de trabajo (${(i * 30)}-${((i + 1) * 30).clamp(0, parent.estimatedMinutes!)} min)',
      );
    }
    
    // División básica por defecto
    return [
      '1. Inicio y preparación',
      '2. Desarrollo principal',
      '3. Finalización y revisión',
    ];
  }

  // Actualizar progreso de tarea
  Future<void> updateTaskProgress(String taskId, int percentage) async {
    final task = getTaskById(taskId);
    if (task != null) {
      task.progressPercentage = percentage.clamp(0, 100);
      await _service.updateTask(task);
      notifyListeners();
    }
  }

  // Calcular progreso automático basado en subtareas
  int calculateAutoProgress(String taskId) {
    final subtasks = getSubtasks(taskId);
    if (subtasks.isEmpty) return 0;
    
    final completed = subtasks.where((t) => t.isCompleted).length;
    return ((completed / subtasks.length) * 100).round();
  }

  // NUEVO: Generar subtareas mejoradas con predicciones de tiempo y recursos
  Future<void> generateEnhancedSubtasks(
    String parentTaskId,
    Map<String, dynamic> answers,
  ) async {
    final parent = getTaskById(parentTaskId);
    if (parent == null) return;

    final taskType = answers['taskType'] as String?;
    final complexity = answers['complexity'] as String;
    final experience = answers['experience'] as String;
    final timeAvailable = answers['timeAvailable'] as String;
    final goal = answers['goal'] as String;
    final challenges = answers['challenges'] as String;

    // Generar subtareas con predicciones
    final subtasksData = _generateEnhancedSubtasksData(
      parent,
      taskType,
      complexity,
      experience,
      timeAvailable,
      goal,
      challenges,
    );

    // Crear las subtareas
    for (var data in subtasksData) {
      await createTask(
        title: data['title'] as String,
        description: data['description'] as String,
        priority: parent.priority,
        parentTaskId: parentTaskId,
        estimatedMinutes: data['predictedMinutes'] as int,
        recommendedTools: data['tools'] as List<String>,
        difficultyLevel: data['difficulty'] as String,
      );
    }
  }

  // Generar datos de subtareas mejorados
  List<Map<String, dynamic>> _generateEnhancedSubtasksData(
    Task parent,
    String? taskType,
    String complexity,
    String experience,
    String timeAvailable,
    String goal,
    String challenges,
  ) {
    List<Map<String, dynamic>> subtasks = [];

    // Determinar número de subtareas según complejidad
    int numSubtasks = complexity == 'baja'
        ? 3
        : complexity == 'media'
            ? 5
            : 8;

    // Generar subtareas específicas según tipo
    switch (taskType) {
      case 'desarrollo':
        subtasks = _generateDevSubtasks(numSubtasks, experience, goal, challenges);
        break;
      case 'estudio':
        subtasks = _generateStudySubtasks(numSubtasks, experience);
        break;
      case 'escritura':
        subtasks = _generateWritingSubtasks(numSubtasks, experience);
        break;
      case 'diseño':
        subtasks = _generateDesignSubtasks(numSubtasks, experience);
        break;
      case 'planificacion':
        subtasks = _generatePlanningSubtasks(numSubtasks, experience);
        break;
      case 'reunion':
        subtasks = _generateMeetingSubtasks(numSubtasks, experience);
        break;
      case 'negocio':
        subtasks = _generateBusinessSubtasks(numSubtasks, experience);
        break;
      case 'personal':
        subtasks = _generatePersonalSubtasks(numSubtasks, experience);
        break;
      default:
        subtasks = _generateGenericSubtasks(numSubtasks, experience);
    }

    // Ajustar tiempos según disponibilidad
    subtasks = _adjustTimesForAvailability(subtasks, timeAvailable);

    return subtasks;
  }

  // Subtareas de desarrollo
  List<Map<String, dynamic>> _generateDevSubtasks(
    int count,
    String experience,
    String goal,
    String challenges,
  ) {
    final isBegin = experience == 'principiante';

    final allSubtasks = [
      {
        'title': '📋 Análisis de requisitos',
        'description': isBegin
            ? 'Definir qué funcionalidades necesitas. Hacer lista detallada.'
            : 'Análisis de requisitos funcionales y no funcionales',
        'predictedMinutes': isBegin ? 60 : 30,
        'difficulty': isBegin ? 'Media' : 'Fácil',
        'tools': isBegin
            ? ['Notion', 'Google Docs', 'Trello', 'YouTube (tutoriales)']
            : ['Notion', 'Figma', 'Miro'],
      },
      {
        'title': '🎨 Diseño de arquitectura',
        'description': isBegin
            ? 'Hacer diagrama simple de cómo funcionará tu proyecto'
            : 'Diseño de base de datos, APIs y componentes',
        'predictedMinutes': isBegin ? 90 : 45,
        'difficulty': isBegin ? 'Difícil' : 'Media',
        'tools': isBegin
            ? ['Draw.io', 'Excalidraw', 'Lucidchart', 'ChatGPT']
            : ['Figma', 'Draw.io', 'PlantUML'],
      },
      {
        'title': '⚙️ Configuración del entorno',
        'description': isBegin
            ? 'Instalar herramientas necesarias (IDE, dependencias, etc.)'
            : 'Setup de proyecto, dependencias y tooling',
        'predictedMinutes': isBegin ? 120 : 45,
        'difficulty': isBegin ? 'Difícil' : 'Fácil',
        'tools': isBegin
            ? ['VS Code', 'Git', 'Node.js', 'Stack Overflow']
            : ['VS Code', 'Docker', 'Git'],
      },
      {
        'title': '💻 Desarrollo del backend',
        'description': isBegin
            ? 'Programar la lógica del servidor paso a paso'
            : 'Implementación de APIs y lógica de negocio',
        'predictedMinutes': isBegin ? 240 : 120,
        'difficulty': 'Difícil',
        'tools': isBegin
            ? ['Node.js', 'Express', 'Postman', 'FreeCodeCamp']
            : ['Node.js', 'FastAPI', 'Postman', 'Swagger'],
      },
      {
        'title': '🎨 Desarrollo del frontend',
        'description': isBegin
            ? 'Crear las pantallas que verá el usuario'
            : 'Implementación de UI/UX y componentes',
        'predictedMinutes': isBegin ? 180 : 90,
        'difficulty': 'Media',
        'tools': isBegin
            ? ['HTML/CSS', 'React', 'Bootstrap', 'W3Schools']
            : ['React', 'TailwindCSS', 'Storybook'],
      },
      {
        'title': '🔗 Integración frontend-backend',
        'description': isBegin
            ? 'Conectar tu interfaz con el servidor'
            : 'Integración de APIs y manejo de estado',
        'predictedMinutes': isBegin ? 120 : 60,
        'difficulty': 'Difícil',
        'tools': isBegin
            ? ['Axios', 'Fetch API', 'Chrome DevTools']
            : ['Axios', 'Redux', 'React Query'],
      },
      {
        'title': '🧪 Testing y depuración',
        'description': isBegin
            ? 'Probar todo funciona correctamente, corregir errores'
            : 'Tests unitarios, integración y E2E',
        'predictedMinutes': isBegin ? 90 : 60,
        'difficulty': 'Media',
        'tools': isBegin
            ? ['Chrome DevTools', 'console.log', 'Postman']
            : ['Jest', 'Cypress', 'React Testing Library'],
      },
      {
        'title': '🚀 Deploy y documentación',
        'description': isBegin
            ? 'Subir tu proyecto a internet y hacer README'
            : 'Deployment, CI/CD y documentación técnica',
        'predictedMinutes': isBegin ? 90 : 45,
        'difficulty': 'Media',
        'tools': isBegin
            ? ['Vercel', 'Netlify', 'GitHub Pages', 'README.so']
            : ['AWS', 'Docker', 'GitHub Actions', 'Swagger'],
      },
    ];

    return allSubtasks.take(count).toList();
  }

  // Subtareas de estudio
  List<Map<String, dynamic>> _generateStudySubtasks(int count, String experience) {
    final isBegin = experience == 'principiante';

    final allSubtasks = [
      {
        'title': '📚 Recopilar material de estudio',
        'description': isBegin
            ? 'Buscar libros, videos y apuntes sobre el tema'
            : 'Identificar fuentes confiables y recursos clave',
        'predictedMinutes': isBegin ? 45 : 20,
        'difficulty': 'Fácil',
        'tools': isBegin
            ? ['YouTube', 'Khan Academy', 'Google', 'Wikipedia']
            : ['Coursera', 'Udemy', 'Papers académicos', 'Google Scholar'],
      },
      {
        'title': '📖 Leer y anotar teoría',
        'description': isBegin
            ? 'Leer despacio, subrayar lo importante, tomar notas'
            : 'Lectura activa con método Cornell o mapas mentales',
        'predictedMinutes': isBegin ? 90 : 60,
        'difficulty': 'Media',
        'tools': isBegin
            ? ['Cuaderno', 'Google Docs', 'OneNote', 'Notion']
            : ['Notion', 'Obsidian', 'Anki', 'MindMeister'],
      },
      {
        'title': '✏️ Hacer ejercicios prácticos',
        'description': isBegin
            ? 'Resolver problemas de práctica paso a paso'
            : 'Aplicar conceptos en ejercicios progresivos',
        'predictedMinutes': isBegin ? 120 : 90,
        'difficulty': 'Difícil',
        'tools': isBegin
            ? ['Cuaderno', 'Khan Academy', 'YouTube (soluciones)']
            : ['Practice platforms', 'LeetCode', 'HackerRank'],
      },
      {
        'title': '🎯 Simulacro de examen',
        'description': isBegin
            ? 'Hacer un examen de práctica completo'
            : 'Test bajo condiciones reales de examen',
        'predictedMinutes': isBegin ? 90 : 75,
        'difficulty': 'Difícil',
        'tools': isBegin
            ? ['Exámenes anteriores', 'Quizlet', 'Kahoot']
            : ['ExamTime', 'Past papers', 'Mock tests'],
      },
      {
        'title': '🔄 Repaso y consolidación',
        'description': isBegin
            ? 'Repasar todo lo que estudiaste, hacer resumen'
            : 'Técnica de repaso espaciado y autoevaluación',
        'predictedMinutes': isBegin ? 60 : 45,
        'difficulty': 'Media',
        'tools': isBegin
            ? ['Flashcards', 'Resúmenes', 'Enseñar a alguien']
            : ['Anki', 'Spaced repetition', 'Feynman technique'],
      },
    ];

    return allSubtasks.take(count).toList();
  }

  // Subtareas de escritura
  List<Map<String, dynamic>> _generateWritingSubtasks(int count, String experience) {
    final isBegin = experience == 'principiante';

    final allSubtasks = [
      {
        'title': '📋 Investigación y referencias',
        'description': isBegin
            ? 'Buscar información confiable sobre tu tema'
            : 'Recopilación de fuentes académicas y datos',
        'predictedMinutes': isBegin ? 60 : 45,
        'difficulty': 'Media',
        'tools': isBegin
            ? ['Google', 'Wikipedia', 'YouTube', 'Google Scholar']
            : ['JSTOR', 'PubMed', 'Zotero', 'Mendeley'],
      },
      {
        'title': '🗂️ Esquema y estructura',
        'description': isBegin
            ? 'Hacer un índice de tu documento (introducción, cuerpo, conclusión)'
            : 'Outline detallado con argumentos y secciones',
        'predictedMinutes': isBegin ? 30 : 20,
        'difficulty': 'Fácil',
        'tools': isBegin
            ? ['Word', 'Google Docs', 'Papel y lápiz']
            : ['Scrivener', 'Notion', 'MindMeister'],
      },
      {
        'title': '✍️ Primer borrador',
        'description': isBegin
            ? 'Escribir sin preocuparte por errores, solo escribe'
            : 'Escritura continua sin edición prematura',
        'predictedMinutes': isBegin ? 120 : 90,
        'difficulty': 'Media',
        'tools': isBegin
            ? ['Word', 'Google Docs', 'Grammarly (básico)']
            : ['Scrivener', 'Hemingway Editor', 'ProWritingAid'],
      },
      {
        'title': '🔍 Revisión y edición',
        'description': isBegin
            ? 'Leer tu texto, corregir errores, mejorar frases'
            : 'Edición estructural, de estilo y de línea',
        'predictedMinutes': isBegin ? 60 : 45,
        'difficulty': 'Media',
        'tools': isBegin
            ? ['Grammarly', 'Word (corrector)', 'Leer en voz alta']
            : ['ProWritingAid', 'Hemingway', 'Style guides'],
      },
      {
        'title': '📝 Versión final y formato',
        'description': isBegin
            ? 'Formato final, agregar portada, índice, bibliografía'
            : 'Formato profesional según estándar requerido',
        'predictedMinutes': isBegin ? 45 : 30,
        'difficulty': 'Fácil',
        'tools': isBegin
            ? ['Word', 'Canva (portada)', 'Citation Machine']
            : ['LaTeX', 'Zotero', 'Adobe InDesign'],
      },
    ];

    return allSubtasks.take(count).toList();
  }

  // Subtareas de diseño
  List<Map<String, dynamic>> _generateDesignSubtasks(int count, String experience) {
    final isBegin = experience == 'principiante';

    final allSubtasks = [
      {
        'title': '🎨 Investigación visual',
        'description': isBegin
            ? 'Buscar inspiración en Pinterest, Dribbble, Behance'
            : 'Análisis de tendencias y mood board',
        'predictedMinutes': isBegin ? 45 : 30,
        'difficulty': 'Fácil',
        'tools': isBegin
            ? ['Pinterest', 'Dribbble', 'Behance', 'Instagram']
            : ['Behance', 'Awwwards', 'Dribbble', 'Figma Community'],
      },
      {
        'title': '✏️ Bocetos y wireframes',
        'description': isBegin
            ? 'Dibujar ideas simples en papel o app básica'
            : 'Wireframes de baja y media fidelidad',
        'predictedMinutes': isBegin ? 60 : 45,
        'difficulty': 'Media',
        'tools': isBegin
            ? ['Papel', 'Excalidraw', 'Figma (básico)']
            : ['Figma', 'Sketch', 'Adobe XD'],
      },
      {
        'title': '🎨 Diseño de UI',
        'description': isBegin
            ? 'Crear el diseño final con colores y tipografías'
            : 'High-fidelity mockups con sistema de diseño',
        'predictedMinutes': isBegin ? 120 : 90,
        'difficulty': 'Difícil',
        'tools': isBegin
            ? ['Figma', 'Canva', 'Coolors (paletas)']
            : ['Figma', 'Adobe XD', 'Sketch', 'Material Design'],
      },
      {
        'title': '🔗 Prototipo interactivo',
        'description': isBegin
            ? 'Hacer que tu diseño tenga clicks funcionando'
            : 'Prototipo con animaciones y microinteracciones',
        'predictedMinutes': isBegin ? 60 : 45,
        'difficulty': 'Media',
        'tools': isBegin
            ? ['Figma', 'Marvel App']
            : ['Figma', 'ProtoPie', 'Principle'],
      },
      {
        'title': '🧪 Testing con usuarios',
        'description': isBegin
            ? 'Mostrar tu diseño a 3-5 personas, pedir feedback'
            : 'User testing estructurado y análisis de resultados',
        'predictedMinutes': isBegin ? 60 : 45,
        'difficulty': 'Media',
        'tools': isBegin
            ? ['Google Forms', 'Loom (grabar screen)']
            : ['Maze', 'UserTesting', 'Hotjar'],
      },
    ];

    return allSubtasks.take(count).toList();
  }

  // Subtareas de planificación
  List<Map<String, dynamic>> _generatePlanningSubtasks(int count, String experience) {
    final allSubtasks = [
      {
        'title': '🎯 Definir objetivos SMART',
        'description': 'Objetivos Específicos, Medibles, Alcanzables, Relevantes y con Tiempo',
        'predictedMinutes': 30,
        'difficulty': 'Fácil',
        'tools': ['Notion', 'Trello', 'Google Docs'],
      },
      {
        'title': '📊 Análisis de recursos',
        'description': 'Identificar recursos disponibles (tiempo, presupuesto, personas)',
        'predictedMinutes': 45,
        'difficulty': 'Media',
        'tools': ['Excel', 'Notion', 'Monday.com'],
      },
      {
        'title': '📅 Crear cronograma',
        'description': 'Timeline con hitos y fechas límite',
        'predictedMinutes': 60,
        'difficulty': 'Media',
        'tools': ['GanttProject', 'Notion', 'Asana'],
      },
      {
        'title': '⚠️ Análisis de riesgos',
        'description': 'Identificar posibles obstáculos y plan B',
        'predictedMinutes': 45,
        'difficulty': 'Media',
        'tools': ['Notion', 'Miro', 'Google Sheets'],
      },
      {
        'title': '✅ Plan de acción',
        'description': 'Pasos concretos y responsables',
        'predictedMinutes': 30,
        'difficulty': 'Fácil',
        'tools': ['Trello', 'Asana', 'Monday.com'],
      },
    ];

    return allSubtasks.take(count).toList();
  }

  // Subtareas de reunión
  List<Map<String, dynamic>> _generateMeetingSubtasks(int count, String experience) {
    final allSubtasks = [
      {
        'title': '📋 Preparar agenda',
        'description': 'Temas a discutir, orden y tiempos',
        'predictedMinutes': 20,
        'difficulty': 'Fácil',
        'tools': ['Google Docs', 'Notion', 'Slack'],
      },
      {
        'title': '📊 Crear presentación',
        'description': 'Slides con información clave y visual',
        'predictedMinutes': 60,
        'difficulty': 'Media',
        'tools': ['Google Slides', 'Canva', 'PowerPoint'],
      },
      {
        'title': '🎤 Ensayar presentación',
        'description': 'Practicar 2-3 veces en voz alta',
        'predictedMinutes': 30,
        'difficulty': 'Media',
        'tools': ['Zoom (grabarse)', 'Loom', 'Espejo'],
      },
      {
        'title': '✅ Verificar logística',
        'description': 'Confirmar hora, link/lugar, asistentes',
        'predictedMinutes': 15,
        'difficulty': 'Fácil',
        'tools': ['Google Calendar', 'Zoom', 'Email'],
      },
    ];

    return allSubtasks.take(count).toList();
  }

  // Subtareas de negocio
  List<Map<String, dynamic>> _generateBusinessSubtasks(int count, String experience) {
    final allSubtasks = [
      {
        'title': '🔍 Investigación de mercado',
        'description': 'Analizar competencia, clientes potenciales y tendencias',
        'predictedMinutes': 90,
        'difficulty': 'Media',
        'tools': ['Google Trends', 'SimilarWeb', 'LinkedIn'],
      },
      {
        'title': '💰 Plan financiero',
        'description': 'Costos, ingresos proyectados, punto de equilibrio',
        'predictedMinutes': 120,
        'difficulty': 'Difícil',
        'tools': ['Excel', 'Google Sheets', 'QuickBooks'],
      },
      {
        'title': '📊 Estrategia de marketing',
        'description': 'Canales, mensajes y tácticas de promoción',
        'predictedMinutes': 90,
        'difficulty': 'Media',
        'tools': ['Canva', 'HubSpot', 'Google Ads'],
      },
      {
        'title': '📝 Documentación legal',
        'description': 'Contratos, términos y condiciones, permisos',
        'predictedMinutes': 60,
        'difficulty': 'Difícil',
        'tools': ['DocuSign', 'LegalZoom', 'Abogado'],
      },
      {
        'title': '🚀 Plan de lanzamiento',
        'description': 'Timeline y checklist para el launch',
        'predictedMinutes': 45,
        'difficulty': 'Media',
        'tools': ['Notion', 'Trello', 'Asana'],
      },
    ];

    return allSubtasks.take(count).toList();
  }

  // Subtareas personales
  List<Map<String, dynamic>> _generatePersonalSubtasks(int count, String experience) {
    final allSubtasks = [
      {
        'title': '🎯 Definir objetivo personal',
        'description': 'Qué quieres lograr y por qué es importante',
        'predictedMinutes': 20,
        'difficulty': 'Fácil',
        'tools': ['Diario', 'Notion', 'App de notas'],
      },
      {
        'title': '📋 Lista de pasos necesarios',
        'description': 'Desglosar en acciones concretas',
        'predictedMinutes': 30,
        'difficulty': 'Fácil',
        'tools': ['Todoist', 'Notion', 'Google Keep'],
      },
      {
        'title': '⏰ Establecer rutina',
        'description': 'Cuándo y cómo trabajarás en esto',
        'predictedMinutes': 20,
        'difficulty': 'Media',
        'tools': ['Google Calendar', 'Habitica', 'Streaks'],
      },
      {
        'title': '✅ Ejecutar y hacer seguimiento',
        'description': 'Trabajar consistentemente y medir progreso',
        'predictedMinutes': 120,
        'difficulty': 'Media',
        'tools': ['Habitica', 'Strides', 'App de hábitos'],
      },
    ];

    return allSubtasks.take(count).toList();
  }

  // Subtareas genéricas
  List<Map<String, dynamic>> _generateGenericSubtasks(int count, String experience) {
    final isBegin = experience == 'principiante';

    final allSubtasks = [
      {
        'title': '🚀 Inicio y preparación',
        'description': isBegin
            ? 'Entender qué hay que hacer y reunir lo necesario'
            : 'Análisis inicial y setup de recursos',
        'predictedMinutes': isBegin ? 45 : 30,
        'difficulty': 'Fácil',
        'tools': isBegin ? ['Papel', 'Notion', 'YouTube'] : ['Notion', 'Docs'],
      },
      {
        'title': '📚 Investigación',
        'description': isBegin
            ? 'Buscar información y aprender sobre el tema'
            : 'Research profundo y análisis de referencias',
        'predictedMinutes': isBegin ? 60 : 45,
        'difficulty': 'Media',
        'tools': isBegin ? ['Google', 'YouTube'] : ['Google Scholar', 'ChatGPT'],
      },
      {
        'title': '💻 Desarrollo principal',
        'description': isBegin
            ? 'Hacer el trabajo principal paso a paso'
            : 'Implementación y ejecución core',
        'predictedMinutes': isBegin ? 120 : 90,
        'difficulty': 'Difícil',
        'tools': isBegin ? ['Apps básicas'] : ['Herramientas profesionales'],
      },
      {
        'title': '🔍 Revisión y corrección',
        'description': isBegin
            ? 'Revisar que todo esté bien, corregir errores'
            : 'QA, testing y refinamiento',
        'predictedMinutes': isBegin ? 45 : 30,
        'difficulty': 'Media',
        'tools': isBegin ? ['Checklist'] : ['Testing tools'],
      },
      {
        'title': '✅ Finalización',
        'description': isBegin
            ? 'Últimos detalles y entrega'
            : 'Polish final y deployment',
        'predictedMinutes': isBegin ? 30 : 20,
        'difficulty': 'Fácil',
        'tools': isBegin ? ['Checklist final'] : ['Deploy tools'],
      },
    ];

    return allSubtasks.take(count).toList();
  }

  // Ajustar tiempos según disponibilidad
  List<Map<String, dynamic>> _adjustTimesForAvailability(
    List<Map<String, dynamic>> subtasks,
    String timeAvailable,
  ) {
    double multiplier = 1.0;

    switch (timeAvailable) {
      case 'pocas horas':
        multiplier = 0.6; // Reducir tiempos para sesiones cortas
        break;
      case '1-3 dias':
        multiplier = 1.0; // Tiempo estándar
        break;
      case '1 semana':
        multiplier = 1.3; // Más tiempo para profundizar
        break;
      case 'mas de 1 semana':
        multiplier = 1.5; // Tiempo amplio para trabajo detallado
        break;
    }

    return subtasks.map((subtask) {
      return {
        ...subtask,
        'predictedMinutes': ((subtask['predictedMinutes'] as int) * multiplier).round(),
      };
    }).toList();
  }

  @override
  void dispose() {
    _timerUpdateTimer?.cancel();
    super.dispose();
  }
}
