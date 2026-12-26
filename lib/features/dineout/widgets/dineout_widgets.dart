import 'package:flutter/material.dart';

import 'package:restaurant_partner/app/router/oxro_page_route.dart';
import 'package:restaurant_partner/features/dashboard/presentation/screens/home_dashboard_screen.dart';
import 'package:restaurant_partner/features/orders/presentation/screens/orders_screen.dart';
import 'package:restaurant_partner/features/rider/presentation/screens/rider_hub_screen.dart';
import 'package:restaurant_partner/features/profile/presentation/screens/profile_screen.dart';
import '../theme/oxro_dineout_theme.dart';

/// Shared Dine-Out page frame. It mirrors the HTML header: centred title,
/// navy/blue gradient, optional content strip inside the header and the
/// five-tab Partner navigation at the bottom.
class PartnerScaffold extends StatelessWidget {
  const PartnerScaffold({
    super.key,
    required this.title,
    this.subtitle,
    required this.body,
    this.actions = const [],
    this.selectedTab = 3,
    this.showBottomNav = true,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.headerBottom,
    this.headerBottomHeight = 0,
    this.showBackButton = true,
  });

  final String title;
  final String? subtitle;
  final Widget body;
  final List<Widget> actions;
  final int selectedTab;
  final bool showBottomNav;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final Widget? headerBottom;
  final double headerBottomHeight;
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    final safeTop = MediaQuery.of(context).padding.top;
    final headerHeight = safeTop + 78.0 + (headerBottom == null ? 0 : headerBottomHeight + 10);
    final inheritedTheme = Theme.of(context);
    final dineOutTheme = inheritedTheme.copyWith(
      colorScheme: inheritedTheme.colorScheme.copyWith(
        primary: OxroDineoutTheme.blue,
        secondary: OxroDineoutTheme.navyMid,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: OxroDineoutTheme.navyMid,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 42),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: OxroDineoutTheme.navyMid,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: OxroDineoutTheme.blue,
          side: const BorderSide(color: OxroDineoutTheme.blue),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: OxroDineoutTheme.blue),
      ),
    );
    return Theme(
      data: dineOutTheme,
      child: Scaffold(
      backgroundColor: OxroDineoutTheme.background,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(headerHeight),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [OxroDineoutTheme.navy, OxroDineoutTheme.navyMid, OxroDineoutTheme.blue],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)),
            boxShadow: [BoxShadow(color: Color(0x220A2463), blurRadius: 14, offset: Offset(0, 5))],
          ),
          child: Stack(
            children: [
              const Positioned(
                right: -46,
                top: -66,
                child: _HeaderGlow(size: 180, color: Color(0x2638BDF8)),
              ),
              const Positioned(
                left: -70,
                bottom: -96,
                child: _HeaderGlow(size: 170, color: Color(0x1C60A5FA)),
              ),
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 5, 10, 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: 48,
                        child: Row(
                          children: [
                            SizedBox(
                              width: 42,
                              child: showBackButton && canPop
                                  ? IconButton(
                                      tooltip: 'Back',
                                      onPressed: () => Navigator.of(context).maybePop(),
                                      icon: const Icon(Icons.arrow_back, color: Colors.white, size: 21),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900, letterSpacing: .1),
                                  ),
                                  if (subtitle != null)
                                    Text(
                                      subtitle!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(color: Color(0xFFBFDBFE), fontSize: 10.5, fontWeight: FontWeight.w600),
                                    ),
                                ],
                              ),
                            ),
                            if (actions.isEmpty)
                              const SizedBox(width: 42)
                            else
                              Row(mainAxisSize: MainAxisSize.min, children: actions),
                          ],
                        ),
                      ),
                      if (headerBottom != null) ...[
                        const SizedBox(height: 7),
                        headerBottom!,
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(top: false, child: body),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar ??
          (showBottomNav ? DineOutBottomNavigationBar(activeIndex: selectedTab) : null),
      ),
    );
  }
}

class _HeaderGlow extends StatelessWidget {
  const _HeaderGlow({required this.size, required this.color});
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.child, this.padding = const EdgeInsets.all(14), this.margin});
  final Widget child;
  final EdgeInsets padding;
  final EdgeInsets? margin;
  @override
  Widget build(BuildContext context) => Container(
        margin: margin,
        padding: padding,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: OxroDineoutTheme.border),
          boxShadow: const [BoxShadow(color: Color(0x08000000), blurRadius: 8, offset: Offset(0, 2))],
        ),
        child: child,
      );
}

class SectionHeading extends StatelessWidget {
  const SectionHeading(this.title, {super.key, this.trailing});
  final String title;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: OxroDineoutTheme.navyMid))),
        if (trailing != null) trailing!,
      ]);
}

class StatusPill extends StatelessWidget {
  const StatusPill(this.text, {super.key, this.kind = 'blue'});
  final String text;
  final String kind;
  @override
  Widget build(BuildContext context) {
    final Color color = switch (kind) {
      'green' => OxroDineoutTheme.green,
      'red' => OxroDineoutTheme.red,
      'amber' => const Color(0xFF9A6700),
      'grey' => OxroDineoutTheme.muted,
      _ => OxroDineoutTheme.blue,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: .08), border: Border.all(color: color.withValues(alpha: .24)), borderRadius: BorderRadius.circular(30)),
      child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: color, fontSize: 10.5, fontWeight: FontWeight.w800)),
    );
  }
}

class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.label, required this.value, this.note});
  final String label;
  final String value;
  final String? note;
  @override
  Widget build(BuildContext context) => Expanded(
        child: SectionCard(
          padding: const EdgeInsets.all(11),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(color: OxroDineoutTheme.muted, fontSize: 10.5, fontWeight: FontWeight.w700)),
            const SizedBox(height: 7),
            FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(value, style: const TextStyle(color: OxroDineoutTheme.navyMid, fontSize: 18, fontWeight: FontWeight.w900))),
            if (note != null) Text(note!, style: const TextStyle(color: OxroDineoutTheme.green, fontSize: 10, fontWeight: FontWeight.w700)),
          ]),
        ),
      );
}

class PrimaryAction extends StatelessWidget {
  const PrimaryAction({super.key, required this.label, required this.onPressed, this.icon});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: FilledButton.icon(onPressed: onPressed, icon: Icon(icon ?? Icons.check_circle_outline, size: 18), label: Text(label)),
      );
}

String inr(num value) => '\u20B9${value.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',')}';
void showAppMessage(BuildContext context, String message) => ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating, duration: const Duration(seconds: 2)),
    );

/// Dine-Out uses the same destination order as the rest of the app:
/// Home → Orders → Rider → Dine-Out → Settings.
class DineOutBottomNavigationBar extends StatelessWidget {
  const DineOutBottomNavigationBar({super.key, this.activeIndex = 3});

  final int activeIndex;

  static const _items = <(IconData, String)>[
    (Icons.home_outlined, 'Home'),
    (Icons.shopping_bag_outlined, 'Orders'),
    (Icons.delivery_dining_rounded, 'Rider'),
    (Icons.table_restaurant_rounded, 'Dine-Out'),
    (Icons.settings_outlined, 'Settings'),
  ];

  void _open(BuildContext context, int index) {
    // Re-selecting Dine-Out from one of its detail pages returns to the hub.
    if (index == 3) {
      Navigator.of(context).pushNamedAndRemoveUntil('/dineout', (route) => false);
      return;
    }
    if (index == activeIndex) return;

    final Widget page = switch (index) {
      0 => const HomeDashboardScreen(),
      1 => const OrdersScreen(),
      2 => const RiderHubScreen(),
      4 => const ProfileScreen(),
      _ => const HomeDashboardScreen(),
    };

    // A tab change replaces the current root instead of stacking duplicate pages.
    replaceAllWith(context, page);
  }

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: OxroDineoutTheme.border)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 60,
            child: Row(
              children: List.generate(_items.length, (index) {
                final (icon, label) = _items[index];
                final active = index == activeIndex;
                final color = active ? OxroDineoutTheme.blue : OxroDineoutTheme.muted;
                return Expanded(
                  child: InkWell(
                    onTap: () => _open(context, index),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(icon, size: 21, color: color),
                        const SizedBox(height: 2),
                        Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                            color: color,
                          ),
                        ),
                        if (active)
                          Container(
                            margin: const EdgeInsets.only(top: 2),
                            width: 42,
                            height: 2.5,
                            decoration: BoxDecoration(
                              color: OxroDineoutTheme.blue,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      );
}
