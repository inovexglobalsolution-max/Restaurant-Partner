import 'package:flutter/material.dart';

import 'package:restaurant_partner/app/theme/app_colors.dart';
import 'package:restaurant_partner/features/dashboard/presentation/screens/home_dashboard_screen.dart';
import 'package:restaurant_partner/features/orders/presentation/screens/orders_screen.dart';
import 'package:restaurant_partner/features/profile/presentation/screens/profile_screen.dart';
import 'package:restaurant_partner/app/router/oxro_page_route.dart';
import 'package:restaurant_partner/features/rider/presentation/screens/rider_hub_screen.dart';
import 'package:restaurant_partner/features/dineout/presentation/screens/dineout_hub_screen.dart';

class OxroBottomNav extends StatelessWidget {
  const OxroBottomNav({super.key, required this.activeIndex});

  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    final items = [
      (icon: Icons.home_rounded, label: 'Home'),
      (icon: Icons.shopping_bag_outlined, label: 'Orders'),
      (icon: Icons.delivery_dining_rounded, label: 'Rider'),
      (icon: Icons.settings_outlined, label: 'Settings'),
      (icon: Icons.table_restaurant_rounded, label: 'Dineout'),
    ];

    void onTap(int index) {
      if (index == activeIndex) return;
      switch (index) {
        case 0:
          pushScreen(context, const HomeDashboardScreen());
        case 1:
          pushScreen(context, const OrdersScreen());
        case 2:
          pushScreen(context, const RiderHubScreen());
        case 3:
          pushScreen(context, const ProfileScreen());
        case 4:
          pushScreen(context, const DineOutHubScreen());
      }
    }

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
            children: List.generate(items.length, (i) {
              final item = items[i];
              final active = i == activeIndex;
              final color = active
                  ? OxroColors.orange
                  : const Color(0xFF5B6B82);
              return Expanded(
                child: InkWell(
                  onTap: () => onTap(i),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(item.icon, size: 22, color: color),
                      const SizedBox(height: 2),
                      Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: active
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: color,
                        ),
                      ),
                      if (active)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeInOut,
                          margin: const EdgeInsets.only(top: 2),
                          width: 56,
                          height: 3,
                          decoration: const BoxDecoration(
                            color: OxroColors.orange,
                            borderRadius: BorderRadius.all(Radius.circular(2)),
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
