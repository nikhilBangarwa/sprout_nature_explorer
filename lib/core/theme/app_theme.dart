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

  // Reference Visual Theme Additions
  static const Color statsPurpleStart = Color(0xFF8C3CFA);
  static const Color statsPurpleEnd = Color(0xFF5A14C8);
  
  static const Color woodBrownStart = Color(0xFFCD8D46);
  static const Color woodBrownEnd = Color(0xFF9E5C24);
  static const Color leafGreen = Color(0xFF2E7D32);

  static const Color cardPinkBg = Color(0xFFFFF0F2);
  static const Color cardGreenBg = Color(0xFFF0FFF4);
  
  static const Color actionPink = Color(0xFFFF4B6E);
  static const Color actionGreen = Color(0xFF2FA860);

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
          fontSize: 32,
          fontWeight: FontWeight.w900,
          color: forestPurple,
          letterSpacing: -0.5,
        ),
        titleLarge: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          color: forestPurple,
        ),
        bodyLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Color(0xFF5B4C87),
        ),
        bodyMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Color(0xFF6F5F9D),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          textStyle: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}
