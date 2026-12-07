import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../menu/presentation/screens/menu_screen.dart';

class OxroPlaceholderScreen extends StatelessWidget {
  const OxroPlaceholderScreen({
    super.key,
    required this.title,
    required this.icon,
    this.subtitle = 'This section is coming soon.',
  });

  final String title;
  final IconData icon;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OxroColors.pageBg,
      appBar: AppBar(
        backgroundColor: OxroColors.navyDark,
        foregroundColor: Colors.white,
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [OxroColors.orangeBright, OxroColors.orangeDeep],
                  ),
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(
                      color: OxroColors.orange.withValues(alpha: 0.35),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Icon(icon, size: 46, color: Colors.white),
              ),
              const SizedBox(height: 24),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: OxroColors.text,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: OxroColors.muted,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});
  @override
  Widget build(BuildContext context) => const ManageMenuScreen();
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) => const OxroPlaceholderScreen(
    title: 'Notifications',
    icon: Icons.notifications_rounded,
    subtitle: 'Order alerts, payouts and partner updates will appear here.',
  );
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) => const OxroPlaceholderScreen(
    title: 'Settings',
    icon: Icons.settings_rounded,
    subtitle: 'Restaurant profile, timings, payouts and preferences.',
  );
}

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});
  @override
  Widget build(BuildContext context) => const OxroPlaceholderScreen(
    title: 'Support',
    icon: Icons.headset_mic_rounded,
    subtitle: 'Chat with OXRO partner support, 24x7.',
  );
}

class SystemStatusScreen extends StatelessWidget {
  const SystemStatusScreen({super.key});
  @override
  Widget build(BuildContext context) => const OxroPlaceholderScreen(
    title: 'System Status',
    icon: Icons.verified_rounded,
    subtitle: 'All systems operational. Your restaurant is online.',
  );
}
