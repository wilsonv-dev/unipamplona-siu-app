import 'package:flutter/material.dart';

class AppTheme {
  // Colores Universidad de Pamplona
  static const navyBlue = Color(0xFF0B2463);
  static const gold = Color(0xFFC8922A);
  static const darkRed = Color(0xFFB22222);
  static const lightBlue = Color(0xFFEFF3FF);
  static const lightGold = Color(0xFFFFF8EC);

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.light(
      primary: navyBlue,
      secondary: gold,
      error: darkRed,
      surface: Colors.white,
      primaryContainer: lightBlue,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: navyBlue,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: navyBlue,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: navyBlue, width: 2),
      ),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
    ),
  );
}
