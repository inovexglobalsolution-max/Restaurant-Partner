import 'package:flutter/material.dart';

class OxroDineoutTheme {
  static const navy = Color(0xFF050D26);
  static const navyMid = Color(0xFF0B1E4F);
  static const blue = Color(0xFF1D4ED8);
  static const cyan = Color(0xFF38BDF8);
  static const background = Color(0xFFFBF8FF);
  static const ink = Color(0xFF191B25);
  static const muted = Color(0xFF686D7D);
  static const border = Color(0xFFD9DCE8);
  static const paleBlue = Color(0xFFEFF6FF);
  static const green = Color(0xFF137A4B);
  static const red = Color(0xFFBA1A1A);

  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [navy, navyMid, blue],
  );
  static const ctaGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF071230), blue, Color(0xFF0369A1)],
  );

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: background,
    colorScheme: ColorScheme.fromSeed(seedColor: blue, primary: blue, surface: Colors.white, error: red),
    appBarTheme: const AppBarTheme(backgroundColor: navy, foregroundColor: Colors.white, elevation: 0),
    cardTheme: CardThemeData(color: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: border))),
    inputDecorationTheme: InputDecorationTheme(
      filled: true, fillColor: const Color(0xFFF5F6FB),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: border)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: border)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: blue, width: 1.5)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    ),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(backgroundColor: blue, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13), shape: const StadiumBorder(), textStyle: const TextStyle(fontWeight: FontWeight.w700))),
    outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(foregroundColor: blue, side: const BorderSide(color: blue), padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12), shape: const StadiumBorder(), textStyle: const TextStyle(fontWeight: FontWeight.w700))),
    textTheme: const TextTheme(
      headlineSmall: TextStyle(fontWeight: FontWeight.w800, color: ink, letterSpacing: -.3),
      titleLarge: TextStyle(fontWeight: FontWeight.w800, color: ink),
      titleMedium: TextStyle(fontWeight: FontWeight.w700, color: ink),
      bodyMedium: TextStyle(color: ink),
      bodySmall: TextStyle(color: muted),
    ),
  );
}

