import 'package:flutter/material.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../theme/app_theme.dart';

class TaskDivisionDialog extends StatefulWidget {
  final Task task;
  final TaskProvider provider;

  const TaskDivisionDialog({
    super.key,
    required this.task,
    required this.provider,
  });

  @override
  State<TaskDivisionDialog> createState() => _TaskDivisionDialogState();
}

class _TaskDivisionDialogState extends State<TaskDivisionDialog> {
  int _currentStep = 0;
  bool _isGenerating = false;

  // Respuestas del usuario
  final Map<String, dynamic> _answers = {
    'taskType': null,
    'complexity': 3,
    'hasDeadline': false,
    'deadline': null,
    'skills': [],
    'resources': [],
    'dependencies': '',
    'preferredSteps': 5,
  };

  // Controladores
  final _dependenciesController = TextEditingController();

  @override
  void dispose() {
    _dependenciesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.auto_awesome,
                    color: Colors.amber,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'División Inteligente',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Paso ${_currentStep + 1} de 4',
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
            ),

            const SizedBox(height: 24),

            // Progress indicator
            LinearProgressIndicator(
              value: (_currentStep + 1) / 4,
              backgroundColor: AppTheme.surfaceColor,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppTheme.primaryBlue,
              ),
            ),

            const SizedBox(height: 24),

            // Content (steps)
            Expanded(
              child: SingleChildScrollView(
                child: _buildCurrentStep(),
              ),
            ),

            const SizedBox(height: 24),

            // Navigation buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (_currentStep > 0)
                  TextButton.icon(
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Anterior'),
                    onPressed: () {
                      setState(() {
                        _currentStep--;
                      });
                    },
                  )
                else
                  const SizedBox(),
                
                if (_currentStep < 3)
                  ElevatedButton.icon(
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Siguiente'),
                    onPressed: _canProceedToNext() ? () {
                      setState(() {
                        _currentStep++;
                      });
                    } : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryBlue,
                    ),
                  )
                else
                  ElevatedButton.icon(
                    icon: _isGenerating
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.auto_awesome),
                    label: Text(_isGenerating ? 'Generando...' : 'Generar'),
                    onPressed: _isGenerating ? null : _generateSubtasks,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.productivityHigh,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _buildTaskTypeStep();
      case 1:
        return _buildComplexityStep();
      case 2:
        return _buildResourcesStep();
      case 3:
        return _buildSummaryStep();
      default:
        return const SizedBox();
    }
  }

  Widget _buildTaskTypeStep() {
    final types = [
      {'icon': '💼', 'label': 'Proyecto', 'value': 'project'},
      {'icon': '📚', 'label': 'Estudio', 'value': 'study'},
      {'icon': '✍️', 'label': 'Escritura', 'value': 'writing'},
      {'icon': '🎨', 'label': 'Creativo', 'value': 'creative'},
      {'icon': '🔧', 'label': 'Técnico', 'value': 'technical'},
      {'icon': '📊', 'label': 'Análisis', 'value': 'analysis'},
      {'icon': '🤝', 'label': 'Reunión/Evento', 'value': 'meeting'},
      {'icon': '📦', 'label': 'Otros', 'value': 'other'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '¿Qué tipo de tarea es?',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Esto ayudará a la IA a generar pasos más relevantes',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 24),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 2,
          ),
          itemCount: types.length,
          itemBuilder: (context, index) {
            final type = types[index];
            final isSelected = _answers['taskType'] == type['value'];

            return InkWell(
              onTap: () {
                setState(() {
                  _answers['taskType'] = type['value'];
                });
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.primaryBlue.withValues(alpha: 0.3)
                      : AppTheme.surfaceColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? AppTheme.primaryBlue
                        : Colors.white24,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      type['icon'] as String,
                      style: const TextStyle(fontSize: 32),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      type['label'] as String,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.white70,
                        fontSize: 13,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildComplexityStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Detalles de la tarea',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 24),

        // Complejidad
        const Text(
          'Complejidad de la tarea:',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Slider(
                value: _answers['complexity'].toDouble(),
                min: 1,
                max: 5,
                divisions: 4,
                label: _getComplexityLabel(_answers['complexity']),
                activeColor: AppTheme.primaryBlue,
                onChanged: (value) {
                  setState(() {
                    _answers['complexity'] = value.round();
                  });
                },
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _getComplexityLabel(_answers['complexity']),
                style: const TextStyle(
                  color: AppTheme.primaryBlue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 32),

        // Cantidad preferida de pasos
        const Text(
          '¿Cuántos pasos prefieres?',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Slider(
                value: _answers['preferredSteps'].toDouble(),
                min: 3,
                max: 10,
                divisions: 7,
                label: '${_answers['preferredSteps']} pasos',
                activeColor: AppTheme.productivityHigh,
                onChanged: (value) {
                  setState(() {
                    _answers['preferredSteps'] = value.round();
                  });
                },
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.productivityHigh.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${_answers['preferredSteps']}',
                style: const TextStyle(
                  color: AppTheme.productivityHigh,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 32),

        // Deadline
        SwitchListTile(
          title: const Text(
            '¿Tiene fecha límite?',
            style: TextStyle(color: Colors.white),
          ),
          value: _answers['hasDeadline'],
          activeColor: AppTheme.primaryBlue,
          onChanged: (value) {
            setState(() {
              _answers['hasDeadline'] = value;
              if (!value) {
                _answers['deadline'] = null;
              }
            });
          },
        ),

        if (_answers['hasDeadline']) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.calendar_today),
            label: Text(
              _answers['deadline'] == null
                  ? 'Seleccionar fecha'
                  : 'Fecha: ${_formatDate(_answers['deadline'])}',
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white24),
            ),
            onPressed: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 365)),
                builder: (context, child) {
                  return Theme(
                    data: ThemeData.dark().copyWith(
                      colorScheme: const ColorScheme.dark(
                        primary: AppTheme.primaryBlue,
                      ),
                    ),
                    child: child!,
                  );
                },
              );
              if (date != null) {
                setState(() {
                  _answers['deadline'] = date;
                });
              }
            },
          ),
        ],
      ],
    );
  }

  Widget _buildResourcesStep() {
    final skillOptions = [
      'Investigación',
      'Programación',
      'Diseño',
      'Escritura',
      'Análisis',
      'Comunicación',
      'Organización',
      'Creatividad',
    ];

    final resourceOptions = [
      'Computadora',
      'Internet',
      'Libros/Documentos',
      'Software específico',
      'Colaboración',
      'Presupuesto',
      'Tiempo extendido',
      'Aprobaciones',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recursos y dependencias',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 24),

        // Habilidades necesarias
        const Text(
          'Habilidades necesarias:',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: skillOptions.map((skill) {
            final isSelected = (_answers['skills'] as List).contains(skill);
            return FilterChip(
              label: Text(skill),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    (_answers['skills'] as List).add(skill);
                  } else {
                    (_answers['skills'] as List).remove(skill);
                  }
                });
              },
              selectedColor: AppTheme.primaryBlue.withValues(alpha: 0.3),
              showCheckmark: true,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.white70,
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 32),

        // Recursos necesarios
        const Text(
          'Recursos necesarios:',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: resourceOptions.map((resource) {
            final isSelected = (_answers['resources'] as List).contains(resource);
            return FilterChip(
              label: Text(resource),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    (_answers['resources'] as List).add(resource);
                  } else {
                    (_answers['resources'] as List).remove(resource);
                  }
                });
              },
              selectedColor: AppTheme.productivityHigh.withValues(alpha: 0.3),
              checkmarkColor: AppTheme.productivityHigh,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.white70,
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 32),

        // Dependencias o requisitos
        const Text(
          'Dependencias o requisitos previos:',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Ej: "Necesito aprobación del jefe", "Depende de otra tarea"',
          style: TextStyle(
            color: Colors.white54,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _dependenciesController,
          maxLines: 3,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Escribe las dependencias o requisitos...',
            hintStyle: const TextStyle(color: Colors.white38),
            filled: true,
            fillColor: AppTheme.surfaceColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
          onChanged: (value) {
            _answers['dependencies'] = value;
          },
        ),
      ],
    );
  }

  Widget _buildSummaryStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Resumen de la configuración',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Revisa la información antes de generar',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 24),

        _buildSummaryItem(
          icon: Icons.category,
          label: 'Tipo de tarea',
          value: _getTaskTypeLabel(_answers['taskType']),
        ),

        _buildSummaryItem(
          icon: Icons.signal_cellular_alt,
          label: 'Complejidad',
          value: _getComplexityLabel(_answers['complexity']),
        ),

        _buildSummaryItem(
          icon: Icons.format_list_numbered,
          label: 'Número de pasos',
          value: '${_answers['preferredSteps']} pasos',
        ),

        if (_answers['hasDeadline'] && _answers['deadline'] != null)
          _buildSummaryItem(
            icon: Icons.calendar_today,
            label: 'Fecha límite',
            value: _formatDate(_answers['deadline']),
          ),

        if ((_answers['skills'] as List).isNotEmpty)
          _buildSummaryItem(
            icon: Icons.psychology,
            label: 'Habilidades',
            value: (_answers['skills'] as List).join(', '),
          ),

        if ((_answers['resources'] as List).isNotEmpty)
          _buildSummaryItem(
            icon: Icons.inventory,
            label: 'Recursos',
            value: (_answers['resources'] as List).join(', '),
          ),

        if ((_answers['dependencies'] as String).isNotEmpty)
          _buildSummaryItem(
            icon: Icons.link,
            label: 'Dependencias',
            value: _answers['dependencies'],
          ),

        const SizedBox(height: 24),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.blue.withValues(alpha: 0.3),
            ),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline, color: Colors.blue),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'La IA usará esta información para generar subtareas personalizadas y realistas.',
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
    );
  }

  Widget _buildSummaryItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppTheme.primaryBlue, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool _canProceedToNext() {
    switch (_currentStep) {
      case 0:
        return _answers['taskType'] != null;
      case 1:
        return true; // Always can proceed from complexity step
      case 2:
        return true; // Resources are optional
      case 3:
        return true; // Summary is just review
      default:
        return false;
    }
  }

  Future<void> _generateSubtasks() async {
    setState(() {
      _isGenerating = true;
    });

    try {
      await widget.provider.generateSubtasksWithContext(
        widget.task.id,
        _answers,
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✨ Subtareas generadas exitosamente'),
            backgroundColor: AppTheme.productivityHigh,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al generar subtareas: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
      }
    }
  }

  String _getComplexityLabel(int level) {
    switch (level) {
      case 1:
        return 'Muy Simple';
      case 2:
        return 'Simple';
      case 3:
        return 'Moderada';
      case 4:
        return 'Compleja';
      case 5:
        return 'Muy Compleja';
      default:
        return 'Moderada';
    }
  }

  String _getTaskTypeLabel(String? type) {
    switch (type) {
      case 'project':
        return 'Proyecto';
      case 'study':
        return 'Estudio';
      case 'writing':
        return 'Escritura';
      case 'creative':
        return 'Creativo';
      case 'technical':
        return 'Técnico';
      case 'analysis':
        return 'Análisis';
      case 'meeting':
        return 'Reunión/Evento';
      case 'other':
        return 'Otros';
      default:
        return 'No especificado';
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    return '${date.day}/${date.month}/${date.year}';
  }
}
