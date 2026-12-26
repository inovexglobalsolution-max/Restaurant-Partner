import 'package:flutter/material.dart';

import 'package:restaurant_partner/app/router/oxro_page_route.dart';
import 'package:restaurant_partner/features/dashboard/presentation/screens/home_dashboard_screen.dart';
import 'package:restaurant_partner/features/dineout/presentation/screens/dineout_hub_screen.dart';
import 'package:restaurant_partner/features/orders/presentation/screens/orders_screen.dart';
import 'package:restaurant_partner/features/profile/presentation/screens/profile_screen.dart';
import 'package:restaurant_partner/features/rider/presentation/screens/rider_hub_screen.dart';

void goPartnerHome(BuildContext context) =>
    replaceAllWith(context, const HomeDashboardScreen());

void goPartnerOrders(BuildContext context) =>
    replaceAllWith(context, const OrdersScreen());

void goPartnerRider(BuildContext context) =>
    replaceAllWith(context, const RiderHubScreen());

void goPartnerDineout(BuildContext context) =>
    replaceAllWith(context, const DineOutHubScreen());

void goPartnerSettings(BuildContext context) =>
    replaceAllWith(context, const ProfileScreen());

void goPartnerDestination(BuildContext context, String destination) {
  switch (destination) {
    case 'home':
      goPartnerHome(context);
      break;
    case 'orders':
      goPartnerOrders(context);
      break;
    case 'rider':
      goPartnerRider(context);
      break;
    case 'dineout':
      goPartnerDineout(context);
      break;
    case 'settings':
      goPartnerSettings(context);
      break;
  }
}
