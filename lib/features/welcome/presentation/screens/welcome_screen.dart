import 'package:flutter/material.dart';

import '../../../../app/router/oxro_page_route.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../auth/presentation/screens/login_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OxroColors.navyDark,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxHeight = constraints.maxHeight;
            final maxWidth = constraints.maxWidth;
            final logoSize = (maxHeight * 0.17).clamp(88.0, 132.0);
            final titleSize = (maxHeight * 0.055).clamp(34.0, 44.0);
            final buttonWidth = maxWidth > 560 ? 480.0 : double.infinity;

            return ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 560),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
                child: Column(
                  children: [
                    const Spacer(flex: 2),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(logoSize * 0.22),
                      child: Image.asset(
                        'assets/images/dashboard/logo_header.jpg',
                        height: logoSize,
                        width: logoSize,
                        fit: BoxFit.cover,
                      ),
                    ),
                    SizedBox(height: logoSize * 0.22),
                    Text(
                      'OXRO',
                      maxLines: 1,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: titleSize,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Restaurant Partner',
                      maxLines: 1,
                      style: TextStyle(
                        color: OxroColors.orangeLight,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Cook · Manage · Grow',
                      maxLines: 1,
                      style: TextStyle(color: Color(0xFFB8C6DC), fontSize: 14),
                    ),
                    const Spacer(flex: 3),
                    SizedBox(
                      width: buttonWidth,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: OxroColors.orangeGradient,
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x59FF6A00),
                              blurRadius: 18,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        child: FilledButton(
                          onPressed: () =>
                              pushScreen(context, const LoginScreen()),
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                          ),
                          child: const Text('Get Started'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
