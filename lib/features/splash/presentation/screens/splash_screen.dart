import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/router/oxro_page_route.dart';
import '../../../../app/session/session_service.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../dashboard/presentation/screens/home_dashboard_screen.dart';
import '../../../welcome/presentation/screens/welcome_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _logoController;
  late final AnimationController _taglineController;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _taglineOpacity;
  late final Animation<Offset> _taglineOffset;

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _taglineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _logoScale = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeOutBack),
    );
    _logoOpacity = CurvedAnimation(
      parent: _logoController,
      curve: Curves.easeOut,
    );
    _taglineOpacity = CurvedAnimation(
      parent: _taglineController,
      curve: Curves.easeOut,
    );
    _taglineOffset =
        Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _taglineController,
            curve: Curves.easeOutCubic,
          ),
        );

    _logoController.forward().then((_) {
      if (mounted) _taglineController.forward();
    });

    Timer(const Duration(milliseconds: 2400), _navigateNext);
  }

  Future<void> _navigateNext() async {
    if (!mounted) return;
    final hasSession = await SessionService.hasActiveSession();
    if (!mounted) return;
    replaceAllWith(
      context,
      hasSession ? const HomeDashboardScreen() : const WelcomeScreen(),
    );
  }

  @override
  void dispose() {
    _logoController.dispose();
    _taglineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OxroColors.navyDark,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF051D47), Color(0xFF0A3A6E), Color(0xFF0A84FF)],
            stops: [0.0, 0.55, 1.0],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final maxHeight = constraints.maxHeight;
              final maxWidth = constraints.maxWidth;
              final logoSize = (maxHeight * 0.19).clamp(96.0, 152.0);
              final titleSize = (maxHeight * 0.066).clamp(38.0, 52.0);
              final loaderWidth = (maxWidth * 0.36).clamp(96.0, 160.0);
              final verticalGap = (maxHeight * 0.028).clamp(8.0, 32.0);

              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: maxHeight,
                    maxWidth: 560,
                  ),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(height: verticalGap),
                          FadeTransition(
                            opacity: _logoOpacity,
                            child: ScaleTransition(
                              scale: _logoScale,
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(
                                    logoSize * 0.24,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x5500A6FB),
                                      blurRadius: 70,
                                      spreadRadius: 6,
                                    ),
                                  ],
                                ),
                                padding: EdgeInsets.all(logoSize * 0.04),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(
                                    logoSize * 0.2,
                                  ),
                                  child: Image.asset(
                                    'assets/images/dashboard/logo_header.jpg',
                                    height: logoSize,
                                    width: logoSize,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: verticalGap * 1.4),
                          FadeTransition(
                            opacity: _taglineOpacity,
                            child: SlideTransition(
                              position: _taglineOffset,
                              child: Column(
                                children: [
                                  Text(
                                    'OXRO',
                                    maxLines: 1,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: titleSize,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 3,
                                      height: 1,
                                    ),
                                  ),
                                  SizedBox(height: verticalGap * 0.5),
                                  const Text(
                                    'RESTAURANT PARTNER',
                                    maxLines: 1,
                                    style: TextStyle(
                                      color: OxroColors.orangeLight,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 4,
                                    ),
                                  ),
                                  SizedBox(height: verticalGap),
                                  const Text(
                                    'Cook · Manage · Grow',
                                    maxLines: 1,
                                    style: TextStyle(
                                      color: Color(0xFFB8C6DC),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: verticalGap * 1.6),
                          _SplashLoader(width: loaderWidth),
                          SizedBox(height: verticalGap),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SplashLoader extends StatefulWidget {
  const _SplashLoader({required this.width});

  final double width;

  @override
  State<_SplashLoader> createState() => _SplashLoaderState();
}

class _SplashLoaderState extends State<_SplashLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.25, end: 1).animate(_controller),
      child: SizedBox(
        width: widget.width,
        child: const LinearProgressIndicator(
          minHeight: 3,
          borderRadius: BorderRadius.all(Radius.circular(2)),
          backgroundColor: Color(0xFF12325A),
          color: OxroColors.orange,
        ),
      ),
    );
  }
}
