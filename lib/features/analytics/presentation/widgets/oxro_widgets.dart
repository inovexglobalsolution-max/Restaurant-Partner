import 'package:flutter/material.dart';

class OxroColors {
  static const navy = Color(0xFF0A2463);
  static const navyDark = Color(0xFF050D26);
  static const navyMid = Color(0xFF0B1E4F);
  static const blue = Color(0xFF1D4ED8);
  static const cyan = Color(0xFF38BDF8);
  static const sky = Color(0xFF93C5FD);
  static const background = Color(0xFFFBF8FF);
  static const surface = Colors.white;
  static const surfaceLow = Color(0xFFF3F2FF);
  static const border = Color(0xFFC4C5DA);
  static const text = Color(0xFF191B25);
  static const muted = Color(0xFF747688);
  static const green = Color(0xFF047857);
  static const red = Color(0xFFBA1A1A);
  static const amber = Color(0xFFFFB703);
}

const oxroGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [OxroColors.navyDark, OxroColors.navyMid, OxroColors.blue],
);

class OxroHeroHeader extends StatelessWidget {
  const OxroHeroHeader({super.key, required this.title, required this.subtitle, this.leading, this.trailing, this.bottom, this.compact = false});
  final String title;
  final String subtitle;
  final Widget? leading;
  final Widget? trailing;
  final Widget? bottom;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: oxroGradient, borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)), boxShadow: [BoxShadow(color: Color(0x220A2463), blurRadius: 18, offset: Offset(0, 6))]),
      child: Stack(children: [
        Positioned(right: -55, top: -65, child: Container(width: 185, height: 185, decoration: BoxDecoration(shape: BoxShape.circle, color: OxroColors.cyan.withValues(alpha: .14)))),
        Padding(
          padding: EdgeInsets.fromLTRB(16, MediaQuery.paddingOf(context).top + 8, 16, compact ? 16 : 20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              SizedBox(width: 42, child: leading ?? const SizedBox.shrink()),
              Expanded(child: Column(children: [
                Text(title, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: .2)),
                const SizedBox(height: 2),
                Text(subtitle, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: OxroColors.sky, fontSize: 11, fontWeight: FontWeight.w500)),
              ])),
              SizedBox(width: 75, child: Align(alignment: Alignment.centerRight, child: trailing ?? const SizedBox.shrink())),
            ]),
            if (bottom != null) ...[const SizedBox(height: 16), bottom!],
          ]),
        ),
      ]),
    );
  }
}

class OxroCard extends StatelessWidget {
  const OxroCard({super.key, required this.child, this.padding = const EdgeInsets.all(14), this.margin, this.radius = 16});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
        margin: margin,
        padding: padding,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(radius), border: Border.all(color: OxroColors.border.withValues(alpha: .55)), boxShadow: const [BoxShadow(color: Color(0x080A2463), blurRadius: 8, offset: Offset(0, 2))]),
        child: child,
      );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(child: Text(title, style: const TextStyle(color: OxroColors.navy, fontSize: 15, fontWeight: FontWeight.w800))),
        if (action != null) TextButton(onPressed: onAction, style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8)), child: Text(action!, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800))),
      ]);
}

class GradientButton extends StatelessWidget {
  const GradientButton({super.key, required this.label, required this.onPressed, this.icon, this.compact = false});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool compact;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(gradient: oxroGradient, borderRadius: BorderRadius.circular(30)),
        child: FilledButton.icon(
          onPressed: onPressed,
          icon: Icon(icon ?? Icons.arrow_forward_rounded, size: compact ? 15 : 18),
          label: Text(label, style: TextStyle(fontSize: compact ? 11 : 13, fontWeight: FontWeight.w800)),
          style: FilledButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, foregroundColor: Colors.white, padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 18, vertical: compact ? 8 : 13), minimumSize: Size(0, compact ? 34 : 46)),
        ),
      );
}

class MetricCard extends StatelessWidget {
  const MetricCard({super.key, required this.label, required this.value, required this.note, this.noteColor = OxroColors.green});
  final String label;
  final String value;
  final String note;
  final Color noteColor;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: OxroColors.border.withValues(alpha: .55))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(color: OxroColors.muted, fontWeight: FontWeight.w700, fontSize: 10.5), maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 7),
            FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(value, style: const TextStyle(color: OxroColors.navy, fontSize: 18, fontWeight: FontWeight.w900))),
            const SizedBox(height: 3),
            Text(note, style: TextStyle(color: noteColor, fontWeight: FontWeight.w800, fontSize: 9.5), maxLines: 1, overflow: TextOverflow.ellipsis),
          ]),
        ),
      );
}

void showOxroMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating, backgroundColor: OxroColors.navyDark, duration: const Duration(seconds: 2)));
}
