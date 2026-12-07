import 'package:flutter/material.dart';

import 'theme/app_theme.dart';
import '../features/splash/presentation/screens/splash_screen.dart';

class RestaurantPartnerApp extends StatelessWidget {
  const RestaurantPartnerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OXRO Restaurant Partner',
      debugShowCheckedModeBanner: false,
      theme: OxroTheme.light(),
      home: const SplashScreen(),
    );
  }
}
