import 'package:flutter/material.dart';
import '../models/productivity_block.dart';
import '../theme/app_theme.dart';

class EnergyBattery extends StatelessWidget {
  final EnergyLevel level;
  final ValueChanged<EnergyLevel>? onLevelChanged;
  final bool interactive;
  final double size;

  const EnergyBattery({
    super.key,
    required this.level,
    this.onLevelChanged,
    this.interactive = true,
    this.size = 60,
  });

  Color _getColor() {
    switch (level) {
      case EnergyLevel.high:
        return AppTheme.energyHigh;
      case EnergyLevel.medium:
        return AppTheme.energyMedium;
      case EnergyLevel.low:
        return AppTheme.energyLow;
    }
  }

  IconData _getIcon() {
    switch (level) {
      case EnergyLevel.high:
        return Icons.battery_full;
      case EnergyLevel.medium:
        return Icons.battery_3_bar;
      case EnergyLevel.low:
        return Icons.battery_1_bar;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!interactive) {
      return _buildBatteryIcon();
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: EnergyLevel.values.map((energyLevel) {
        final isSelected = energyLevel == level;
        final color = _getColorForLevel(energyLevel);
        
        return GestureDetector(
          onTap: onLevelChanged != null
              ? () => onLevelChanged!(energyLevel)
              : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isSelected
                  ? color.withValues(alpha: 0.2)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected ? color : Colors.white24,
                width: 2,
              ),
            ),
            child: Column(
              children: [
                Icon(
                  _getIconForLevel(energyLevel),
                  size: size,
                  color: isSelected ? color : Colors.white54,
                  shadows: isSelected
                      ? [
                          Shadow(
                            color: color.withValues(alpha: 0.6),
                            blurRadius: 12,
                          ),
                        ]
                      : null,
                ),
                const SizedBox(height: 4),
                Text(
                  energyLevel.label,
                  style: TextStyle(
                    color: isSelected ? color : Colors.white54,
                    fontSize: 12,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildBatteryIcon() {
    return Icon(
      _getIcon(),
      size: size,
      color: _getColor(),
      shadows: [
        Shadow(
          color: _getColor().withValues(alpha: 0.6),
          blurRadius: 12,
        ),
      ],
    );
  }

  Color _getColorForLevel(EnergyLevel energyLevel) {
    switch (energyLevel) {
      case EnergyLevel.high:
        return AppTheme.energyHigh;
      case EnergyLevel.medium:
        return AppTheme.energyMedium;
      case EnergyLevel.low:
        return AppTheme.energyLow;
    }
  }

  IconData _getIconForLevel(EnergyLevel energyLevel) {
    switch (energyLevel) {
      case EnergyLevel.high:
        return Icons.battery_full;
      case EnergyLevel.medium:
        return Icons.battery_3_bar;
      case EnergyLevel.low:
        return Icons.battery_1_bar;
    }
  }
}
