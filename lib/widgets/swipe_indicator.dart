import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SwipeIndicator extends StatelessWidget {
  final int currentPage;
  final int totalPages;

  const SwipeIndicator({
    super.key,
    required this.currentPage,
    required this.totalPages,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icono de deslizar izquierda
          if (currentPage > 0)
            const Icon(
              Icons.chevron_left,
              color: Colors.white38,
              size: 20,
            ),
          
          const SizedBox(width: 8),
          
          // Indicadores de página
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(
              totalPages,
              (index) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: index == currentPage ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: index == currentPage
                      ? AppTheme.primaryPurple
                      : Colors.white24,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          
          const SizedBox(width: 8),
          
          // Icono de deslizar derecha
          if (currentPage < totalPages - 1)
            const Icon(
              Icons.chevron_right,
              color: Colors.white38,
              size: 20,
            ),
        ],
      ),
    );
  }
}
