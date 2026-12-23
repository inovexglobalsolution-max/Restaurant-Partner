import 'package:flutter/material.dart';

import 'package:restaurant_partner/app/router/oxro_page_route.dart';
import 'package:restaurant_partner/features/dashboard/presentation/screens/home_dashboard_screen.dart';
import 'package:restaurant_partner/features/dineout/presentation/screens/dineout_hub_screen.dart';
import 'package:restaurant_partner/features/profile/presentation/screens/profile_screen.dart';
import 'package:restaurant_partner/features/rider/presentation/screens/rider_hub_screen.dart';

void goPartnerHome(BuildContext context) =>
    replaceAllWith(context, const HomeDashboardScreen());

void goPartnerOrders(BuildContext context) =>
    Navigator.pushNamedAndRemoveUntil(context, '/orders', (_) => false);

void goPartnerRider(BuildContext context) =>
    pushScreen(context, const RiderHubScreen());

void goPartnerSettings(BuildContext context) =>
    pushScreen(context, const ProfileScreen());

void goPartnerDineout(BuildContext context) =>
    pushScreen(context, const DineOutHubScreen());

void goPartnerDestination(BuildContext context, String destination) {
  switch (destination) {
    case 'home':
      goPartnerHome(context);
    case 'orders':
      goPartnerOrders(context);
    case 'rider':
      goPartnerRider(context);
    case 'settings':
      goPartnerSettings(context);
    case 'dineout':
      goPartnerDineout(context);
  }
}
