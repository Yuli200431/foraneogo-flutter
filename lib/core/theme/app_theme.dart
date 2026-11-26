import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static const Color primary = Color(0xFF006B5F);
  static const Color secondary = Color(0xFF4A635E);
  static const Color tertiary = Color(0xFF456179);
  static const Color surface = Color(0xFFF4FBF8);
  static const Color error = Color(0xFFBA1A1A);

  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,

    colorScheme: const ColorScheme.light(
      primary: primary,
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: Color(0xFF9EF2E3),
      onPrimaryContainer: Color(0xFF005047),

      secondary: secondary,
      onSecondary: Color(0xFFFFFFFF),
      secondaryContainer: Color(0xFFCCE8E2),
      onSecondaryContainer: Color(0xFF334B47),

      tertiary: tertiary,
      onTertiary: Color(0xFFFFFFFF),

      surface: surface,
      onSurface: Color(0xFF161D1B),

      error: error,
      onError: Color(0xFFFFFFFF),
    ),

    scaffoldBackgroundColor: surface,

    appBarTheme: const AppBarTheme(
      backgroundColor: primary,
      foregroundColor: Colors.white,
      centerTitle: true,
    ),

    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
  );
}