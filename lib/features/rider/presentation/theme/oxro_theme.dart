import 'package:flutter/material.dart';

class OxroColors {
  static const navy = Color(0xFF0A2463);
  static const navyDark = Color(0xFF06163D);
  static const blue = Color(0xFF1D4ED8);
  static const sky = Color(0xFF38BDF8);
  static const background = Color(0xFFFBF8FF);
  static const surface = Colors.white;
  static const text = Color(0xFF191B25);
  static const muted = Color(0xFF747688);
  static const outline = Color(0xFFC4C5DA);
  static const paleBlue = Color(0xFFEFF6FF);
  static const success = Color(0xFF15803D);
  static const successPale = Color(0xFFECFDF3);
  static const error = Color(0xFFBA1A1A);
}

ThemeData buildOxroTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: OxroColors.navy,
    primary: OxroColors.blue,
    secondary: OxroColors.sky,
    surface: OxroColors.surface,
    error: OxroColors.error,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: OxroColors.background,
    fontFamily: 'Roboto',
    appBarTheme: const AppBarTheme(
      backgroundColor: OxroColors.navyDark,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: OxroColors.navyDark,
      contentTextStyle: const TextStyle(color: Colors.white),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFF3F2FF),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: OxroColors.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: OxroColors.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: OxroColors.blue, width: 1.5),
      ),
    ),
  );
}
