import 'package:flutter/material.dart';

class AppTheme {
  static const Color brandPrimary = Color(0xFF3D82E6);
  static const Color brandInk = Color(0xFF203D44);
  static const Color brandDark = Color(0xFF0F1720);
  static const Color sky = Color(0xFFA9D2F4);
  static const Color paleSky = Color(0xFFEAF6FF);
  static const Color surface = Color(0xFFF6FBFF);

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
      scaffoldBackgroundColor: const Color(0xFFF6FAFF),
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
        fillColor: Colors.white.withValues(alpha: 0.7),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF6E88A0),
          elevation: 2,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: paleSky,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? brandPrimary
                : const Color(0xFF7891A6),
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? brandPrimary
                : const Color(0xFF8AA0B2),
          ),
        ),
      ),
    );
  }
}
