import 'package:flutter/material.dart';
import 'package:restaurant_partner/app/widgets/oxro_bottom_nav.dart' as app_nav;

/// Keeps the new Analytics/Payouts screens on the existing OXRO app navigation.
/// Analytics and Payouts are opened from the Analytics area, so Home remains
/// the active top-level destination while the original five-tab navigation
/// continues to route to the existing app screens.
class PartnerBottomNav extends StatelessWidget {
  const PartnerBottomNav({super.key, this.selected = -1});

  final int selected;

  @override
  Widget build(BuildContext context) {
    return const app_nav.OxroBottomNav(activeIndex: 0);
  }
}
