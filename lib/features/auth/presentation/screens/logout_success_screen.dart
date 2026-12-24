import 'package:flutter/material.dart';

import '../../../../app/router/oxro_page_route.dart';
import '../../../../app/theme/app_colors.dart';
import 'login_screen.dart';

class LogoutSuccessScreen extends StatelessWidget {
  const LogoutSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Semantics(
                        label: 'Logged out successfully',
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0.6, end: 1.0),
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeOutCubic,
                          builder: (context, scale, child) => Opacity(
                            opacity: scale.clamp(0.0, 1.0),
                            child: Transform.scale(scale: scale, child: child),
                          ),
                          child: Container(
                            width: 108,
                            height: 108,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: OxroColors.green,
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x3316A34A),
                                  blurRadius: 28,
                                  spreadRadius: 2,
                                  offset: Offset(0, 6),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              size: 56,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      const Text(
                        'Logged Out\nSuccessfully!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: OxroColors.navyDark,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          height: 1.25,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Thank you for using OXRO\nRestaurant Partner App',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: OxroColors.muted,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                height: 52,
                width: double.infinity,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: OxroColors.orangeGradient,
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x55FF6A00),
                        blurRadius: 16,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () =>
                          replaceAllWith(context, const LoginScreen()),
                      child: const Center(
                        child: Text(
                          'Back to Login',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
