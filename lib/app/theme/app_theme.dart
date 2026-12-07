import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const green = Color(0xFF58CC02);
  static const deepGreen = Color(0xFF238B00);
  static const lightBackground = Color(0xFFF7FCEB);
  static const ink = Color(0xFF263238);
  static const secondary = Color(0xFF718096);

  static ThemeData light() => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: green,
      primary: deepGreen,
      surface: Colors.white,
    ),
    scaffoldBackgroundColor: lightBackground,
    textTheme: const TextTheme(
      headlineMedium: TextStyle(
        color: ink,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
      ),
      titleLarge: TextStyle(color: ink, fontWeight: FontWeight.w800),
      bodyLarge: TextStyle(color: ink, height: 1.45),
      bodyMedium: TextStyle(color: secondary, height: 1.45),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: Color(0xFFE7EEDC)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: green,
        foregroundColor: ink,
        minimumSize: const Size(0, 54),
        textStyle: const TextStyle(fontWeight: FontWeight.w800),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
  );
}
