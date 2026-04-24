import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SpeedIndicatorCard extends StatelessWidget {
  final int speed;

  const SpeedIndicatorCard({super.key, required this.speed});

  String get _label {
    switch (speed) {
      case 1:
        return 'SLOW';
      case 2:
        return 'MEDIUM';
      case 3:
        return 'FAST';
      default:
        return 'SLOW';
    }
  }

  Color get _color {
    switch (speed) {
      case 1:
        return AppTheme.speedSlow;
      case 2:
        return AppTheme.speedMedium;
      case 3:
        return AppTheme.speedFast;
      default:
        return AppTheme.speedSlow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderColor, width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Speedometer arc icon
          Icon(
            Icons.speed,
            color: AppTheme.textSecondary,
            size: 22,
          ),
          const SizedBox(height: 6),
          Text(
            'CURRENT SPEED',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 9,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$speed',
            style: TextStyle(
              color: _color,
              fontSize: 44,
              fontWeight: FontWeight.bold,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _label,
            style: TextStyle(
              color: _color,
              fontSize: 11,
              letterSpacing: 2,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          // Speed indicator dots
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (i) {
              final active = i < speed;
              Color dotColor;
              if (i == 0) dotColor = AppTheme.speedSlow;
              else if (i == 1) dotColor = AppTheme.speedMedium;
              else dotColor = AppTheme.speedFast;
              return Container(
                width: 22,
                height: 10,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: active ? dotColor : AppTheme.borderColor,
                  borderRadius: BorderRadius.circular(3),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
