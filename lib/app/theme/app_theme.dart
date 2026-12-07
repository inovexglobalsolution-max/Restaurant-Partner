import 'package:flutter/material.dart';

import 'app_colors.dart';

class OxroTheme {
  OxroTheme._();

  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: OxroColors.orange,
      onPrimary: Colors.white,
      secondary: OxroColors.navy,
      onSecondary: Colors.white,
      error: OxroColors.red,
      onError: Colors.white,
      surface: OxroColors.surface,
      onSurface: OxroColors.text,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: OxroColors.pageBg,
      fontFamily: 'Inter',
      appBarTheme: const AppBarTheme(
        backgroundColor: OxroColors.surface,
        foregroundColor: OxroColors.text,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0.5,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: OxroColors.orange,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      cardTheme: CardThemeData(
        color: OxroColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: OxroColors.border),
        ),
      ),
    );
  }
}
