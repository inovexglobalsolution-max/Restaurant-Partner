import 'package:flutter/material.dart';
import '../theme/oxro_theme.dart';
import 'package:restaurant_partner/app/widgets/oxro_bottom_nav.dart' as app_nav;

class OxroHeader extends StatelessWidget {
  const OxroHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.progressStep,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;
  final int? progressStep;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16, MediaQuery.paddingOf(context).top + 12, 16, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF040A1E), Color(0xFF0A1B4A), Color(0xFF1E40AF)],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        boxShadow: [BoxShadow(color: Color(0x220A2463), blurRadius: 16, offset: Offset(0, 7))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(30),
                onTap: () => Navigator.maybePop(context),
                child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(Icons.arrow_back, color: Colors.white, size: 21),
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Color(0xFFBFDBFE), fontSize: 11.5, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          if (progressStep != null) ...[
            const SizedBox(height: 15),
            _ProgressStrip(step: progressStep!),
          ],
        ],
      ),
    );
  }
}

class _ProgressStrip extends StatelessWidget {
  const _ProgressStrip({required this.step});
  final int step;

  @override
  Widget build(BuildContext context) {
    const labels = ['Pack & Seal', 'Verify OTP', 'Complete'];
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: OxroColors.navyDark.withValues(alpha: .72),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: OxroColors.sky.withValues(alpha: .25)),
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              minHeight: 4,
              value: step / 3,
              backgroundColor: OxroColors.navyDark,
              valueColor: const AlwaysStoppedAnimation(OxroColors.sky),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(3, (index) {
              final active = index + 1 <= step;
              return Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: active ? OxroColors.success : OxroColors.navyDark,
                        border: Border.all(color: active ? const Color(0xFF86EFAC) : OxroColors.sky.withValues(alpha: .4)),
                      ),
                      child: Text('${index + 1}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(labels[index], maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: active ? Colors.white : const Color(0xFFBFDBFE), fontSize: 10, fontWeight: active ? FontWeight.w800 : FontWeight.w500)),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class OxroCard extends StatelessWidget {
  const OxroCard({super.key, required this.child, this.padding = const EdgeInsets.all(14), this.borderColor});
  final Widget child;
  final EdgeInsets padding;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor ?? OxroColors.outline.withValues(alpha: .55)),
        boxShadow: const [BoxShadow(color: Color(0x080A2463), blurRadius: 8, offset: Offset(0, 3))],
      ),
      child: child,
    );
  }
}

class OxroPrimaryButton extends StatelessWidget {
  const OxroPrimaryButton({super.key, required this.label, required this.onPressed, this.icon, this.enabled = true});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: enabled ? onPressed : null,
        icon: Icon(icon ?? Icons.arrow_forward, size: 18),
        label: Text(label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
        style: FilledButton.styleFrom(
          backgroundColor: OxroColors.navy,
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFD8DEEF),
          disabledForegroundColor: OxroColors.muted,
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 18),
          shape: const StadiumBorder(),
          elevation: 3,
        ),
      ),
    );
  }
}

class OxroBottomNav extends StatelessWidget {
  const OxroBottomNav({super.key, this.selectedIndex = 2});
  final int selectedIndex;

  @override
  Widget build(BuildContext context) {
    // The Rider module is represented by index 2 in the original app's nav.
    return const app_nav.OxroBottomNav(activeIndex: 2);
  }
}

Widget sectionTitle(String title, {String? trailing}) {
  return Row(
    children: [
      Expanded(child: Text(title, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: OxroColors.navy))),
      if (trailing != null) Text(trailing, style: const TextStyle(fontSize: 11, color: OxroColors.muted, fontWeight: FontWeight.w600)),
    ],
  );
}

void showOxroMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 2)));
}
