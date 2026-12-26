import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'theme/app_theme.dart';
import '../features/analytics/presentation/screens/analytics_screen.dart';
import '../features/analytics/presentation/screens/payouts_screen.dart';
import '../features/dashboard/presentation/screens/home_dashboard_screen.dart';
import '../features/dineout/presentation/screens/dineout_hub_screen.dart';
import '../features/dineout/state/dineout_store.dart';
import '../features/menu/presentation/screens/manage_menu_screen.dart';
import '../features/offers/presentation/screens/offers_screen.dart';
import '../features/orders/data/delivery_order_store.dart';
import '../features/orders/presentation/screens/orders_screen.dart';
import '../features/splash/presentation/screens/splash_screen.dart';
import '../partner_port/screens/hub_screen.dart';

class RestaurantPartnerApp extends StatelessWidget {
  const RestaurantPartnerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) {
          final store = DineOutStore();
          store.syncFromApi();
          return store;
        }),
        ChangeNotifierProvider(create: (_) => DeliveryOrdersStore()),
      ],
      child: MaterialApp(
        title: 'OXRO Restaurant Partner',
        debugShowCheckedModeBanner: false,
        theme: OxroTheme.light(),
        home: const SplashScreen(),
        routes: {
          '/home': (_) => const HomeDashboardScreen(),
          '/hub': (_) => const PartnerHubScreen(),
          '/menu': (_) => const ManageMenuScreen(),
          '/analytics': (_) => const AnalyticsScreen(),
          '/payouts': (_) => const PayoutsScreen(),
          '/offers': (_) => const ManageOffersScreen(),
          '/orders': (_) => const OrdersScreen(),
          '/dineout': (_) => const DineOutHubScreen(),
        },
      ),
    );
  }
}
