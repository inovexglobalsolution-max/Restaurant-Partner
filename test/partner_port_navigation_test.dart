import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:restaurant_partner/features/analytics/presentation/screens/analytics_screen.dart';
import 'package:restaurant_partner/features/analytics/presentation/screens/payouts_screen.dart';
import 'package:restaurant_partner/features/analytics/presentation/widgets/partner_bottom_nav.dart';
import 'package:restaurant_partner/features/dashboard/presentation/screens/home_dashboard_screen.dart';
import 'package:restaurant_partner/features/menu/presentation/screens/manage_menu_screen.dart';
import 'package:restaurant_partner/features/offers/presentation/screens/offers_screen.dart';
import 'package:restaurant_partner/features/orders/presentation/screens/orders_screen.dart';
import 'package:restaurant_partner/features/profile/presentation/screens/profile_screen.dart';
import 'package:restaurant_partner/features/dineout/presentation/screens/dineout_hub_screen.dart';
import 'package:restaurant_partner/features/dineout/state/dineout_store.dart';
import 'package:restaurant_partner/features/orders/data/delivery_order_store.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_partner/features/rider/presentation/screens/rider_hub_screen.dart';
import 'package:restaurant_partner/partner_port/screens/hub_screen.dart';
import 'package:restaurant_partner/partner_port/theme.dart';

Widget _app(Widget home) => MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DineOutStore()),
        ChangeNotifierProvider(create: (_) => DeliveryOrdersStore()),
      ],
      child: MaterialApp(
        key: UniqueKey(),
        home: home,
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
  }

  Future<void> open(WidgetTester tester, Widget screen) async {
    await tester.pumpWidget(_app(screen));
    await settle(tester);
  }

  testWidgets('back arrow on each ported screen returns to current dashboard', (
    WidgetTester tester,
  ) async {
    for (final screen in const <Widget>[
      ManageMenuScreen(),
      AnalyticsScreen(),
      ManageOffersScreen(),
    ]) {
      await open(tester, screen);
      await tester.tap(find.byIcon(Icons.arrow_back));
      await settle(tester);
      expect(
        find.byType(HomeDashboardScreen),
        findsOneWidget,
        reason: 'back from ${screen.runtimeType}',
      );
      expect(find.byType(PartnerHubScreen), findsNothing);
    }
  });


  testWidgets('Analytics History action opens payout history', (
    WidgetTester tester,
  ) async {
    await open(tester, const AnalyticsScreen());
    expect(find.text('History'), findsOneWidget);
    await tester.tap(find.text('History'));
    await settle(tester);
    expect(find.byType(PayoutsScreen), findsOneWidget);
    expect(find.text('Payouts'), findsOneWidget);
  });

  testWidgets('Orders is a bottom-navigation root and has no back arrow', (
    WidgetTester tester,
  ) async {
    await open(tester, const OrdersScreen());
    expect(find.byIcon(Icons.arrow_back), findsNothing);
    expect(find.byType(OxroBottomNav), findsOneWidget);
  });

  testWidgets('Home icon maps to current dashboard, not Partner Hub', (
    WidgetTester tester,
  ) async {
    await open(tester, const ManageMenuScreen());
    await tester.tap(find.byIcon(Icons.home_outlined));
    await settle(tester);
    expect(find.byType(HomeDashboardScreen), findsOneWidget);
    expect(find.byType(PartnerHubScreen), findsNothing);
  });

  testWidgets('Settings and Dineout open real pages without error toast', (
    WidgetTester tester,
  ) async {
    await open(tester, const ManageMenuScreen());
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await settle(tester);
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.textContaining('not included in this'), findsNothing);

    await open(tester, const ManageMenuScreen());
    await tester.tap(find.byIcon(Icons.table_restaurant_rounded));
    await settle(tester);
    expect(find.byType(DineOutHubScreen), findsOneWidget);
    expect(find.textContaining('not included in this'), findsNothing);
  });

  testWidgets('Orders screen nav also maps to real pages', (
    WidgetTester tester,
  ) async {
    await open(tester, const OrdersScreen());
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await settle(tester);
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.textContaining('not included in this'), findsNothing);
  });

  testWidgets('every nav icon maps correctly on all four screens', (
    WidgetTester tester,
  ) async {
    final destinations = <IconData, Type>{
      Icons.home_outlined: HomeDashboardScreen,
      Icons.shopping_bag_outlined: OrdersScreen,
      Icons.delivery_dining: RiderHubScreen,
      Icons.settings_outlined: ProfileScreen,
      Icons.table_restaurant_rounded: DineOutHubScreen,
    };
    for (final screen in const <Widget>[
      ManageMenuScreen(),
      AnalyticsScreen(),
      ManageOffersScreen(),
    ]) {
      for (final entry in destinations.entries) {
        await open(tester, screen);
        if (screen is AnalyticsScreen) {
          // Analytics uses the app bottom nav (rounded home/rider icons)
          // instead of the partner-port nav used by Menu/Offers.
          final analyticsIcon = switch (entry.key) {
            Icons.home_outlined => Icons.home_rounded,
            Icons.delivery_dining => Icons.delivery_dining_rounded,
            _ => entry.key,
          };
          await tester.tap(
            find.descendant(
              of: find.byType(PartnerBottomNav),
              matching: find.byIcon(analyticsIcon),
            ),
          );
          await settle(tester);
          if (entry.key == Icons.home_outlined) {
            // Home is the already-active destination in the app nav, so
            // tapping it intentionally keeps the current Analytics page.
            expect(
              find.byType(AnalyticsScreen),
              findsOneWidget,
              reason: '${screen.runtimeType} + ${entry.key}',
            );
          } else {
            expect(
              find.byType(entry.value),
              findsOneWidget,
              reason: '${screen.runtimeType} + ${entry.key}',
            );
          }
          expect(find.textContaining('not included in this'), findsNothing);
          continue;
        }
        await tester.tap(
          find.descendant(
            of: find.byType(OxroBottomNav),
            matching: find.byIcon(entry.key),
          ),
        );
        await settle(tester);
        expect(
          find.byType(entry.value),
          findsOneWidget,
          reason: '${screen.runtimeType} + ${entry.key}',
        );
        expect(find.textContaining('not included in this'), findsNothing);
      }
    }
  });
}
