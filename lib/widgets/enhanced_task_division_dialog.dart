import 'package:flutter/material.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../theme/app_theme.dart';

class EnhancedTaskDivisionDialog extends StatefulWidget {
  final Task task;
  final TaskProvider provider;

  const EnhancedTaskDivisionDialog({
    super.key,
    required this.task,
    required this.provider,
  });

  @override
  State<EnhancedTaskDivisionDialog> createState() => _EnhancedTaskDivisionDialogState();
}

class _EnhancedTaskDivisionDialogState extends State<EnhancedTaskDivisionDialog> {
  int _currentStep = 0;
  bool _isGenerating = false;

  // Respuestas del usuario
  final Map<String, dynamic> _answers = {
    'taskType': null,
    'complexity': 'media',
    'experience': 'intermedio',
    'timeAvailable': '1-3 dias',
    'goal': '',
    'challenges': '',
  };

  final _goalController = TextEditingController();
  final _challengesController = TextEditingController();

  @override
  void dispose() {
    _goalController.dispose();
    _challengesController.dispose();
    super.dispose();
  }

  Future<void> _generateSubtasks() async {
    setState(() => _isGenerating = true);

    try {
      await widget.provider.generateEnhancedSubtasks(
        widget.task.id,
        _answers,
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '✨ Subtareas generadas con predicciones de tiempo y recursos',
                    style: TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
            backgroundColor: Color(0xFF00D9A3),
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isGenerating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 550, maxHeight: 650),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            Expanded(
              child: _buildCurrentStep(),
            ),
            const SizedBox(height: 24),
            _buildNavigationButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.psychology,
            color: Colors.white,
            size: 28,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '🧠 División Inteligente AI',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Paso ${_currentStep + 1} de 5',
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.close, color: Colors.white70),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _buildStep0TaskType();
      case 1:
        return _buildStep1Complexity();
      case 2:
        return _buildStep2Experience();
      case 3:
        return _buildStep3TimeAvailable();
      case 4:
        return _buildStep4GoalAndChallenges();
      default:
        return Container();
    }
  }

  // Paso 0: Tipo de tarea
  Widget _buildStep0TaskType() {
    final taskTypes = [
      {'icon': Icons.code, 'label': 'Desarrollo', 'value': 'desarrollo'},
      {'icon': Icons.school, 'label': 'Estudio', 'value': 'estudio'},
      {'icon': Icons.article, 'label': 'Escritura', 'value': 'escritura'},
      {'icon': Icons.design_services, 'label': 'Diseño', 'value': 'diseño'},
      {'icon': Icons.account_tree, 'label': 'Planificación', 'value': 'planificacion'},
      {'icon': Icons.groups, 'label': 'Reunión', 'value': 'reunion'},
      {'icon': Icons.business, 'label': 'Negocio', 'value': 'negocio'},
      {'icon': Icons.fitness_center, 'label': 'Personal', 'value': 'personal'},
    ];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '📂 ¿Qué tipo de tarea es?',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Esto ayudará a generar subtareas y recursos específicos',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 24),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 2.2,
            ),
            itemCount: taskTypes.length,
            itemBuilder: (context, index) {
              final type = taskTypes[index];
              final isSelected = _answers['taskType'] == type['value'];

              return InkWell(
                onTap: () {
                  setState(() {
                    _answers['taskType'] = type['value'];
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.primaryBlue.withValues(alpha: 0.3)
                        : AppTheme.cardBackground.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? AppTheme.primaryBlue
                          : Colors.white24,
                      width: 2,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        type['icon'] as IconData,
                        color: isSelected ? AppTheme.primaryBlue : Colors.white70,
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          type['label'] as String,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.white70,
                            fontSize: 14,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // Paso 1: Complejidad
  Widget _buildStep1Complexity() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '⚡ ¿Qué tan compleja es esta tarea?',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Esto define cuántas subtareas y detalles se generarán',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 24),
          _buildComplexityOption(
            'baja',
            '🟢 Baja',
            '2-3 subtareas simples y directas',
            Colors.green,
          ),
          const SizedBox(height: 12),
          _buildComplexityOption(
            'media',
            '🟡 Media',
            '4-6 subtareas con detalles moderados',
            Colors.orange,
          ),
          const SizedBox(height: 12),
          _buildComplexityOption(
            'alta',
            '🔴 Alta',
            '7-10 subtareas detalladas con recursos',
            Colors.red,
          ),
        ],
      ),
    );
  }

  Widget _buildComplexityOption(
    String value,
    String title,
    String description,
    Color color,
  ) {
    final isSelected = _answers['complexity'] == value;

    return InkWell(
      onTap: () {
        setState(() {
          _answers['complexity'] = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: 0.2)
              : AppTheme.cardBackground.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : Colors.white24,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.white70,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      color: isSelected ? Colors.white70 : Colors.white54,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: color, size: 28),
          ],
        ),
      ),
    );
  }

  // Paso 2: Experiencia
  Widget _buildStep2Experience() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '🎓 ¿Cuánta experiencia tienes en esto?',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Ajustaremos los pasos y recursos según tu nivel',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 24),
          _buildExperienceOption(
            'principiante',
            '🌱 Principiante',
            'Pasos detallados + tutoriales + recursos básicos',
            Colors.blue,
          ),
          const SizedBox(height: 12),
          _buildExperienceOption(
            'intermedio',
            '🌿 Intermedio',
            'Pasos claros + documentación + tips prácticos',
            Colors.green,
          ),
          const SizedBox(height: 12),
          _buildExperienceOption(
            'experto',
            '🌳 Experto',
            'Pasos directos + herramientas avanzadas',
            Colors.purple,
          ),
        ],
      ),
    );
  }

  Widget _buildExperienceOption(
    String value,
    String title,
    String description,
    Color color,
  ) {
    final isSelected = _answers['experience'] == value;

    return InkWell(
      onTap: () {
        setState(() {
          _answers['experience'] = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: 0.2)
              : AppTheme.cardBackground.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : Colors.white24,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.white70,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      color: isSelected ? Colors.white70 : Colors.white54,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: color, size: 28),
          ],
        ),
      ),
    );
  }

  // Paso 3: Tiempo disponible
  Widget _buildStep3TimeAvailable() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '⏰ ¿Cuánto tiempo tienes?',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Distribuiremos las subtareas según tu disponibilidad',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 24),
          _buildTimeOption(
            'pocas horas',
            '⚡ Pocas horas',
            'Subtareas rápidas y enfocadas (15-30 min cada una)',
            Icons.flash_on,
          ),
          const SizedBox(height: 12),
          _buildTimeOption(
            '1-3 dias',
            '📅 1-3 días',
            'Subtareas distribuidas en sesiones (1-2 horas cada una)',
            Icons.calendar_today,
          ),
          const SizedBox(height: 12),
          _buildTimeOption(
            '1 semana',
            '📆 1 semana',
            'Subtareas por fases con hitos claros',
            Icons.calendar_month,
          ),
          const SizedBox(height: 12),
          _buildTimeOption(
            'mas de 1 semana',
            '🗓️ Más de 1 semana',
            'División estratégica por etapas y objetivos',
            Icons.event_available,
          ),
        ],
      ),
    );
  }

  Widget _buildTimeOption(
    String value,
    String title,
    String description,
    IconData icon,
  ) {
    final isSelected = _answers['timeAvailable'] == value;

    return InkWell(
      onTap: () {
        setState(() {
          _answers['timeAvailable'] = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primaryBlue.withValues(alpha: 0.2)
              : AppTheme.cardBackground.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppTheme.primaryBlue : Colors.white24,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? AppTheme.primaryBlue : Colors.white70,
              size: 28,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.white70,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      color: isSelected ? Colors.white70 : Colors.white54,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: AppTheme.primaryBlue, size: 28),
          ],
        ),
      ),
    );
  }

  // Paso 4: Objetivo y desafíos
  Widget _buildStep4GoalAndChallenges() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '🎯 Cuéntame más sobre la tarea',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Esto ayudará a personalizar las subtareas',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 24),
          
          // Objetivo principal
          const Text(
            '¿Qué quieres lograr específicamente?',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _goalController,
            maxLines: 3,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Ej: Crear un sitio web responsive con carrito de compras',
              hintStyle: const TextStyle(color: Colors.white38),
              filled: true,
              fillColor: AppTheme.cardBackground.withValues(alpha: 0.5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.white24),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.white24),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppTheme.primaryBlue, width: 2),
              ),
            ),
            onChanged: (value) {
              _answers['goal'] = value;
            },
          ),
          
          const SizedBox(height: 24),
          
          // Desafíos esperados
          const Text(
            '¿Qué partes te preocupan o son más difíciles? (opcional)',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _challengesController,
            maxLines: 3,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Ej: No sé cómo integrar pagos, el diseño responsive',
              hintStyle: const TextStyle(color: Colors.white38),
              filled: true,
              fillColor: AppTheme.cardBackground.withValues(alpha: 0.5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.white24),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.white24),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppTheme.primaryBlue, width: 2),
              ),
            ),
            onChanged: (value) {
              _answers['challenges'] = value;
            },
          ),
          
          const SizedBox(height: 16),
          
          // Info
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.primaryBlue.withValues(alpha: 0.3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.lightbulb_outline, color: Colors.amber, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Mientras más detalles des, mejor será la división de tareas',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Botón Atrás
        if (_currentStep > 0)
          TextButton.icon(
            onPressed: _isGenerating
                ? null
                : () {
                    setState(() {
                      _currentStep--;
                    });
                  },
            icon: const Icon(Icons.arrow_back),
            label: const Text('Atrás'),
            style: TextButton.styleFrom(
              foregroundColor: Colors.white70,
            ),
          )
        else
          const SizedBox.shrink(),

        // Botón Siguiente/Generar
        ElevatedButton.icon(
          onPressed: _isGenerating ? null : _handleNextOrGenerate,
          icon: _isGenerating
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Icon(_currentStep == 4 ? Icons.auto_awesome : Icons.arrow_forward),
          label: Text(_currentStep == 4 ? 'Generar 🪄' : 'Siguiente'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryBlue,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }

  void _handleNextOrGenerate() {
    if (_currentStep == 4) {
      _generateSubtasks();
    } else {
      setState(() {
        _currentStep++;
      });
    }
  }
}
