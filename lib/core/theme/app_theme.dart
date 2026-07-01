import 'package:flutter/material.dart';

/// Shared preschool-friendly theme for Nature Explorer activities.
class AppTheme {
  AppTheme._();

  static const Color skyBlue = Color(0xFF87D9FF);
  static const Color meadowGreen = Color(0xFF83D483);
  static const Color sunshineYellow = Color(0xFFFFE066);
  static const Color blossomPink = Color(0xFFFF7B8A);
  static const Color forestPurple = Color(0xFF3B2A64);
  static const Color softCream = Color(0xFFFFF8E8);

  static ThemeData get light {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: blossomPink,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: softCream,
      useMaterial3: true,
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w800,
          color: forestPurple,
        ),
        titleLarge: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: forestPurple,
        ),
        bodyLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Color(0xFF5B4C87),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
          textStyle: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
