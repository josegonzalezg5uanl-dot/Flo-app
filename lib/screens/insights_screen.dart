import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/productivity_provider.dart';
import '../models/productivity_block.dart';
import '../theme/app_theme.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductivityProvider>(
      builder: (context, provider, child) {
        final mostProductiveBlock = provider.getMostProductiveTimeBlock();
        final averagesByBlock = provider.getAveragesByTimeBlock();
        final mostCommonDistraction = provider.getMostCommonDistraction();
        final allBlocks = provider.allBlocks;

        return CustomScrollView(
          slivers: [
            // AppBar con gradiente
            SliverAppBar(
              expandedHeight: 100,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                title: const Text(
                  'Insights',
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

            if (allBlocks.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(
                        Icons.insights,
                        size: 80,
                        color: Colors.white24,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'No hay datos suficientes',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Registra más bloques para ver tus insights',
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
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Bloque más productivo
                      if (mostProductiveBlock != null)
                        _buildInsightCard(
                          context: context,
                          icon: Icons.emoji_events,
                          iconColor: Colors.amber,
                          title: 'Tu Mejor Momento',
                          content: Column(
                            children: [
                              Text(
                                mostProductiveBlock.name,
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                mostProductiveBlock.label,
                                style: const TextStyle(
                                  fontSize: 18,
                                  color: Colors.white70,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppTheme.productivityHigh
                                      .withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  'Este es tu bloque horario más productivo en promedio',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppTheme.productivityHigh,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 16),

                      // Gráfico de productividad por bloque
                      _buildInsightCard(
                        context: context,
                        icon: Icons.bar_chart,
                        iconColor: AppTheme.primaryBlue,
                        title: 'Productividad por Bloque',
                        content: SizedBox(
                          height: 250,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: BarChart(
                              BarChartData(
                                alignment: BarChartAlignment.spaceAround,
                                maxY: 5,
                                barTouchData: BarTouchData(enabled: false),
                                titlesData: FlTitlesData(
                                  show: true,
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget: (value, meta) {
                                        final blocks = TimeBlock.values;
                                        if (value.toInt() >= 0 &&
                                            value.toInt() < blocks.length) {
                                          return Padding(
                                            padding:
                                                const EdgeInsets.only(top: 8),
                                            child: Text(
                                              blocks[value.toInt()].name,
                                              style: const TextStyle(
                                                color: Colors.white70,
                                                fontSize: 12,
                                              ),
                                            ),
                                          );
                                        }
                                        return const SizedBox.shrink();
                                      },
                                    ),
                                  ),
                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 30,
                                      getTitlesWidget: (value, meta) {
                                        return Text(
                                          value.toInt().toString(),
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 12,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  topTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  rightTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                ),
                                gridData: FlGridData(
                                  show: true,
                                  drawVerticalLine: false,
                                  getDrawingHorizontalLine: (value) {
                                    return FlLine(
                                      color: Colors.white12,
                                      strokeWidth: 1,
                                    );
                                  },
                                ),
                                borderData: FlBorderData(show: false),
                                barGroups: _buildBarGroups(averagesByBlock),
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Distracción más común
                      if (mostCommonDistraction != null)
                        _buildInsightCard(
                          context: context,
                          icon: Icons.warning_amber_rounded,
                          iconColor: AppTheme.productivityMedium,
                          title: 'Principal Distracción',
                          content: Column(
                            children: [
                              Icon(
                                _getDistractionIcon(mostCommonDistraction),
                                size: 64,
                                color: _getDistractionColor(
                                    mostCommonDistraction),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                mostCommonDistraction.label,
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: _getDistractionColor(
                                      mostCommonDistraction),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: _getDistractionColor(
                                          mostCommonDistraction)
                                      .withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'Esta es tu distracción más frecuente. Intenta reducirla.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: _getDistractionColor(
                                        mostCommonDistraction),
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 16),

                      // Estadísticas generales
                      _buildInsightCard(
                        context: context,
                        icon: Icons.analytics,
                        iconColor: AppTheme.primaryPurple,
                        title: 'Estadísticas Generales',
                        content: Column(
                          children: [
                            _buildStatRow(
                              'Total de Bloques',
                              allBlocks.length.toString(),
                              Icons.check_circle,
                              AppTheme.productivityHigh,
                            ),
                            const Divider(color: Colors.white24),
                            _buildStatRow(
                              'Promedio Global',
                              _calculateOverallAverage(allBlocks)
                                  .toStringAsFixed(1),
                              Icons.star,
                              AppTheme.productivityMedium,
                            ),
                            const Divider(color: Colors.white24),
                            _buildStatRow(
                              'Bloques de Alta Productividad',
                              allBlocks
                                  .where((b) => b.productivityLevel >= 4)
                                  .length
                                  .toString(),
                              Icons.trending_up,
                              AppTheme.productivityHigh,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildInsightCard({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String title,
    required Widget content,
  }) {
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
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: iconColor, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            content,
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(
      String label, String value, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  List<BarChartGroupData> _buildBarGroups(Map<TimeBlock, double> averages) {
    return TimeBlock.values.asMap().entries.map((entry) {
      final index = entry.key;
      final block = entry.value;
      final average = averages[block] ?? 0.0;
      
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: average,
            gradient: LinearGradient(
              colors: [
                AppTheme.getProductivityColor(average.round()),
                AppTheme.getProductivityColor(average.round())
                    .withValues(alpha: 0.6),
              ],
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
            ),
            width: 40,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(8),
            ),
          ),
        ],
      );
    }).toList();
  }

  IconData _getDistractionIcon(FocusState state) {
    switch (state) {
      case FocusState.socialMedia:
        return Icons.phone_android;
      case FocusState.interruptions:
        return Icons.notifications_active;
      case FocusState.fatigue:
        return Icons.sentiment_dissatisfied;
      default:
        return Icons.check_circle;
    }
  }

  Color _getDistractionColor(FocusState state) {
    switch (state) {
      case FocusState.socialMedia:
        return AppTheme.distractionSocial;
      case FocusState.interruptions:
        return AppTheme.distractionInterruptions;
      case FocusState.fatigue:
        return AppTheme.distractionFatigue;
      default:
        return AppTheme.distractionNone;
    }
  }

  double _calculateOverallAverage(List<dynamic> blocks) {
    if (blocks.isEmpty) return 0.0;
    final sum = blocks.fold<int>(
        0, (sum, block) => sum + (block.productivityLevel as int));
    return sum / blocks.length;
  }
}
