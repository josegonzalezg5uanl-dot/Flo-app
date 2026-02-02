import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../models/task.dart';
import '../theme/app_theme.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _estimatedController = TextEditingController();
  TaskPriority _selectedPriority = TaskPriority.q2;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _estimatedController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // AppBar
            SliverAppBar(
              expandedHeight: 100,
              pinned: true,
              leading: IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
              flexibleSpace: FlexibleSpaceBar(
                title: const Text(
                  'Nueva Tarea',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                  ),
                ),
              ),
            ),

            // Formulario
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Título
                      Card(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: AppTheme.cardGradient,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.all(20),
                          child: TextFormField(
                            controller: _titleController,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Título de la Tarea *',
                              labelStyle: TextStyle(color: Colors.white70),
                              hintText: 'Ej: Revisar correos importantes',
                              hintStyle: TextStyle(color: Colors.white38),
                              border: InputBorder.none,
                              prefixIcon: Icon(Icons.title, color: Colors.white70),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Por favor ingresa un título';
                              }
                              return null;
                            },
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Descripción
                      Card(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: AppTheme.cardGradient,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.all(20),
                          child: TextFormField(
                            controller: _descriptionController,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                            ),
                            maxLines: 4,
                            decoration: const InputDecoration(
                              labelText: 'Descripción (opcional)',
                              labelStyle: TextStyle(color: Colors.white70),
                              hintText: 'Añade detalles sobre la tarea...',
                              hintStyle: TextStyle(color: Colors.white38),
                              border: InputBorder.none,
                              prefixIcon: Icon(Icons.description, color: Colors.white70),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Tiempo estimado
                      Card(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: AppTheme.cardGradient,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.all(20),
                          child: TextFormField(
                            controller: _estimatedController,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                            ),
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Tiempo Estimado (opcional)',
                              labelStyle: TextStyle(color: Colors.white70),
                              hintText: 'Ej: 30',
                              hintStyle: TextStyle(color: Colors.white38),
                              border: InputBorder.none,
                              prefixIcon: Icon(Icons.timer, color: Colors.white70),
                              suffixText: 'minutos',
                              suffixStyle: TextStyle(color: Colors.white54),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Selector de prioridad
                      Card(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: AppTheme.cardGradient,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 4,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      gradient: AppTheme.primaryGradient,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  const Text(
                                    'Prioridad (Matriz de Eisenhower)',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              GridView.count(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                crossAxisCount: 2,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: 1.5,
                                children: TaskPriority.values.map((priority) {
                                  return _buildPriorityCard(priority);
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Botón crear
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _createTask,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryPurple,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add, color: Colors.white),
                              SizedBox(width: 8),
                              Text(
                                'Crear Tarea',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriorityCard(TaskPriority priority) {
    final isSelected = _selectedPriority == priority;
    final color = _getColorForPriority(priority);
    final icon = _getIconForPriority(priority);

    return InkWell(
      onTap: () {
        setState(() {
          _selectedPriority = priority;
        });
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: [
                    color.withValues(alpha: 0.6),
                    color.withValues(alpha: 0.3),
                  ],
                )
              : null,
          color: !isSelected ? AppTheme.surfaceColor : null,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? color : Colors.white24,
            width: isSelected ? 2 : 1,
          ),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : Colors.white54,
              size: 28,
            ),
            const SizedBox(height: 8),
            Text(
              priority.shortLabel,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white70,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _getShortDescription(priority),
              style: TextStyle(
                color: isSelected ? Colors.white70 : Colors.white38,
                fontSize: 10,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  void _createTask() {
    if (_formKey.currentState!.validate()) {
      final provider = Provider.of<TaskProvider>(context, listen: false);
      
      provider.createTask(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        priority: _selectedPriority,
        estimatedMinutes: int.tryParse(_estimatedController.text),
      );

      Navigator.pop(context);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Tarea "${_titleController.text}" creada'),
          backgroundColor: AppTheme.productivityHigh,
        ),
      );
    }
  }

  Color _getColorForPriority(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.q1:
        return const Color(0xFFFF4444);
      case TaskPriority.q2:
        return const Color(0xFF4CAF50);
      case TaskPriority.q3:
        return const Color(0xFFFF9800);
      case TaskPriority.q4:
        return const Color(0xFF2196F3);
    }
  }

  IconData _getIconForPriority(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.q1:
        return Icons.priority_high;
      case TaskPriority.q2:
        return Icons.star;
      case TaskPriority.q3:
        return Icons.access_time;
      case TaskPriority.q4:
        return Icons.low_priority;
    }
  }

  String _getShortDescription(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.q1:
        return 'Urgente';
      case TaskPriority.q2:
        return 'Planificar';
      case TaskPriority.q3:
        return 'Delegar';
      case TaskPriority.q4:
        return 'Eliminar';
    }
  }
}
