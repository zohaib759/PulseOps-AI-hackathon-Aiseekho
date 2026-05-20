import 'package:flutter/material.dart';

/// Dark enterprise command-center theme with neon accents and glass cards.
/// Uses system fonts only (no network font fetch — avoids startup crashes).
class AppTheme {
  static const Color bgDark = Color(0xFF0A0E17);
  static const Color bgCard = Color(0xFF121A2B);
  static const Color neonCyan = Color(0xFF00E5FF);
  static const Color neonPurple = Color(0xFFB388FF);
  static const Color neonGreen = Color(0xFF69F0AE);
  static const Color neonOrange = Color(0xFFFFAB40);
  static const Color neonRed = Color(0xFFFF5252);
  static const Color textPrimary = Color(0xFFE8EAF6);
  static const Color textMuted = Color(0xFF90A4AE);

  static const String _mono = 'monospace';

  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);
    final textTheme = base.textTheme.apply(
      bodyColor: textPrimary,
      displayColor: textPrimary,
      fontFamily: _mono,
    );
    return base.copyWith(
      scaffoldBackgroundColor: bgDark,
      colorScheme: const ColorScheme.dark(
        primary: neonCyan,
        secondary: neonPurple,
        surface: bgCard,
        error: neonRed,
      ),
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: bgDark,
        elevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: _mono,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: neonCyan,
          letterSpacing: 1.2,
        ),
      ),
      cardTheme: CardThemeData(
        color: bgCard.withValues(alpha: 0.65),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
          side: BorderSide(color: Color(0x2600E5FF)),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: neonCyan,
        foregroundColor: bgDark,
      ),
    );
  }

  static BoxDecoration glassCard({Color? accent}) => BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            bgCard.withValues(alpha: 0.85),
            bgCard.withValues(alpha: 0.45),
          ],
        ),
        border: Border.all(
          color: (accent ?? neonCyan).withValues(alpha: 0.25),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: (accent ?? neonCyan).withValues(alpha: 0.08),
            blurRadius: 24,
            spreadRadius: -4,
          ),
        ],
      );
}
