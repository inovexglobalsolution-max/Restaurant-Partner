import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class OxroColors {
  static const navy = Color(0xFF0A2463);
  static const navyDark = Color(0xFF050D26);
  static const navyMid = Color(0xFF0B1E4F);
  static const blue = Color(0xFF1D4ED8);
  static const blueBright = Color(0xFF2563EB);
  static const cyan = Color(0xFF38BDF8);
  static const cyanPale = Color(0xFFBAE6FD);
  static const background = Color(0xFFFBF8FF);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceLow = Color(0xFFF3F2FF);
  static const surfaceContainer = Color(0xFFEDEDFB);
  static const onSurface = Color(0xFF191B25);
  static const muted = Color(0xFF747688);
  static const mutedText = Color(0xFF434657);
  static const outline = Color(0xFFC4C5DA);
  static const error = Color(0xFFBA1A1A);
  static const green = Color(0xFF047857);
}

LinearGradient get oxroGradient => const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [OxroColors.navyDark, OxroColors.navyMid, OxroColors.blue],
    );

LinearGradient get oxroButtonGradient => const LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [Color(0xFF071230), Color(0xFF1D4ED8), Color(0xFF0EA5E9)],
    );

ThemeData buildOxroTheme() {
  final base = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: OxroColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: OxroColors.blue,
      primary: OxroColors.blueBright,
      secondary: OxroColors.navy,
      surface: OxroColors.surface,
      error: OxroColors.error,
    ),
  );
  return base.copyWith(
    textTheme: GoogleFonts.rubikTextTheme(base.textTheme).apply(
      bodyColor: OxroColors.onSurface,
      displayColor: OxroColors.onSurface,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: OxroColors.surfaceLow,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: OxroColors.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: OxroColors.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: OxroColors.blueBright, width: 1.5),
      ),
      hintStyle: const TextStyle(color: OxroColors.muted, fontSize: 13),
    ),
  );
}

TextStyle oxroHeadline({double size = 14, Color color = OxroColors.navy, FontWeight weight = FontWeight.w800}) =>
    GoogleFonts.plusJakartaSans(fontSize: size, color: color, fontWeight: weight, height: 1.22);

TextStyle oxroBody({double size = 12, Color color = OxroColors.mutedText, FontWeight weight = FontWeight.w400}) =>
    GoogleFonts.rubik(fontSize: size, color: color, fontWeight: weight, height: 1.35);

class OxroCard extends StatelessWidget {
  const OxroCard({super.key, required this.child, this.padding = const EdgeInsets.all(14), this.margin, this.radius = 14});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
        margin: margin,
        padding: padding,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: OxroColors.outline.withValues(alpha: .58)),
          boxShadow: const [BoxShadow(color: Color(0x080A2463), blurRadius: 7, offset: Offset(0, 2))],
        ),
        child: child,
      );
}

class OxroGradientButton extends StatelessWidget {
  const OxroGradientButton({super.key, required this.label, required this.onPressed, this.icon, this.height = 46});
  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(gradient: oxroButtonGradient, borderRadius: BorderRadius.circular(999)),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: onPressed,
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                if (icon != null) ...[Icon(icon, color: Colors.white, size: 19), const SizedBox(width: 8)],
                Text(label, style: oxroHeadline(size: 14, color: Colors.white)),
              ]),
            ),
          ),
        ),
      );
}

class OxroBottomNav extends StatelessWidget {
  const OxroBottomNav({super.key, required this.current, required this.onTap});
  final String current;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    const items = [
      ('home', Icons.home_outlined, 'Home'),
      ('orders', Icons.shopping_bag_outlined, 'Orders'),
      ('rider', Icons.delivery_dining, 'Rider'),
      ('dineout', Icons.table_restaurant_rounded, 'Dine-Out'),
      ('settings', Icons.settings_outlined, 'Settings'),
    ];
    return Container(
      height: 66,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: OxroColors.outline, width: .65)),
      ),
      child: Row(
        children: items.map((item) {
          final selected = item.$1 == current;
          final color = selected ? OxroColors.blueBright : OxroColors.muted;
          return Expanded(
            child: InkWell(
              onTap: () => onTap(item.$1),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(item.$2, color: color, size: 22),
                const SizedBox(height: 2),
                Text(item.$3, style: TextStyle(fontSize: 9.5, color: color, fontWeight: FontWeight.w600)),
              ]),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class OxroSectionTitle extends StatelessWidget {
  const OxroSectionTitle(this.title, {super.key, this.trailing});
  final String title;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(title, style: oxroHeadline(size: 14.5)),
        ?trailing,
      ]);
}

void oxroToast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), duration: const Duration(milliseconds: 2200), behavior: SnackBarBehavior.floating));
}

