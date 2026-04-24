import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SpeedControlWidget extends StatelessWidget {
  final int currentSpeed;
  final Function(int) onSpeedChanged;

  const SpeedControlWidget({
    super.key,
    required this.currentSpeed,
    required this.onSpeedChanged,
  });

  Color _speedColor(int speed) {
    switch (speed) {
      case 1:
        return AppTheme.speedSlow;
      case 2:
        return AppTheme.speedMedium;
      case 3:
        return AppTheme.speedFast;
      default:
        return AppTheme.accentBlue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'SPEED CONTROL',
          style: TextStyle(
            color: AppTheme.accentGlow,
            fontSize: 10,
            letterSpacing: 3,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        ...List.generate(3, (i) {
          final speed = i + 1;
          final isActive = currentSpeed == speed;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GestureDetector(
              onTap: () => onSpeedChanged(speed),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 90,
                height: 44,
                decoration: BoxDecoration(
                  color: isActive
                      ? _speedColor(speed)
                      : AppTheme.darkCard,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isActive
                        ? _speedColor(speed).withValues(alpha: 0.5)
                        : AppTheme.borderColor,
                    width: 1,
                  ),
                  boxShadow: isActive
                      ? [
                          BoxShadow(
                            color: _speedColor(speed).withValues(alpha: 0.35),
                            blurRadius: 12,
                            spreadRadius: 1,
                          )
                        ]
                      : null,
                ),
                child: Center(
                  child: Text(
                    '$speed',
                    style: TextStyle(
                      color: isActive
                          ? Colors.white
                          : AppTheme.textSecondary,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 4),
        Text(
          _speedLabel(currentSpeed),
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 9,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }

  String _speedLabel(int speed) {
    switch (speed) {
      case 1:
        return 'SLOW MODE';
      case 2:
        return 'MEDIUM MODE';
      case 3:
        return 'FAST MODE';
      default:
        return '';
    }
  }
}
