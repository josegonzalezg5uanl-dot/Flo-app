import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../models/task.dart';
import '../theme/app_theme.dart';
import '../widgets/enhanced_task_division_dialog.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (context, provider, child) {
        final pendingTasks = provider.pendingTasks;
        
        return CustomScrollView(
          slivers: [
            // AppBar con gradiente
            SliverAppBar(
              expandedHeight: 100,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                title: const Text(
                  'Avances',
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

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Estadísticas generales
                    _buildOverallStats(provider),
                    
                    const SizedBox(height: 24),
                    
                    // Tareas activas con cronómetro
                    if (provider.tasksWithActiveTimer.isNotEmpty) ...[
                      const Text(
                        '⏱️ Tareas en Progreso',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...provider.tasksWithActiveTimer.map(
                        (task) => _buildActiveTaskCard(context, provider, task),
                      ),
                      const SizedBox(height: 24),
                    ],
                    
                    // Todas las tareas pendientes
                    const Text(
                      '📊 Todas las Tareas',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),

            // Lista de tareas con progreso
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final task = pendingTasks[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: _buildProgressCard(context, provider, task),
                  );
                },
                childCount: pendingTasks.length,
              ),
            ),

            const SliverToBoxAdapter(
              child: SizedBox(height: 100),
            ),
          ],
        );
      },
    );
  }

  Widget _buildOverallStats(TaskProvider provider) {
    final stats = provider.stats;
    final total = stats['total'] as int;
    final completed = stats['completed'] as int;
    final pending = stats['pending'] as int;
    final percentage = total > 0 ? (completed / total * 100).round() : 0;

    return Card(
      child: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.cardGradient,
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatColumn('Total', total.toString(), AppTheme.primaryBlue),
                _buildStatColumn('Completadas', completed.toString(), AppTheme.productivityHigh),
                _buildStatColumn('Pendientes', pending.toString(), Colors.orange),
              ],
            ),
            const SizedBox(height: 20),
            // Barra de progreso general
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Progreso General',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '$percentage%',
                      style: TextStyle(
                        color: AppTheme.productivityHigh,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: percentage / 100,
                    minHeight: 12,
                    backgroundColor: AppTheme.surfaceColor,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppTheme.productivityHigh,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatColumn(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  Widget _buildActiveTaskCard(BuildContext context, TaskProvider provider, Task task) {
    final color = Color(task.priority.colorValue);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              color.withValues(alpha: 0.2),
              AppTheme.cardBackground,
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: color.withValues(alpha: 0.5),
            width: 2,
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    task.priority.shortLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.play_circle, color: Colors.green, size: 20),
                const SizedBox(width: 4),
                const Text(
                  'EN PROGRESO',
                  style: TextStyle(
                    color: Colors.green,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              task.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.timer, color: Colors.white70, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      task.formattedTime,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.pause_circle, color: Colors.orange),
                      onPressed: () => provider.pauseTaskTimer(task.id),
                      iconSize: 32,
                    ),
                    IconButton(
                      icon: const Icon(Icons.stop_circle, color: Colors.red),
                      onPressed: () => _showStopDialog(context, provider, task),
                      iconSize: 32,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressCard(BuildContext context, TaskProvider provider, Task task) {
    final color = Color(task.priority.colorValue);
    final subtasks = provider.getSubtasks(task.id);
    final autoProgress = subtasks.isNotEmpty
        ? provider.calculateAutoProgress(task.id)
        : task.progressPercentage;

    return Card(
      child: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.cardGradient,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: color.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: color, width: 1),
                  ),
                  child: Text(
                    task.priority.shortLabel,
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    task.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Barra de progreso
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Progreso',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            '$autoProgress%',
                            style: TextStyle(
                              color: _getProgressColor(autoProgress),
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: autoProgress / 100,
                          minHeight: 8,
                          backgroundColor: AppTheme.surfaceColor,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            _getProgressColor(autoProgress),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Ajustar progreso manualmente
                if (subtasks.isEmpty)
                  PopupMenuButton<int>(
                    icon: const Icon(Icons.edit, color: Colors.white70, size: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    color: AppTheme.cardBackground,
                    itemBuilder: (context) => [
                      for (int i = 0; i <= 100; i += 25)
                        PopupMenuItem(
                          value: i,
                          child: Text(
                            '$i%',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                    ],
                    onSelected: (value) {
                      provider.updateTaskProgress(task.id, value);
                    },
                  ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Información adicional
            Row(
              children: [
                // Tiempo trabajado
                Row(
                  children: [
                    Icon(Icons.timer, size: 16, color: Colors.white54),
                    const SizedBox(width: 4),
                    Text(
                      task.formattedTime,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(width: 16),
                
                // Subtareas
                if (subtasks.isNotEmpty) ...[
                  Row(
                    children: [
                      Icon(Icons.list, size: 16, color: Colors.white54),
                      const SizedBox(width: 4),
                      Text(
                        '${subtasks.where((t) => t.isCompleted).length}/${subtasks.length}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
                
                const Spacer(),
                
                // Botón para ver subtareas
                if (subtasks.isNotEmpty)
                  TextButton.icon(
                    icon: const Icon(Icons.visibility, size: 16),
                    label: const Text('Ver'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.primaryBlue,
                    ),
                    onPressed: () => _showSubtasksDialog(context, provider, task),
                  ),
                  
                // Botón para generar subtareas
                if (subtasks.isEmpty)
                  TextButton.icon(
                    icon: const Icon(Icons.auto_awesome, size: 16),
                    label: const Text('Dividir'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.primaryBlue,
                    ),
                    onPressed: () => _showGenerateSubtasksDialog(context, provider, task),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getProgressColor(int progress) {
    if (progress >= 75) return AppTheme.productivityHigh;
    if (progress >= 50) return Colors.green;
    if (progress >= 25) return Colors.orange;
    return Colors.red;
  }

  void _showStopDialog(BuildContext context, TaskProvider provider, Task task) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          '¿Detener cronómetro?',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Tiempo total: ${task.formattedTime}',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              provider.pauseTaskTimer(task.id);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
            ),
            child: const Text('Detener'),
          ),
        ],
      ),
    );
  }

  void _showSubtasksDialog(BuildContext context, TaskProvider provider, Task parentTask) {
    final subtasks = provider.getSubtasks(parentTask.id);
    
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: AppTheme.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.list_alt,
                      color: AppTheme.primaryBlue,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Subtareas',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          parentTask.title,
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 13,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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
              
              const SizedBox(height: 20),
              
              // Estadísticas
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceColor.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem(
                      Icons.check_circle,
                      '${subtasks.where((t) => t.isCompleted).length}',
                      'Completadas',
                      AppTheme.productivityHigh,
                    ),
                    _buildStatItem(
                      Icons.pending,
                      '${subtasks.where((t) => !t.isCompleted).length}',
                      'Pendientes',
                      Colors.orange,
                    ),
                    _buildStatItem(
                      Icons.schedule,
                      '${subtasks.fold<int>(0, (sum, t) => sum + (t.predictedMinutes ?? 0))} min',
                      'Tiempo total',
                      Colors.blue,
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Lista de subtareas
              Expanded(
                child: subtasks.isEmpty
                    ? const Center(
                        child: Text(
                          'No hay subtareas aún',
                          style: TextStyle(color: Colors.white54),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        itemCount: subtasks.length,
                        itemBuilder: (context, index) {
                          final subtask = subtasks[index];
                          return _buildEnhancedSubtaskCard(subtask, provider);
                        },
                      ),
              ),
              
              // Botón cerrar
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Cerrar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildStatItem(IconData icon, String value, String label, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
  
  Widget _buildEnhancedSubtaskCard(Task subtask, TaskProvider provider) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: subtask.isCompleted
              ? AppTheme.productivityHigh.withValues(alpha: 0.5)
              : Colors.white12,
        ),
      ),
      child: Theme(
        data: ThemeData(
          unselectedWidgetColor: Colors.white54,
        ),
        child: CheckboxListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  subtask.title,
                  style: TextStyle(
                    color: subtask.isCompleted ? Colors.white54 : Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    decoration: subtask.isCompleted
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
              ),
              // Dificultad badge
              if (subtask.difficultyLevel != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getDifficultyColor(subtask.difficultyLevel!).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    subtask.difficultyLevel!,
                    style: TextStyle(
                      color: _getDifficultyColor(subtask.difficultyLevel!),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (subtask.description.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  subtask.description,
                  style: const TextStyle(
                    color: Colors.white38,
                    fontSize: 12,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              
              const SizedBox(height: 8),
              
              // Tiempo predicho
              if (subtask.predictedMinutes != null)
                Row(
                  children: [
                    const Icon(Icons.timer_outlined, size: 14, color: Colors.blue),
                    const SizedBox(width: 4),
                    Text(
                      '~${subtask.predictedMinutes} min',
                      style: const TextStyle(
                        color: Colors.blue,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              
              // Herramientas recomendadas
              if (subtask.recommendedTools.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: subtask.recommendedTools.take(3).map((tool) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryBlue.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: AppTheme.primaryBlue.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.build_circle,
                            size: 12,
                            color: AppTheme.primaryBlue,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            tool,
                            style: const TextStyle(
                              color: AppTheme.primaryBlue,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                if (subtask.recommendedTools.length > 3)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '+${subtask.recommendedTools.length - 3} más',
                      style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 10,
                      ),
                    ),
                  ),
              ],
            ],
          ),
          value: subtask.isCompleted,
          onChanged: (value) {
            provider.toggleTaskCompletion(subtask.id);
          },
          activeColor: AppTheme.productivityHigh,
          checkColor: Colors.white,
        ),
      ),
    );
  }
  
  Color _getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'fácil':
      case 'facil':
        return Colors.green;
      case 'media':
        return Colors.orange;
      case 'difícil':
      case 'dificil':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _showGenerateSubtasksDialog(BuildContext context, TaskProvider provider, Task task) {
    showDialog(
      context: context,
      builder: (context) => EnhancedTaskDivisionDialog(
        task: task,
        provider: provider,
      ),
    );
  }
}
