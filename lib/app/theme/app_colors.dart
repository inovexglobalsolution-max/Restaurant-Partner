import 'package:flutter/material.dart';

class OxroColors {
  OxroColors._();

  static const Color orange = Color(0xFFFF6A00);
  static const Color orangeLight = Color(0xFFFF8738);
  static const Color orangeDark = Color(0xFFE85D00);
  static const Color orangeBright = Color(0xFFFF8A00);
  static const Color orangeDeep = Color(0xFFFF3D00);

  static const Color navy = Color(0xFF082B66);
  static const Color navyDark = Color(0xFF051D47);

  static const Color pageBg = Color(0xFFF4F7FB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE5EBF2);

  static const Color text = Color(0xFF102A43);
  static const Color muted = Color(0xFF62758A);

  static const Color green = Color(0xFF16A34A);
  static const Color amber = Color(0xFFDB7C38);
  static const Color red = Color(0xFFE84A4A);

  static const LinearGradient orangeGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [orangeBright, orange, orangeDeep],
  );

  static const LinearGradient offerGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [orange, Color(0xFFFF8A3D)],
  );
}
