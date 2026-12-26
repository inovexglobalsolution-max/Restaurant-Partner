import 'package:flutter/material.dart';

import 'package:restaurant_partner/app/router/oxro_page_route.dart';
import 'package:restaurant_partner/app/theme/app_colors.dart';
import 'package:restaurant_partner/features/dashboard/presentation/screens/home_dashboard_screen.dart';
import 'package:restaurant_partner/features/dineout/presentation/screens/dineout_hub_screen.dart';
import 'package:restaurant_partner/features/orders/presentation/screens/orders_screen.dart';
import 'package:restaurant_partner/features/profile/presentation/screens/profile_screen.dart';
import 'package:restaurant_partner/features/rider/presentation/screens/rider_hub_screen.dart';

/// The primary app destinations always use this order:
/// Home → Orders → Rider → Dine-Out → Settings.
class OxroBottomNav extends StatelessWidget {
  const OxroBottomNav({super.key, required this.activeIndex});

  final int activeIndex;

  static const _items = <({IconData icon, String label})>[
    (icon: Icons.home_rounded, label: 'Home'),
    (icon: Icons.shopping_bag_outlined, label: 'Orders'),
    (icon: Icons.delivery_dining_rounded, label: 'Rider'),
    (icon: Icons.table_restaurant_rounded, label: 'Dine-Out'),
    (icon: Icons.settings_outlined, label: 'Settings'),
  ];

  void _openDestination(BuildContext context, int index) {
    if (index == activeIndex) return;

    final Widget page = switch (index) {
      0 => const HomeDashboardScreen(),
      1 => const OrdersScreen(),
      2 => const RiderHubScreen(),
      3 => const DineOutHubScreen(),
      4 => const ProfileScreen(),
      _ => const HomeDashboardScreen(),
    };

    // A bottom-tab change is a root navigation change, not a new page in the
    // current tab's back stack. This prevents duplicate tabs/screens building up.
    replaceAllWith(context, page);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEDF0F5))),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: List.generate(_items.length, (index) {
              final item = _items[index];
              final active = index == activeIndex;
              final color = active ? OxroColors.orange : const Color(0xFF5B6B82);
              return Expanded(
                child: InkWell(
                  onTap: () => _openDestination(context, index),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(item.icon, size: 22, color: color),
                      const SizedBox(height: 2),
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                          color: color,
                        ),
                      ),
                      if (active)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeInOut,
                          margin: const EdgeInsets.only(top: 2),
                          width: 42,
                          height: 3,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(2),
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
}
