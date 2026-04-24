import 'package:flutter/material.dart';

class AppTheme {
  static const Color darkBg = Color(0xFF060D1F);
  static const Color darkCard = Color(0xFF0D1A2E);
  static const Color darkSurface = Color(0xFF0A1628);
  static const Color accentBlue = Color(0xFF1E6FDB);
  static const Color accentBlueBright = Color(0xFF2979FF);
  static const Color accentGlow = Color(0xFF4FC3F7);
  static const Color textPrimary = Color(0xFFE0F0FF);
  static const Color textSecondary = Color(0xFF5C7A9E);
  static const Color textMuted = Color(0xFF2A4060);
  static const Color speedSlow = Color(0xFF4CAF50);
  static const Color speedMedium = Color(0xFFFFA726);
  static const Color speedFast = Color(0xFFF44336);
  static const Color connected = Color(0xFF4CAF50);
  static const Color disconnected = Color(0xFFF44336);
  static const Color borderColor = Color(0xFF1A3050);

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBg,
      colorScheme: const ColorScheme.dark(
        primary: accentBlue,
        surface: darkSurface,
      ),
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: textPrimary),
      ),
    );
  }
}
