import 'package:flutter/material.dart';

class StarRating extends StatelessWidget {
  final int rating;
  final ValueChanged<int>? onRatingChanged;
  final double size;
  final Color activeColor;
  final bool interactive;

  const StarRating({
    super.key,
    required this.rating,
    this.onRatingChanged,
    this.size = 40,
    this.activeColor = const Color(0xFFFFC107),
    this.interactive = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final starIndex = index + 1;
        final isActive = starIndex <= rating;
        
        return GestureDetector(
          onTap: interactive && onRatingChanged != null
              ? () => onRatingChanged!(starIndex)
              : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                isActive ? Icons.star : Icons.star_border,
                size: size,
                color: isActive ? activeColor : Colors.white30,
                shadows: isActive
                    ? [
                        Shadow(
                          color: activeColor.withValues(alpha: 0.6),
                          blurRadius: 12,
                        ),
                      ]
                    : null,
              ),
            ),
          ),
        );
      }),
    );
  }
}
