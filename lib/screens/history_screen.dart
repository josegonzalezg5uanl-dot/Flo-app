import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/productivity_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/productivity_card.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductivityProvider>(
      builder: (context, provider, child) {
        final last7DaysBlocks = provider.last7DaysBlocks;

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

            // Subtítulo
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Últimos 7 días',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.white70,
                      ),
                  textAlign: TextAlign.center,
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
                    children: const [
                      Icon(
                        Icons.history,
                        size: 80,
                        color: Colors.white24,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'No hay registros en los últimos 7 días',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Comienza a registrar tus bloques',
                        style: TextStyle(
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
                    final dailyAverage = provider.getDailyAverage(date);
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
                                          '${blocks.length} bloque(s)',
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
