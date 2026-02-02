import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/productivity_block.dart';
import '../models/task.dart';
import '../providers/productivity_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/star_rating.dart';
import '../widgets/energy_battery.dart';
import '../widgets/distraction_chips.dart';

class AddBlockScreen extends StatefulWidget {
  const AddBlockScreen({super.key});

  @override
  State<AddBlockScreen> createState() => _AddBlockScreenState();
}

class _AddBlockScreenState extends State<AddBlockScreen> {
  TimeBlock _selectedTimeBlock = TimeBlock.morning;
  int _productivityLevel = 3;
  FocusState _focusState = FocusState.none;
  EnergyLevel _energyLevel = EnergyLevel.medium;
  TaskPriority? _selectedQuadrant; // Cuadrante opcional
  final _achievementController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _achievementController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // AppBar con gradiente
          SliverAppBar(
            expandedHeight: 100,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                'Registrar Bloque',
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

          // Contenido del formulario
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Selección de Bloque Horario
                  _buildSection(
                    title: '⏰ Selección de Bloque',
                    icon: Icons.access_time,
                    child: Column(
                      children: TimeBlock.values.map((block) {
                        final isSelected = block == _selectedTimeBlock;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                _selectedTimeBlock = block;
                              });
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                gradient: isSelected
                                    ? AppTheme.primaryGradient
                                    : null,
                                color: !isSelected
                                    ? AppTheme.surfaceColor
                                    : null,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isSelected
                                      ? AppTheme.primaryPurple
                                      : Colors.white24,
                                  width: isSelected ? 2 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.schedule,
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.white70,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          block.name,
                                          style: TextStyle(
                                            color: isSelected
                                                ? Colors.white
                                                : Colors.white70,
                                            fontWeight: isSelected
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                            fontSize: 16,
                                          ),
                                        ),
                                        Text(
                                          block.label,
                                          style: TextStyle(
                                            color: isSelected
                                                ? Colors.white70
                                                : Colors.white54,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (isSelected)
                                    const Icon(
                                      Icons.check_circle,
                                      color: Colors.white,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Nivel de Productividad
                  _buildSection(
                    title: '⭐ Nivel de Productividad',
                    icon: Icons.trending_up,
                    child: Center(
                      child: StarRating(
                        rating: _productivityLevel,
                        onRatingChanged: (rating) {
                          setState(() {
                            _productivityLevel = rating;
                          });
                        },
                        size: 48,
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Estado de Enfoque
                  _buildSection(
                    title: '🎯 Estado de Enfoque',
                    icon: Icons.psychology,
                    child: DistractionChips(
                      selectedState: _focusState,
                      onStateChanged: (state) {
                        setState(() {
                          _focusState = state;
                        });
                      },
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Nivel de Energía
                  _buildSection(
                    title: '🔋 Nivel de Energía',
                    icon: Icons.bolt,
                    child: EnergyBattery(
                      level: _energyLevel,
                      onLevelChanged: (level) {
                        setState(() {
                          _energyLevel = level;
                        });
                      },
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Cuadrante de Eisenhower (Opcional)
                  _buildSection(
                    title: '📊 Cuadrante Eisenhower (Opcional)',
                    icon: Icons.grid_4x4,
                    child: _buildQuadrantSelector(),
                  ),

                  const SizedBox(height: 24),

                  // Logro Principal
                  _buildSection(
                    title: '🏆 Logro Principal',
                    icon: Icons.emoji_events,
                    child: TextField(
                      controller: _achievementController,
                      maxLines: 3,
                      maxLength: 200,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText:
                            'Describe tu logro más importante de este bloque...',
                        hintStyle: TextStyle(color: Colors.white38),
                        counterStyle: TextStyle(color: Colors.white54),
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Botón Guardar
                  ElevatedButton(
                    onPressed: _isSaving ? null : _saveBlock,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.save, size: 24),
                              SizedBox(width: 12),
                              Text(
                                'Guardar Bloque',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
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
                Icon(icon, color: AppTheme.primaryPurple),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Future<void> _saveBlock() async {
    final provider = Provider.of<ProductivityProvider>(context, listen: false);

    // Validar que no exista ya un bloque para esta fecha y hora
    if (provider.blockExists(DateTime.now(), _selectedTimeBlock)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Ya existe un registro para ${_selectedTimeBlock.name} de hoy',
          ),
          backgroundColor: AppTheme.productivityLow,
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final block = ProductivityBlock(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: DateTime.now(),
      timeBlock: _selectedTimeBlock,
      productivityLevel: _productivityLevel,
      focusState: _focusState,
      energyLevel: _energyLevel,
      mainAchievement: _achievementController.text.trim(),
      quadrant: _selectedQuadrant,
    );

    final success = await provider.saveBlock(block);

    setState(() {
      _isSaving = false;
    });

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('¡Bloque guardado exitosamente!'),
          backgroundColor: AppTheme.productivityHigh,
        ),
      );
      Navigator.pop(context);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error al guardar el bloque'),
          backgroundColor: AppTheme.productivityLow,
        ),
      );
    }
  }

  Widget _buildQuadrantSelector() {
    return Column(
      children: [
        Text(
          'Clasifica este bloque según su importancia y urgencia',
          style: TextStyle(color: Colors.white70, fontSize: 14),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.5,
          children: [
            _buildQuadrantCard(TaskPriority.q1),
            _buildQuadrantCard(TaskPriority.q2),
            _buildQuadrantCard(TaskPriority.q3),
            _buildQuadrantCard(TaskPriority.q4),
          ],
        ),
        if (_selectedQuadrant != null) ...[
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: () {
              setState(() {
                _selectedQuadrant = null;
              });
            },
            icon: const Icon(Icons.clear, size: 18),
            label: const Text('Limpiar selección'),
            style: TextButton.styleFrom(
              foregroundColor: Colors.white70,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildQuadrantCard(TaskPriority priority) {
    final isSelected = _selectedQuadrant == priority;
    final color = Color(priority.colorValue);

    return InkWell(
      onTap: () {
        setState(() {
          _selectedQuadrant = priority;
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.3) : AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : Colors.white24,
            width: isSelected ? 3 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                priority.shortLabel,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              priority.label.split(':')[1].trim(),
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white70,
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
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
}
