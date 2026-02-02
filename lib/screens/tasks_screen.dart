import 'package:flutter/material.dart';
import 'dart:ui' show FontFeature;
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../models/task.dart';
import '../theme/app_theme.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (context, provider, child) {
        return CustomScrollView(
          slivers: [
            // AppBar con gradiente
            SliverAppBar(
              expandedHeight: 100,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                title: const Text(
                  'Tareas',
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
              actions: [
                IconButton(
                  icon: const Icon(Icons.delete_sweep),
                  onPressed: () => _showDeleteCompletedDialog(context, provider),
                  tooltip: 'Eliminar completadas',
                ),
              ],
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Estadísticas
                    _buildStats(context, provider),

                    const SizedBox(height: 16),

                    // Filtros
                    _buildFilters(context, provider),

                    const SizedBox(height: 16),

                    // Toggle pendientes/completadas
                    _buildToggle(context, provider),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),

            // Lista de tareas
            _buildTaskList(context, provider),
          ],
        );
      },
    );
  }

  Widget _buildStats(BuildContext context, TaskProvider provider) {
    final stats = provider.stats;

    return Card(
      child: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.cardGradient,
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatItem(
              icon: Icons.list,
              label: 'Total',
              value: stats['total'].toString(),
              color: AppTheme.primaryBlue,
            ),
            _buildStatItem(
              icon: Icons.pending_actions,
              label: 'Pendientes',
              value: stats['pending'].toString(),
              color: Colors.orange,
            ),
            _buildStatItem(
              icon: Icons.check_circle,
              label: 'Completadas',
              value: stats['completed'].toString(),
              color: AppTheme.productivityHigh,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  Widget _buildFilters(BuildContext context, TaskProvider provider) {
    return Card(
      child: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.cardGradient,
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Filtrar por Prioridad',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildFilterChip(
                  context,
                  provider,
                  null,
                  'Todas',
                  AppTheme.primaryPurple,
                ),
                ...TaskPriority.values.map((priority) {
                  return _buildFilterChip(
                    context,
                    provider,
                    priority,
                    _getPriorityLabel(priority),
                    _getColorForPriority(priority),
                  );
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context,
    TaskProvider provider,
    TaskPriority? priority,
    String label,
    Color color,
  ) {
    final isSelected = provider.filterPriority == priority;

    return InkWell(
      onTap: () => provider.setFilterPriority(priority),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: [
                    color.withValues(alpha: 0.8),
                    color.withValues(alpha: 0.5),
                  ],
                )
              : null,
          color: !isSelected ? AppTheme.surfaceColor : null,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : Colors.white24,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white70,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildToggle(BuildContext context, TaskProvider provider) {
    return Card(
      child: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.cardGradient,
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  provider.showCompleted ? Icons.check_circle : Icons.pending_actions,
                  color: provider.showCompleted 
                      ? AppTheme.productivityHigh 
                      : Colors.orange,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  provider.showCompleted ? 'Tareas Completadas' : 'Tareas Pendientes',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            Switch(
              value: provider.showCompleted,
              onChanged: (_) => provider.toggleShowCompleted(),
              activeTrackColor: AppTheme.productivityHigh,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskList(BuildContext context, TaskProvider provider) {
    final tasks = provider.displayedTasks;

    if (tasks.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Card(
            child: Container(
              decoration: BoxDecoration(
                gradient: AppTheme.cardGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.all(48),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      provider.showCompleted
                          ? Icons.check_circle_outline
                          : Icons.assignment_outlined,
                      size: 64,
                      color: Colors.white24,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      provider.showCompleted
                          ? 'No hay tareas completadas'
                          : 'No hay tareas pendientes',
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      provider.showCompleted
                          ? '¡Completa algunas tareas!'
                          : '¡Presiona + para crear tu primera tarea!',
                      style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final task = tasks[index];
            return _buildTaskCard(context, provider, task);
          },
          childCount: tasks.length,
        ),
      ),
    );
  }

  Widget _buildTaskCard(BuildContext context, TaskProvider provider, Task task) {
    final color = _getColorForPriority(task.priority);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: InkWell(
          onTap: () => _showTaskDetailsDialog(context, provider, task),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            decoration: BoxDecoration(
              gradient: AppTheme.cardGradient,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: color.withValues(alpha: 0.5),
                width: 1,
              ),
            ),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Checkbox
                InkWell(
                  onTap: () => provider.toggleTaskCompletion(task.id),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: task.isCompleted
                          ? AppTheme.productivityHigh
                          : Colors.transparent,
                      border: Border.all(
                        color: task.isCompleted
                            ? AppTheme.productivityHigh
                            : Colors.white38,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: task.isCompleted
                        ? const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 18,
                          )
                        : null,
                  ),
                ),

                const SizedBox(width: 12),

                // Contenido
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              task.title,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                decoration: task.isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: color, width: 1),
                            ),
                            child: Text(
                              _getPriorityLabel(task.priority),
                              style: TextStyle(
                                color: color,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (task.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          task.description,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white70,
                            decoration: task.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 14,
                            color: Colors.white54,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatDate(task.createdAt),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white54,
                            ),
                          ),
                          if (task.estimatedMinutes != null) ...[
                            const SizedBox(width: 12),
                            Icon(
                              Icons.timer,
                              size: 14,
                              color: Colors.white54,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${task.estimatedMinutes} min',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.white54,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),

                // Cronómetro y controles
                Column(
                  children: [
                    // Display de tiempo
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: task.isTimerRunning
                            ? AppTheme.productivityHigh.withValues(alpha: 0.2)
                            : AppTheme.surfaceColor,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: task.isTimerRunning
                              ? AppTheme.productivityHigh
                              : Colors.white24,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        task.formattedTime,
                        style: TextStyle(
                          color: task.isTimerRunning
                              ? AppTheme.productivityHigh
                              : Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Botones de control
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Play/Pause
                        InkWell(
                          onTap: () {
                            if (task.isTimerRunning) {
                              provider.pauseTaskTimer(task.id);
                            } else {
                              provider.startTaskTimer(task.id);
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: task.isTimerRunning
                                  ? Colors.orange.withValues(alpha: 0.2)
                                  : AppTheme.productivityHigh.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: task.isTimerRunning
                                    ? Colors.orange
                                    : AppTheme.productivityHigh,
                                width: 1,
                              ),
                            ),
                            child: Icon(
                              task.isTimerRunning ? Icons.pause : Icons.play_arrow,
                              size: 16,
                              color: task.isTimerRunning
                                  ? Colors.orange
                                  : AppTheme.productivityHigh,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        // Reset (solo visible si hay tiempo acumulado)
                        if (task.accumulatedSeconds > 0 || task.isTimerRunning)
                          InkWell(
                            onTap: () => _showResetTimerDialog(context, provider, task),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.red.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Colors.red,
                                  width: 1,
                                ),
                              ),
                              child: const Icon(
                                Icons.refresh,
                                size: 16,
                                color: Colors.red,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                
                const SizedBox(width: 8),

                // Botón eliminar
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.white54,
                  ),
                  onPressed: () => _showDeleteDialog(context, provider, task),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showTaskDetailsDialog(BuildContext context, TaskProvider provider, Task task) {
    showDialog(
      context: context,
      builder: (context) => _TaskDetailsDialog(task: task, provider: provider),
    );
  }

  void _showDeleteDialog(BuildContext context, TaskProvider provider, Task task) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceColor,
        title: const Text('Eliminar Tarea', style: TextStyle(color: Colors.white)),
        content: Text(
          '¿Estás seguro de que quieres eliminar "${task.title}"?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              provider.deleteTask(task.id);
              Navigator.pop(context);
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showDeleteCompletedDialog(BuildContext context, TaskProvider provider) {
    final completedCount = provider.completedTasks.length;
    if (completedCount == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay tareas completadas para eliminar')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceColor,
        title: const Text('Eliminar Completadas', style: TextStyle(color: Colors.white)),
        content: Text(
          '¿Eliminar $completedCount tarea(s) completada(s)?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              provider.deleteCompletedTasks();
              Navigator.pop(context);
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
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

  String _getPriorityLabel(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.q1:
        return 'Q1';
      case TaskPriority.q2:
        return 'Q2';
      case TaskPriority.q3:
        return 'Q3';
      case TaskPriority.q4:
        return 'Q4';
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Hoy ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      return 'Ayer';
    } else if (difference.inDays < 7) {
      return 'Hace ${difference.inDays} días';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  void _showResetTimerDialog(BuildContext context, TaskProvider provider, Task task) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          '¿Resetear cronómetro?',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Tiempo actual: ${task.formattedTime}\n\nEsta acción eliminará todo el tiempo registrado.',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              provider.resetTaskTimer(task.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Cronómetro reseteado'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Resetear'),
          ),
        ],
      ),
    );
  }
}

// Dialog de detalles de tarea
class _TaskDetailsDialog extends StatefulWidget {
  final Task task;
  final TaskProvider provider;

  const _TaskDetailsDialog({
    required this.task,
    required this.provider,
  });

  @override
  State<_TaskDetailsDialog> createState() => _TaskDetailsDialogState();
}

class _TaskDetailsDialogState extends State<_TaskDetailsDialog> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _estimatedController;
  late TaskPriority _selectedPriority;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task.title);
    _descriptionController = TextEditingController(text: widget.task.description);
    _estimatedController = TextEditingController(
      text: widget.task.estimatedMinutes?.toString() ?? '',
    );
    _selectedPriority = widget.task.priority;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _estimatedController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.surfaceColor,
      title: const Text('Editar Tarea', style: TextStyle(color: Colors.white)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Título',
                labelStyle: TextStyle(color: Colors.white70),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white24),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: AppTheme.primaryPurple),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descriptionController,
              style: const TextStyle(color: Colors.white),
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Descripción',
                labelStyle: TextStyle(color: Colors.white70),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white24),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: AppTheme.primaryPurple),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _estimatedController,
              style: const TextStyle(color: Colors.white),
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Tiempo estimado (minutos)',
                labelStyle: TextStyle(color: Colors.white70),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white24),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: AppTheme.primaryPurple),
                ),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<TaskPriority>(
              initialValue: _selectedPriority,
              dropdownColor: AppTheme.surfaceColor,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Prioridad',
                labelStyle: TextStyle(color: Colors.white70),
              ),
              items: TaskPriority.values.map((priority) {
                return DropdownMenuItem(
                  value: priority,
                  child: Text(priority.label),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedPriority = value;
                  });
                }
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () {
            widget.task.title = _titleController.text;
            widget.task.description = _descriptionController.text;
            widget.task.priority = _selectedPriority;
            widget.task.estimatedMinutes = int.tryParse(_estimatedController.text);
            
            widget.provider.updateTask(widget.task);
            Navigator.pop(context);
          },
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
