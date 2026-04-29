import 'package:flutter/material.dart';

class AppTheme {
  static const Color brandPrimary = Color(0xFF0E79C9);
  static const Color brandDark = Color(0xFF131313);
  static const Color surface = Color(0xFFF8F8F8);

  static ThemeData get lightTheme {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: brandPrimary,
        primary: brandPrimary,
        surface: surface,
      ),
    );

    return base.copyWith(
      scaffoldBackgroundColor: Colors.white,
      textTheme: base.textTheme.copyWith(
        headlineSmall: base.textTheme.headlineSmall?.copyWith(
          color: brandDark,
          fontWeight: FontWeight.w700,
          height: 32 / 24,
        ),
        bodySmall: base.textTheme.bodySmall?.copyWith(
          color: brandDark,
          height: 16 / 12,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}


