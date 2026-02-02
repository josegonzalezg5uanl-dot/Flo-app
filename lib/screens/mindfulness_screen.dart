import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'dart:math';

class MindfulnessScreen extends StatefulWidget {
  const MindfulnessScreen({super.key});

  @override
  State<MindfulnessScreen> createState() => _MindfulnessScreenState();
}

class _MindfulnessScreenState extends State<MindfulnessScreen> {
  int _selectedTab = 0;
  final _random = Random();

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // AppBar con gradiente
        SliverAppBar(
          expandedHeight: 100,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            title: const Text(
              'Mindfulness',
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
                // Tabs
                _buildTabs(),
                
                const SizedBox(height: 24),
                
                // Contenido según tab seleccionado
                if (_selectedTab == 0)
                  _buildAntiProcrastinationContent()
                else if (_selectedTab == 1)
                  _buildADHDContent()
                else
                  _buildBreathingExercises(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTabs() {
    return Card(
      child: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.cardGradient,
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            Expanded(
              child: _buildTabButton(0, 'Anti-Procrastinación', Icons.psychology),
            ),
            Expanded(
              child: _buildTabButton(1, 'TDAH/Atención', Icons.bolt),
            ),
            Expanded(
              child: _buildTabButton(2, 'Respiración', Icons.air),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton(int index, String label, IconData icon) {
    final isSelected = _selectedTab == index;
    
    return InkWell(
      onTap: () {
        setState(() {
          _selectedTab = index;
        });
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          gradient: isSelected ? AppTheme.primaryGradient : null,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : Colors.white54,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white54,
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAntiProcrastinationContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('🎯 Estrategias Anti-Procrastinación'),
        
        const SizedBox(height: 12),
        
        // Consejo aleatorio del día
        _buildDailyTipCard(_antiProcrastinationTips[_random.nextInt(_antiProcrastinationTips.length)]),
        
        const SizedBox(height: 24),
        
        _buildSectionTitle('💡 Técnicas Prácticas'),
        
        const SizedBox(height: 12),
        
        ..._antiProcrastinationStrategies.map((strategy) =>
          _buildStrategyCard(strategy),
        ),
      ],
    );
  }

  Widget _buildADHDContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('⚡ Consejos para TDAH y Déficit de Atención'),
        
        const SizedBox(height: 12),
        
        // Consejo aleatorio del día
        _buildDailyTipCard(_adhdTips[_random.nextInt(_adhdTips.length)]),
        
        const SizedBox(height: 24),
        
        _buildSectionTitle('🧠 Estrategias de Enfoque'),
        
        const SizedBox(height: 12),
        
        ..._adhdStrategies.map((strategy) =>
          _buildStrategyCard(strategy),
        ),
      ],
    );
  }

  Widget _buildBreathingExercises() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('🧘 Ejercicios de Respiración'),
        
        const SizedBox(height: 12),
        
        const Text(
          'Estos ejercicios ayudan a reducir el estrés, mejorar la concentración y restaurar la calma mental.',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 14,
          ),
        ),
        
        const SizedBox(height: 16),
        
        ..._breathingExercises.map((exercise) =>
          _buildBreathingCard(exercise),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildDailyTipCard(Map<String, String> tip) {
    return Card(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppTheme.primaryPurple.withValues(alpha: 0.3),
              AppTheme.cardBackground,
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppTheme.primaryPurple.withValues(alpha: 0.5),
            width: 2,
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 24),
                const SizedBox(width: 8),
                const Text(
                  'Consejo del Día',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              tip['title']!,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              tip['description']!,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStrategyCard(Map<String, String> strategy) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.cardGradient,
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    strategy['icon']!,
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    strategy['title']!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              strategy['description']!,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBreathingCard(Map<String, dynamic> exercise) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              (exercise['color'] as Color).withValues(alpha: 0.2),
              AppTheme.cardBackground,
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: (exercise['color'] as Color).withValues(alpha: 0.5),
            width: 1,
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.air, color: exercise['color'], size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    exercise['title']!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: exercise['color'],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    exercise['duration']!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              exercise['description']!,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Pasos:',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...(exercise['steps'] as List<String>).asMap().entries.map((entry) =>
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: exercise['color'],
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${entry.key + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        entry.value,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============ DATA ============

  final List<Map<String, String>> _antiProcrastinationTips = [
    {
      'title': 'La Regla de los 2 Minutos',
      'description': 'Si algo toma menos de 2 minutos, hazlo ahora mismo. No lo pospongas para después.',
    },
    {
      'title': 'Comienza Pequeño',
      'description': 'No intentes hacer todo perfecto desde el inicio. Solo comienza con el primer paso, por pequeño que sea.',
    },
    {
      'title': 'Elimina Distracciones',
      'description': 'Apaga notificaciones, cierra pestañas innecesarias y crea un espacio libre de interrupciones.',
    },
    {
      'title': 'Recompénsate',
      'description': 'Después de completar una tarea, date una pequeña recompensa. Esto refuerza el hábito positivo.',
    },
  ];

  final List<Map<String, String>> _antiProcrastinationStrategies = [
    {
      'icon': '🍅',
      'title': 'Técnica Pomodoro',
      'description': 'Trabaja 25 minutos intensamente, descansa 5 minutos. Después de 4 sesiones, toma un descanso más largo de 15-30 minutos.',
    },
    {
      'icon': '🐸',
      'title': 'Eat The Frog',
      'description': 'Haz primero la tarea más difícil o menos agradable del día. Una vez completada, todo lo demás parecerá más fácil.',
    },
    {
      'icon': '⏰',
      'title': 'Time Boxing',
      'description': 'Asigna un bloque de tiempo específico para cada tarea. No importa si no terminas, cuando se acabe el tiempo, pasa a la siguiente.',
    },
    {
      'icon': '🎯',
      'title': 'Clarifica el Resultado',
      'description': 'Define exactamente qué resultado quieres lograr. Una meta específica es mucho más motivante que una vaga.',
    },
    {
      'icon': '📝',
      'title': 'Divide y Vencerás',
      'description': 'Rompe tareas grandes en pasos pequeños y manejables. Completar mini-objetivos genera momentum.',
    },
  ];

  final List<Map<String, String>> _adhdTips = [
    {
      'title': 'Listas Visuales',
      'description': 'Usa listas de verificación visuales con colores. El cerebro TDAH responde mejor a estímulos visuales.',
    },
    {
      'title': 'Movimiento Regular',
      'description': 'Toma descansos activos cada 20-30 minutos. Caminar, estirarse o saltar ayuda a regular la atención.',
    },
    {
      'title': 'Una Cosa a la Vez',
      'description': 'Evita el multitasking. Enfócate en UNA sola tarea hasta completarla o alcanzar un punto de pausa natural.',
    },
    {
      'title': 'Ambiente Estructurado',
      'description': 'Crea rutinas consistentes y un espacio de trabajo organizado. La estructura externa compensa la interna.',
    },
  ];

  final List<Map<String, String>> _adhdStrategies = [
    {
      'icon': '⏱️',
      'title': 'Timers Visuales',
      'description': 'Usa cronómetros visuales que muestren el tiempo que queda. Esto ayuda a mantener la conciencia temporal.',
    },
    {
      'icon': '🔔',
      'title': 'Alarmas de Transición',
      'description': 'Programa alarmas antes de cambiar de actividad. Da 5-10 minutos de aviso para preparar la mente.',
    },
    {
      'icon': '🎵',
      'title': 'Música de Enfoque',
      'description': 'Usa música ambiental, white noise o binaural beats. Puede ayudar a bloquear distracciones y mejorar la concentración.',
    },
    {
      'icon': '✅',
      'title': 'Recompensas Inmediatas',
      'description': 'El cerebro TDAH necesita recompensas más frecuentes. Celebra cada pequeño logro con algo que disfrutes.',
    },
    {
      'icon': '🔄',
      'title': 'Cambio de Actividades',
      'description': 'Alterna entre tareas que requieren diferente tipo de atención. Esto previene el agotamiento mental.',
    },
    {
      'icon': '📱',
      'title': 'Apps de Bloqueo',
      'description': 'Usa aplicaciones que bloqueen redes sociales y sitios distractores durante periodos de trabajo.',
    },
  ];

  final List<Map<String, dynamic>> _breathingExercises = [
    {
      'title': 'Respiración 4-7-8',
      'description': 'Técnica calmante ideal para reducir ansiedad y preparar para dormir.',
      'duration': '5 min',
      'color': Colors.blue,
      'steps': [
        'Inhala por la nariz contando hasta 4',
        'Retén la respiración contando hasta 7',
        'Exhala por la boca contando hasta 8',
        'Repite 4-8 veces',
      ],
    },
    {
      'title': 'Respiración Cuadrada',
      'description': 'Equilibra el sistema nervioso y mejora la concentración.',
      'duration': '3-5 min',
      'color': Colors.green,
      'steps': [
        'Inhala contando hasta 4',
        'Retén contando hasta 4',
        'Exhala contando hasta 4',
        'Pausa contando hasta 4',
        'Repite el ciclo',
      ],
    },
    {
      'title': 'Respiración Energizante',
      'description': 'Aumenta energía y claridad mental rápidamente.',
      'duration': '2 min',
      'color': Colors.orange,
      'steps': [
        'Inhala profundo y rápido por la nariz',
        'Exhala vigorosamente por la boca',
        'Repite 20-30 respiraciones rápidas',
        'Termina con 3 respiraciones lentas y profundas',
      ],
    },
    {
      'title': 'Respiración Abdominal',
      'description': 'Reduce estrés y activa el sistema parasimpático.',
      'duration': '5-10 min',
      'color': Colors.purple,
      'steps': [
        'Coloca una mano en el abdomen',
        'Inhala lentamente expandiendo el abdomen',
        'Exhala lentamente contrayendo el abdomen',
        'Mantén el pecho relativamente quieto',
        'Continúa con respiraciones lentas y profundas',
      ],
    },
  ];
}
