import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math' as math;
import '../providers/pomodoro_provider.dart';
import '../models/pomodoro_session.dart';
import '../models/task.dart';
import '../theme/app_theme.dart';

class PomodoroScreen extends StatelessWidget {
  const PomodoroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PomodoroProvider>(
      builder: (context, provider, child) {
        return CustomScrollView(
          slivers: [
            // AppBar con gradiente
            SliverAppBar(
              expandedHeight: 100,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                title: const Text(
                  'Cronómetro',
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
                  children: [
                    // Estadísticas del día
                    _buildTodayStats(context, provider),

                    const SizedBox(height: 24),

                    // Configurador de tiempo personalizado
                    if (!provider.isRunning)
                      _buildTimeConfigurator(context, provider),

                    if (!provider.isRunning)
                      const SizedBox(height: 24),

                    // Timer circular principal
                    _buildCircularTimer(context, provider),

                    const SizedBox(height: 24),

                    // Selector de Prioridad (Matriz de Eisenhower)
                    if (provider.currentType == PomodoroType.work && !provider.isRunning)
                      _buildPrioritySelector(context, provider),

                    if (provider.currentType == PomodoroType.work && !provider.isRunning)
                      const SizedBox(height: 24),

                    // Controles
                    _buildControls(context, provider),

                    const SizedBox(height: 32),

                    // Sesiones de hoy
                    _buildTodaySessions(context, provider),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTimeConfigurator(BuildContext context, PomodoroProvider provider) {
    return Card(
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
                  'Configurar Duración',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Personaliza el tiempo de trabajo',
              style: TextStyle(
                fontSize: 12,
                color: Colors.white54,
              ),
            ),
            const SizedBox(height: 16),
            
            // Presets rápidos
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildPresetButton(context, provider, 15, '15 min'),
                _buildPresetButton(context, provider, 25, '25 min'),
                _buildPresetButton(context, provider, 30, '30 min'),
                _buildPresetButton(context, provider, 45, '45 min'),
                _buildPresetButton(context, provider, 60, '60 min'),
                _buildPresetButton(context, provider, 90, '90 min'),
              ],
            ),
            
            const SizedBox(height: 16),
            const Divider(color: Colors.white24),
            const SizedBox(height: 16),
            
            // Configurador personalizado con slider
            Row(
              children: [
                const Icon(Icons.timer, color: Colors.white70, size: 20),
                const SizedBox(width: 8),
                Text(
                  provider.formattedInitialTime,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Slider(
              value: (provider.initialSeconds / 60).toDouble(),
              min: 1,
              max: 120,
              divisions: 119,
              activeColor: AppTheme.primaryPurple,
              inactiveColor: Colors.white24,
              label: '${(provider.initialSeconds / 60).round()} min',
              onChanged: (value) {
                provider.setDuration(value.round());
              },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '1 min',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white54,
                  ),
                ),
                Text(
                  '120 min',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPresetButton(BuildContext context, PomodoroProvider provider, int minutes, String label) {
    final isSelected = provider.initialSeconds == (minutes * 60);
    
    return InkWell(
      onTap: () => provider.setDuration(minutes),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: isSelected
              ? AppTheme.primaryGradient
              : null,
          color: !isSelected ? AppTheme.surfaceColor : null,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppTheme.primaryPurple : Colors.white24,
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

  Widget _buildTodayStats(BuildContext context, PomodoroProvider provider) {
    final stats = provider.getTodayStats();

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
              icon: Icons.check_circle,
              label: 'Completados',
              value: stats['workSessions'].toString(),
              color: AppTheme.productivityHigh,
            ),
            _buildStatItem(
              icon: Icons.timer,
              label: 'Minutos',
              value: stats['totalWorkTime'].toString(),
              color: AppTheme.primaryBlue,
            ),
            _buildStatItem(
              icon: Icons.local_fire_department,
              label: 'Racha',
              value: '${stats['streak']} días',
              color: Colors.orange,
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

  Widget _buildCircularTimer(BuildContext context, PomodoroProvider provider) {
    return Card(
      child: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.cardGradient,
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.all(32),
        child: Center(
          child: SizedBox(
            width: 280,
            height: 280,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Círculo de progreso
                CustomPaint(
                  size: const Size(280, 280),
                  painter: CircularProgressPainter(
                    progress: provider.progress,
                    color: _getColorForType(provider.currentType),
                  ),
                ),

                // Tiempo restante
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      provider.formattedTime,
                      style: const TextStyle(
                        fontSize: 64,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            _getColorForType(provider.currentType)
                                .withValues(alpha: 0.6),
                            _getColorForType(provider.currentType)
                                .withValues(alpha: 0.3),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        provider.currentType.label,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPrioritySelector(BuildContext context, PomodoroProvider provider) {
    return Card(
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
                  'Prioridad de la Tarea',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Matriz de Eisenhower',
              style: TextStyle(
                fontSize: 12,
                color: Colors.white54,
              ),
            ),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.8,
              children: TaskPriority.values.map((priority) {
                final isSelected = provider.selectedPriority == priority;
                return _buildPriorityCard(
                  priority: priority,
                  isSelected: isSelected,
                  onTap: () => provider.setPriority(priority),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriorityCard({
    required TaskPriority priority,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final color = _getColorForPriority(priority);
    final icon = _getIconForPriority(priority);
    final label = _getLabelForPriority(priority);
    final description = _getDescriptionForPriority(priority);

    return InkWell(
      onTap: onTap,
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
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: isSelected ? Colors.white : Colors.white54,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.white70,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: TextStyle(
                color: isSelected ? Colors.white70 : Colors.white38,
                fontSize: 10,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControls(BuildContext context, PomodoroProvider provider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Botón Reset
        if (provider.isRunning || provider.remainingSeconds != provider.initialSeconds)
          _buildControlButton(
            icon: Icons.refresh,
            label: 'Reset',
            color: AppTheme.productivityLow,
            onPressed: provider.reset,
          ),

        const SizedBox(width: 16),

        // Botón principal (Play/Pause)
        _buildControlButton(
          icon: provider.isRunning ? Icons.pause : Icons.play_arrow,
          label: provider.isRunning ? 'Pausar' : 'Iniciar',
          color: AppTheme.primaryPurple,
          onPressed: provider.isRunning ? provider.pause : provider.start,
          isLarge: true,
        ),

        const SizedBox(width: 16),

        // Botón Guardar (cuando está pausado o completado)
        if (!provider.isRunning && provider.remainingSeconds != provider.initialSeconds)
          _buildControlButton(
            icon: Icons.save,
            label: 'Guardar',
            color: AppTheme.productivityHigh,
            onPressed: () => provider.saveCurrentSession(completed: true),
          ),
      ],
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
    bool isLarge = false,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: EdgeInsets.all(isLarge ? 24 : 16),
        shape: const CircleBorder(),
      ),
      child: Icon(
        icon,
        size: isLarge ? 48 : 32,
        color: Colors.white,
      ),
    );
  }

  Widget _buildTodaySessions(BuildContext context, PomodoroProvider provider) {
    final sessions = provider.todaySessions;

    if (sessions.isEmpty) {
      return Card(
        child: Container(
          decoration: BoxDecoration(
            gradient: AppTheme.cardGradient,
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.all(32),
          child: const Center(
            child: Column(
              children: [
                Icon(
                  Icons.timer_outlined,
                  size: 64,
                  color: Colors.white24,
                ),
                SizedBox(height: 16),
                Text(
                  'No hay sesiones hoy',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  '¡Configura tu tiempo e inicia!',
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Card(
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
                  'Sesiones de Hoy',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...sessions.take(5).map((session) => _buildSessionTile(session)),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionTile(PomodoroSession session) {
    final color = _getColorForType(session.type);
    final timeStr =
        '${session.startTime.hour.toString().padLeft(2, '0')}:${session.startTime.minute.toString().padLeft(2, '0')}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color, width: 2),
            ),
            child: Icon(
              _getIconForType(session.type),
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      session.type.label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    if (session.taskPriority != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: _getColorForPriority(session.taskPriority!)
                              .withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: _getColorForPriority(session.taskPriority!),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          _getLabelForPriority(session.taskPriority!).split(':')[0],
                          style: TextStyle(
                            color: _getColorForPriority(session.taskPriority!),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  '$timeStr • ${session.duration}m',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (session.completed)
            Icon(
              Icons.check_circle,
              color: AppTheme.productivityHigh,
              size: 20,
            ),
        ],
      ),
    );
  }

  Color _getColorForType(PomodoroType type) {
    switch (type) {
      case PomodoroType.work:
        return AppTheme.productivityHigh;
      case PomodoroType.shortBreak:
        return AppTheme.primaryBlue;
      case PomodoroType.longBreak:
        return AppTheme.primaryPurple;
    }
  }

  IconData _getIconForType(PomodoroType type) {
    switch (type) {
      case PomodoroType.work:
        return Icons.work;
      case PomodoroType.shortBreak:
        return Icons.coffee;
      case PomodoroType.longBreak:
        return Icons.beach_access;
    }
  }

  Color _getColorForPriority(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.q1:
        return const Color(0xFFFF4444); // Rojo
      case TaskPriority.q2:
        return const Color(0xFF4CAF50); // Verde
      case TaskPriority.q3:
        return const Color(0xFFFF9800); // Naranja
      case TaskPriority.q4:
        return const Color(0xFF2196F3); // Azul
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

  String _getLabelForPriority(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.q1:
        return 'Q1: Urgente';
      case TaskPriority.q2:
        return 'Q2: Planificar';
      case TaskPriority.q3:
        return 'Q3: Delegar';
      case TaskPriority.q4:
        return 'Q4: Eliminar';
    }
  }

  String _getDescriptionForPriority(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.q1:
        return 'Importante y Urgente';
      case TaskPriority.q2:
        return 'Importante, No Urgente';
      case TaskPriority.q3:
        return 'No Importante, Urgente';
      case TaskPriority.q4:
        return 'No Importante, No Urgente';
    }
  }
}

// Custom painter para el círculo de progreso
class CircularProgressPainter extends CustomPainter {
  final double progress;
  final Color color;

  CircularProgressPainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Círculo de fondo
    final bgPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12;

    canvas.drawCircle(center, radius - 6, bgPaint);

    // Círculo de progreso
    final progressPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          color,
          color.withValues(alpha: 0.6),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - 6),
      -math.pi / 2,
      2 * math.pi * (1 - progress),
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(CircularProgressPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
