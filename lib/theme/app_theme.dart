import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryPurple   = Color(0xFF7B2FBE);
  static const Color deepPurple      = Color(0xFF4A0080);
  static const Color lightPurple     = Color(0xFFB57BEE);
  static const Color accentPurple    = Color(0xFFD4A8FF);
  static const Color backgroundDark  = Color(0xFF0D0520);
  static const Color surfaceDark     = Color(0xFF1A0A35);
  static const Color cardDark        = Color(0xFF251545);
  static const Color textPrimary     = Color(0xFFEEE4FF);
  static const Color textSecondary   = Color(0xFFAA8FCC);

  static ThemeData get darkPurpleTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: primaryPurple,
        secondary: lightPurple,
        surface: surfaceDark,
        background: backgroundDark,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: textPrimary,
        onBackground: textPrimary,
      ),
      scaffoldBackgroundColor: backgroundDark,
      cardColor: cardDark,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      textTheme: const TextTheme(
        displayLarge:   TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        headlineLarge:  TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        headlineMedium: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        headlineSmall:  TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
        titleLarge:     TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
        titleMedium:    TextStyle(color: textPrimary),
        bodyLarge:      TextStyle(color: textPrimary),
        bodyMedium:     TextStyle(color: textSecondary),
        labelLarge:     TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryPurple,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryPurple,
        foregroundColor: Colors.white,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primaryPurple, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: primaryPurple, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: lightPurple, width: 2),
        ),
        labelStyle: const TextStyle(color: textSecondary),
        hintStyle: TextStyle(color: textSecondary),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surfaceDark,
        selectedItemColor: lightPurple,
        unselectedItemColor: textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      dividerColor: Color(0x4D7B2FBE),
    );
  }
}