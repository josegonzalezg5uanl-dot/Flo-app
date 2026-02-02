import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/productivity_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/productivity_card.dart';
import '../widgets/quick_actions_widget.dart';
import 'google_sheets_config_screen.dart';
import 'block_config_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductivityProvider>(
      builder: (context, provider, child) {
        final todayAverage = provider.getTodayAverage();
        final todayBlocks = provider.todayBlocks;
        final dateFormat = DateFormat('EEEE, dd MMMM', 'es_ES');

        return CustomScrollView(
          slivers: [
            // AppBar con gradiente
            SliverAppBar(
              expandedHeight: 120,
              pinned: true,
              actions: [
                IconButton(
                  icon: const Icon(Icons.schedule, color: Colors.white70),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const BlockConfigScreen(),
                      ),
                    );
                  },
                  tooltip: 'Configurar Bloques',
                ),
                IconButton(
                  icon: Icon(
                    provider.isSheetsConfigured
                        ? Icons.cloud_done
                        : Icons.cloud_off,
                    color: provider.isSheetsConfigured
                        ? AppTheme.productivityHigh
                        : Colors.white70,
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const GoogleSheetsConfigScreen(),
                      ),
                    );
                  },
                  tooltip: 'Configurar Google Sheets',
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                title: const Text(
                  'Dashboard',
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

            // Fecha actual
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  dateFormat.format(DateTime.now()),
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.white70,
                      ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),

            // Tarjeta de resumen del día
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Card(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: AppTheme.cardGradient,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Text(
                          'Promedio de Hoy',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            // Círculo de fondo con glow
                            Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    AppTheme.getProductivityColor(
                                            todayAverage.round())
                                        .withValues(alpha: 0.3),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                            // Número grande
                            Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppTheme.surfaceColor,
                                border: Border.all(
                                  color: AppTheme.getProductivityColor(
                                      todayAverage.round()),
                                  width: 4,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  todayAverage.toStringAsFixed(1),
                                  style: TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.getProductivityColor(
                                        todayAverage.round()),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '${todayBlocks.length} bloque(s) completado(s)',
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Widget de Acciones Rápidas
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: QuickActionsWidget(),
              ),
            ),

            // Título de bloques de hoy
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: Row(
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
                    Text(
                      'Bloques de Hoy',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
            ),

            // Lista de bloques del día
            if (todayBlocks.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 80,
                        color: Colors.white24,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'No hay bloques registrados hoy',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Presiona el botón + para agregar uno',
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
                    final block = todayBlocks[index];
                    return ProductivityCard(
                      block: block,
                      onDelete: () {
                        _showDeleteDialog(context, provider, block.id);
                      },
                    );
                  },
                  childCount: todayBlocks.length,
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
      BuildContext context, ProductivityProvider provider, String blockId) {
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
