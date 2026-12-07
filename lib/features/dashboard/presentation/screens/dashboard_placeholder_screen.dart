import 'package:flutter/material.dart';

import '../../../../app/config/demo_config.dart';
import '../../../../app/router/oxro_page_route.dart';
import '../../../../app/session/session_service.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../auth/data/auth_repository.dart';
import '../../../auth/data/mock_auth_repository.dart';
import '../../../auth/data/real_auth_repository.dart';
import '../../../auth/presentation/screens/logout_success_screen.dart';

class DashboardPlaceholderScreen extends StatefulWidget {
  const DashboardPlaceholderScreen({super.key, AuthRepository? repository})
    : _repository =
          repository ??
          (kDemoAuth ? const MockAuthRepository() : const RealAuthRepository());

  final AuthRepository _repository;

  @override
  State<DashboardPlaceholderScreen> createState() =>
      _DashboardPlaceholderScreenState();
}

class _DashboardPlaceholderScreenState
    extends State<DashboardPlaceholderScreen> {
  String _name = '';
  String _restaurant = '';

  @override
  void initState() {
    super.initState();
    _loadSession();
  }

  Future<void> _loadSession() async {
    final cached = await SessionService.partner();
    if (!mounted) return;
    setState(() {
      _name = (cached?['name'] as String?)?.trim().isNotEmpty == true
          ? cached!['name'] as String
          : 'Partner';
      _restaurant =
          (cached?['restaurantName'] as String?)?.trim().isNotEmpty == true
          ? cached!['restaurantName'] as String
          : '';
    });
    try {
      final me = await widget._repository.fetchMe();
      if (!mounted) return;
      setState(() {
        final name = (me['name'] as String?)?.trim();
        final restaurant = (me['restaurantName'] as String?)?.trim();
        if (name != null && name.isNotEmpty) {
          _name = name;
        }
        if (restaurant != null && restaurant.isNotEmpty) {
          _restaurant = restaurant;
        }
      });
      await SessionService.savePartner(me);
    } catch (_) {
      // Offline or network error: keep the cached session.
    }
  }

  Future<void> _logout() async {
    await SessionService.clearSession();
    if (!mounted) return;
    replaceAllWith(context, const LogoutSuccessScreen());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF051D47),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0A2650), Color(0xFF051D47), Color(0xFF030F25)],
            stops: [0.0, 0.6, 1.0],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        'assets/images/logo.jpeg',
                        height: 34,
                        width: 34,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'OXRO Partner',
                        style: TextStyle(
                          color: Color(0xFFE8DCC9),
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    Ink(
                      decoration: BoxDecoration(
                        color: const Color(0x1FFFFFFF),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0x2EFFFFFF)),
                      ),
                      child: IconButton(
                        tooltip: 'Logout',
                        icon: const Icon(
                          Icons.logout_rounded,
                          size: 19,
                          color: Color(0xFFE8DCC9),
                        ),
                        onPressed: _logout,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                const Icon(
                  Icons.verified_rounded,
                  size: 44,
                  color: OxroColors.green,
                ),
                const SizedBox(height: 16),
                Text(
                  'Welcome, $_name',
                  maxLines: 2,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                    height: 1.2,
                  ),
                ),
                if (_restaurant.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    _restaurant,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: OxroColors.orangeLight,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                const Text(
                  'You are logged in. Orders, menu and analytics arrive in Phase 3.',
                  style: TextStyle(
                    color: Color(0xFFA9BDD6),
                    fontSize: 13.5,
                    height: 1.45,
                  ),
                ),
                const Spacer(),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
