import 'package:flutter/material.dart';
import '../models/productivity_block.dart';
import '../theme/app_theme.dart';

class DistractionChips extends StatelessWidget {
  final FocusState selectedState;
  final ValueChanged<FocusState>? onStateChanged;
  final bool interactive;

  const DistractionChips({
    super.key,
    required this.selectedState,
    this.onStateChanged,
    this.interactive = true,
  });

  Color _getColor(FocusState state) {
    switch (state) {
      case FocusState.none:
        return AppTheme.distractionNone;
      case FocusState.socialMedia:
        return AppTheme.distractionSocial;
      case FocusState.interruptions:
        return AppTheme.distractionInterruptions;
      case FocusState.fatigue:
        return AppTheme.distractionFatigue;
    }
  }

  IconData _getIcon(FocusState state) {
    switch (state) {
      case FocusState.none:
        return Icons.check_circle;
      case FocusState.socialMedia:
        return Icons.phone_android;
      case FocusState.interruptions:
        return Icons.notifications_active;
      case FocusState.fatigue:
        return Icons.sentiment_dissatisfied;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!interactive) {
      return _buildSingleChip(selectedState);
    }

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: FocusState.values.map((state) {
        final isSelected = state == selectedState;
        final color = _getColor(state);
        
        return GestureDetector(
          onTap: onStateChanged != null
              ? () => onStateChanged!(state)
              : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              gradient: isSelected
                  ? LinearGradient(
                      colors: [
                        color.withValues(alpha: 0.6),
                        color.withValues(alpha: 0.3),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              color: !isSelected ? AppTheme.surfaceColor : null,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected ? color : Colors.white24,
                width: isSelected ? 2 : 1,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: color.withValues(alpha: 0.4),
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _getIcon(state),
                  size: 20,
                  color: isSelected ? Colors.white : Colors.white70,
                ),
                const SizedBox(width: 8),
                Text(
                  state.label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.white70,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSingleChip(FocusState state) {
    final color = _getColor(state);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.6),
            color.withValues(alpha: 0.3),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 2),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.4),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getIcon(state),
            size: 20,
            color: Colors.white,
          ),
          const SizedBox(width: 8),
          Text(
            state.label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
