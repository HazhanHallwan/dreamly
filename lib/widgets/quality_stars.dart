import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class QualityStars extends StatelessWidget {
  final int    quality;
  final double size;
  const QualityStars({super.key, required this.quality, this.size = 16});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        return Icon(
          i < quality ? Icons.star_rounded : Icons.star_outline_rounded,
          color: i < quality
              ? const Color(0xFFFFD700)
              : AppTheme.textSecondary.withOpacity(0.4),
          size: size,
        );
      }),
    );
  }
}