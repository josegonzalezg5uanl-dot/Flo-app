import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../providers/productivity_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/productivity_card.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  TaskPriority? _selectedQuadrant;

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductivityProvider>(
      builder: (context, provider, child) {
        var last7DaysBlocks = provider.last7DaysBlocks;

        // Filtrar por cuadrante si está seleccionado
        if (_selectedQuadrant != null) {
          last7DaysBlocks = last7DaysBlocks
              .where((block) => block.quadrant == _selectedQuadrant)
              .toList();
        }

        // Agrupar bloques por día
        final Map<String, List<dynamic>> blocksByDay = {};
        for (var block in last7DaysBlocks) {
          final dateKey = block.dateKey;
          if (!blocksByDay.containsKey(dateKey)) {
            blocksByDay[dateKey] = [];
          }
          blocksByDay[dateKey]!.add(block);
        }

        // Obtener las fechas ordenadas
        final sortedDates = blocksByDay.keys.toList()
          ..sort((a, b) => b.compareTo(a));

        return CustomScrollView(
          slivers: [
            // AppBar con gradiente
            SliverAppBar(
              expandedHeight: 100,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                title: const Text(
                  'Historial',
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

            // Subtítulo y filtros
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      'Últimos 7 días',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Colors.white70,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    _buildQuadrantFilter(),
                  ],
                ),
              ),
            ),

            // Lista de días y bloques
            if (sortedDates.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.filter_list_off,
                        size: 80,
                        color: Colors.white24,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _selectedQuadrant == null
                            ? 'No hay registros en los últimos 7 días'
                            : 'No hay bloques ${_selectedQuadrant!.shortLabel}',
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _selectedQuadrant == null
                            ? 'Comienza a registrar tus bloques'
                            : 'Intenta con otro cuadrante',
                        style: const TextStyle(
                          color: Colors.white38,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final dateKey = sortedDates[index];
                    final blocks = blocksByDay[dateKey]!;
                    final date = blocks[0].date;
                    final dailyAverage = _calculateAverage(blocks);
                    final dateFormat = DateFormat('EEEE, dd MMM', 'es_ES');

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Encabezado del día
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                          child: Card(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppTheme.getProductivityColor(
                                            dailyAverage.round())
                                        .withValues(alpha: 0.3),
                                    AppTheme.cardBackground,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          dateFormat.format(date),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${blocks.length} bloque(s)${_selectedQuadrant != null ? ' · ${_selectedQuadrant!.shortLabel}' : ''}',
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppTheme.surfaceColor,
                                      border: Border.all(
                                        color: AppTheme.getProductivityColor(
                                            dailyAverage.round()),
                                        width: 3,
                                      ),
                                    ),
                                    child: Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            dailyAverage.toStringAsFixed(1),
                                            style: TextStyle(
                                              fontSize: 24,
                                              fontWeight: FontWeight.bold,
                                              color: AppTheme
                                                  .getProductivityColor(
                                                      dailyAverage.round()),
                                            ),
                                          ),
                                          const Text(
                                            'promedio',
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: Colors.white54,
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

                        // Bloques del día
                        ...blocks.map((block) => ProductivityCard(
                              block: block,
                              onDelete: () {
                                _showDeleteDialog(
                                    context, provider, block.id);
                              },
                            )),

                        const SizedBox(height: 8),
                      ],
                    );
                  },
                  childCount: sortedDates.length,
                ),
              ),

            // Espaciado inferior
            const SliverToBoxAdapter(
              child: SizedBox(height: 100),
            ),
          ],
        );
      },
    );
  }

  Widget _buildQuadrantFilter() {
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
            Row(
              children: const [
                Icon(Icons.filter_list, color: Colors.white70, size: 20),
                SizedBox(width: 8),
                Text(
                  'Filtrar por Cuadrante',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildFilterChip(null, 'Todos', Icons.all_inclusive),
                _buildFilterChip(TaskPriority.q1, 'Q1', Icons.priority_high),
                _buildFilterChip(TaskPriority.q2, 'Q2', Icons.trending_up),
                _buildFilterChip(TaskPriority.q3, 'Q3', Icons.notifications_active),
                _buildFilterChip(TaskPriority.q4, 'Q4', Icons.low_priority),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(TaskPriority? quadrant, String label, IconData icon) {
    final isSelected = _selectedQuadrant == quadrant;
    final color = quadrant != null
        ? Color(quadrant.colorValue)
        : AppTheme.primaryPurple;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedQuadrant = quadrant;
        });
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.3) : AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : Colors.white24,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? color : Colors.white70,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white70,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _calculateAverage(List<dynamic> blocks) {
    if (blocks.isEmpty) return 0.0;
    final sum = blocks.fold<int>(0, (sum, block) => sum + (block.productivityLevel as int));
    return sum / blocks.length;
  }

  void _showDeleteDialog(
      BuildContext context, provider, String blockId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          '¿Eliminar bloque?',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Esta acción no se puede deshacer',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              provider.deleteBlock(blockId);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Bloque eliminado'),
                  backgroundColor: AppTheme.productivityLow,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.productivityLow,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}
