import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/router/oxro_page_route.dart';
import '../../../../app/session/session_service.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../analytics/presentation/screens/analytics_screen.dart';
import '../../../../app/widgets/oxro_bottom_nav.dart';
import '../../../auth/presentation/screens/logout_success_screen.dart';
import '../../../orders/presentation/screens/orders_screen.dart';
import '../../../offers/presentation/screens/offers_screen.dart';
import '../../../notifications/presentation/screens/notifications_screen.dart';
import '../../../placeholders/presentation/screens/placeholder_screens.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
import '../../data/dashboard_models.dart';
import '../../data/dashboard_repository.dart';
import '../../../notifications/data/notifications_repository.dart';
import '../widgets/dashboard_charts.dart';

class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({super.key, this.repository = const DashboardRepository()});

  final DashboardRepository repository;

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen>
    with TickerProviderStateMixin {
  String _restaurant = 'Royal Bites Restaurant';
  String _locationLine1 = 'Fairlands, Salem';
  String _locationLine2 = 'Tamil Nadu · 636016';
  bool _isOpen = true;
  bool _locationPressed = false;
  DashboardStats _stats = DashboardStats.fallback();
  List<TopDish> _dishes = TopDish.fallbackList;
  LiveOrder _liveOrder = LiveOrder.fallback;
  String _filter = 'Today';
  int _unreadCount = 0;
  Timer? _liveTimer;
  late final AnimationController _cardsController;
  late final List<Animation<double>> _cardFades;
  late final List<Animation<double>> _cardScales;

  @override
  void initState() {
    super.initState();
    _cardsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _cardFades = List.generate(4, (i) {
      final start = i * 0.12;
      return CurvedAnimation(
        parent: _cardsController,
        curve: Interval(start, (start + 0.55).clamp(0.0, 1.0),
            curve: Curves.easeOut),
      );
    });
    _cardScales = List.generate(4, (i) {
      final start = i * 0.12;
      return Tween<double>(begin: 0.8, end: 1.0).animate(
        CurvedAnimation(
          parent: _cardsController,
          curve: Interval(start, (start + 0.6).clamp(0.0, 1.0),
              curve: Curves.easeOutBack),
        ),
      );
    });
    _cardsController.forward();
    _loadAll();
    _loadUnreadCount();
    _liveTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => _refreshLiveOrder(),
    );
  }

  Future<void> _loadUnreadCount() async {
    try {
      final items = await const NotificationsRepository().fetchNotifications();
      if (!mounted) return;
      setState(() => _unreadCount = items.where((e) => !e.isRead).length);
    } catch (_) {}
  }

  @override
  void dispose() {
    _liveTimer?.cancel();
    _cardsController.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    final cached = await SessionService.partner();
    if (!mounted) return;
    final cachedName = (cached?['restaurantName'] as String?)?.trim();
    final area = (cached?['area'] as String?)?.trim();
    final city = (cached?['city'] as String?)?.trim();
    final state = (cached?['state'] as String?)?.trim();
    final pincode = (cached?['pincode'] as String?)?.trim();
    final hasAreaLocation =
        area != null && area.isNotEmpty && city != null && city.isNotEmpty;
    final open = await widget.repository.fetchOpenStatus();
    setState(() {
      if (cachedName != null && cachedName.isNotEmpty) {
        _restaurant = cachedName;
      }
      if (open != null) _isOpen = open;
      if (hasAreaLocation) {
        _locationLine1 = '$area, $city';
        final line2 = [
          if (state != null && state.isNotEmpty) state,
          if (pincode != null && pincode.isNotEmpty) pincode,
        ].join(' ? ');
        _locationLine2 = line2.isEmpty ? 'India' : line2;
      }
    });
    final results = await Future.wait([
      widget.repository.fetchStats(),
      widget.repository.fetchTopDishes(),
      widget.repository.fetchLiveOrder(),
    ]);
    if (!mounted) return;
    setState(() {
      _stats = results[0] as DashboardStats;
      _dishes = results[1] as List<TopDish>;
      _liveOrder = results[2] as LiveOrder;
    });
  }

  Future<void> _refreshLiveOrder() async {
    final order = await widget.repository.fetchLiveOrder();
    if (!mounted) return;
    setState(() => _liveOrder = order);
  }

  String _formatRevenue(double v) {
    final s = v.toStringAsFixed(0);
    final buf = StringBuffer();
    var count = 0;
    for (var i = s.length - 1; i >= 0; i--) {
      buf.write(s[i]);
      count++;
      if (count % 3 == 0 && i != 0) buf.write(',');
    }
    return '₹${buf.toString().split('').reversed.join()}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFCFF),
      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadAll,
              color: OxroColors.orange,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    _buildHeader(context),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: _buildLiveOrders(),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: _buildOverviewCard(),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: _buildPerformanceAndDishes(),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: _buildSystemStatus(),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: _buildSpecialOffer(),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
          const OxroBottomNav(activeIndex: 0),

        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0D2148), Color(0xFF081A3C), Color(0xFF050F28)],
        ),
      ),
      child: Stack(
          children: [
          Positioned(
            right: -70,
            bottom: -90,
            child: Container(
              width: 230,
              height: 230,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFFF7A1A).withValues(alpha: 0.45),
                    const Color(0xFFFF7A1A).withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              'assets/images/dashboard/logo_header.jpg',
                              height: 52,
                              width: 52,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'OXRO',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 2.5,
                                  height: 1,
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'RESTAURANT PARTNER',
                                style: TextStyle(
                                  color: OxroColors.orangeLight,
                                  fontSize: 6.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.6,
                                  height: 1,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const Spacer(),
                      _bellButton(context),
                      const SizedBox(width: 10),
                      _profileButton(context),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(child: _buildLocationBlock()),
                      const SizedBox(width: 12),
                      _buildOpenClosedToggle(),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Welcome Back!',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    _restaurant,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(
                                  Icons.verified_rounded,
                                  size: 17,
                                  color: Color(0xFF2FA4F2),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            const Text(
                              "Let's grow your business together \u{1F680}",
                              style: TextStyle(
                                color: Color(0xFFC4D2E8),
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 4,
                        child: Image.asset(
                          'assets/images/dashboard/biryani_hero.png',
                          height: 132,
                          width: double.infinity,
                          fit: BoxFit.contain,
                          alignment: Alignment.center,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _buildQuickActions(context),
                ],
              ),
            ),
          ),
        ],
        ),
    );
  }

  Widget _buildLocationBlock() {
    return GestureDetector(
      onTapDown: (_) => setState(() => _locationPressed = true),
      onTapUp: (_) => setState(() => _locationPressed = false),
      onTapCancel: () => setState(() => _locationPressed = false),
      child: AnimatedScale(
        scale: _locationPressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        child: AnimatedOpacity(
          opacity: _locationPressed ? 0.75 : 1.0,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.14),
                    width: 1,
                  ),
                ),
                child: const Icon(
                  Icons.location_on_rounded,
                  size: 12,
                  color: OxroColors.orangeLight,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _locationLine1,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.1,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      _locationLine2,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFFC4D2E8),
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.2,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOpenClosedToggle() {
    final isOpen = _isOpen;
    const duration = Duration(milliseconds: 250);
    const curve = Curves.easeInOut;
    return Semantics(
      toggled: isOpen,
      label: isOpen ? 'Restaurant open' : 'Restaurant closed',
      child: GestureDetector(
        onTap: () async {
          final next = !_isOpen;
          setState(() => _isOpen = next);
          final saved = await widget.repository.setOpenStatus(next);
          if (!mounted) return;
          if (saved != next) {
            setState(() => _isOpen = saved);
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not update open/closed status on the server.')));
          }
        },
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: duration,
          curve: curve,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: isOpen
                ? const Color(0xFF10B981).withValues(alpha: 0.14)
                : const Color(0xFFEF4444).withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isOpen
                  ? const Color(0xFF10B981).withValues(alpha: 0.45)
                  : const Color(0xFFEF4444).withValues(alpha: 0.45),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: duration,
                curve: curve,
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isOpen
                      ? const Color(0xFF34D399)
                      : const Color(0xFFF87171),
                  boxShadow: isOpen
                      ? [
                          const BoxShadow(
                            color: Color(0x5534D399),
                            blurRadius: 6,
                            spreadRadius: 0.5,
                          ),
                        ]
                      : [
                          const BoxShadow(
                            color: Color(0x55F87171),
                            blurRadius: 6,
                            spreadRadius: 0.5,
                          ),
                        ],
                ),
              ),
              const SizedBox(width: 6),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: child,
                ),
                child: Text(
                  isOpen ? 'Open' : 'Closed',
                  key: ValueKey<bool>(isOpen),
                  style: TextStyle(
                    color: isOpen
                        ? const Color(0xFF6EE7B7)
                        : const Color(0xFFFCA5A5),
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              AnimatedContainer(
                duration: duration,
                curve: curve,
                width: 34,
                height: 19,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: isOpen
                      ? const Color(0xFF10B981)
                      : const Color(0xFFEF4444),
                ),
                child: AnimatedAlign(
                  duration: duration,
                  curve: curve,
                  alignment:
                      isOpen ? Alignment.centerRight : Alignment.centerLeft,
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey<bool>(isOpen),
                    tween: Tween<double>(begin: 0.8, end: 1.0),
                    duration: duration,
                    curve: Curves.easeOut,
                    builder: (context, scale, child) => Transform.scale(
                      scale: scale,
                      child: child,
                    ),
                    child: Container(
                      width: 15,
                      height: 15,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x55000000),
                            blurRadius: 3,
                            offset: Offset(0, 1),
                          ),
                        ],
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

  Widget _bellButton(BuildContext context) {
    return InkResponse(
      onTap: () async {
        await pushScreen(context, const NotificationsScreen());
        _loadUnreadCount();
      },
      radius: 26,
      child: SizedBox(
        width: 46,
        height: 46,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            const Icon(
              Icons.notifications_none_rounded,
              color: Colors.white,
              size: 29,
            ),
            if (_unreadCount > 0)
              Positioned(
                top: 2,
                right: 2,
                child: Container(
                  width: 19,
                  height: 19,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF3B30),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _unreadCount > 9 ? '9+' : '$_unreadCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
              ),
            ),
        ],
        ),
      ),
    );
  }

  Widget _profileButton(BuildContext context) {
    return InkWell(
      key: const Key('profile_button'),
      borderRadius: BorderRadius.circular(24),
      onTap: () => _showProfileSheet(context),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF3B5A85), width: 2),
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/images/dashboard/profile.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 2),
          const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: Colors.white,
            size: 20,
          ),
        ],
      ),
    );
  }

  void _showProfileSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    radius: 24,
                    backgroundImage: AssetImage(
                      'assets/images/dashboard/profile.png',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _restaurant,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: OxroColors.text,
                          ),
                        ),
                        const Text(
                          'Verified Partner',
                          style: TextStyle(
                            fontSize: 12,
                            color: OxroColors.green,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(
                  Icons.settings_outlined,
                  color: OxroColors.navy,
                ),
                title: const Text('Settings'),
                onTap: () {
                  Navigator.of(context).pop();
                  pushScreen(context, const ProfileScreen());
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.logout_rounded,
                  color: OxroColors.red,
                ),
                title: const Text('Logout'),
                onTap: () async {
                  Navigator.of(context).pop();
                  await SessionService.clearSession();
                  if (!context.mounted) return;
                  replaceAllWith(context, const LogoutSuccessScreen());
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final actions = [
      (
        icon: Icons.room_service_rounded,
        label: 'Manage\nMenu',
        bg: const Color(0xFFFFE3D1),
        fg: const Color(0xFFFF6A00),
        onTap: () => pushScreen(context, const MenuScreen()),
      ),
      (
        icon: Icons.local_offer_rounded,
        label: 'View\nOrders',
        bg: const Color(0xFFE3EAFA),
        fg: const Color(0xFF3B82F6),
        onTap: () => pushScreen(context, const OrdersScreen()),
      ),
      (
        icon: Icons.bar_chart_rounded,
        label: 'Analytics',
        bg: const Color(0xFFEFEBFC),
        fg: const Color(0xFF8B5CF6),
        onTap: () => pushScreen(context, const AnalyticsScreen()),
      ),
      (
        icon: Icons.card_giftcard_rounded,
        label: 'Manage\nOffers',
        bg: const Color(0xFFEBF8EE),
        fg: const Color(0xFF22C55E),
        onTap: () => pushScreen(context, const OffersScreen()),
      ),
    ];

    return Row(
      children: [
        for (var i = 0; i < actions.length; i++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: FadeTransition(
                opacity: _cardFades[i],
                child: ScaleTransition(
                  scale: _cardScales[i],
                  child: _PressableCard(
                    child: Material(
                      color: actions[i].bg,
                      borderRadius: BorderRadius.circular(20),
                      elevation: 3,
                      shadowColor: Colors.black.withValues(alpha: 0.10),
                      child: InkWell(
                        onTap: actions[i].onTap,
                        borderRadius: BorderRadius.circular(20),
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 6,
                              horizontal: 4,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(actions[i].icon, size: 24, color: actions[i].fg),
                                const SizedBox(height: 4),
                                Text(
                                  actions[i].label,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  style: const TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1E293B),
                                    height: 1.1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildOverviewCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFFFFD3A0), Color(0xFFFFE7CF), Color(0xFFFFF3E8)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF9E4A).withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.bar_chart_rounded,
                color: Color(0xFFFF6A00),
                size: 22,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  "Today's Overview",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF102A43),
                  ),
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (v) => setState(() => _filter = v),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'Today', child: Text('Today')),
                  PopupMenuItem(value: 'This Week', child: Text('This Week')),
                ],
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFEAD9CB)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _filter,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF102A43),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 16,
                        color: Color(0xFF102A43),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: _statCell(
                  leading: const Icon(
                    Icons.restaurant_rounded,
                    color: Color(0xFFFF6A00),
                    size: 26,
                  ),
                  value: '${_stats.totalOrders}',
                  delta: '+${_stats.ordersDeltaPct.toStringAsFixed(0)}%',
                  caption: 'Total Orders',
                ),
              ),
              _verticalDivider(),
              Expanded(
                flex: 2,
                child: _statCell(
                  leading: Container(
                    width: 30,
                    height: 30,
                    decoration: const BoxDecoration(
                      color: Color(0xFF0B1F3F),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      '₹',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  value: _formatRevenue(_stats.totalRevenue),
                  delta: '+${_stats.revenueDeltaPct.toStringAsFixed(0)}%',
                  caption: 'Total Revenue',
                ),
              ),
              _verticalDivider(),
              Expanded(
                child: _statCell(
                  leading: const Icon(
                    Icons.star_rounded,
                    color: Color(0xFFF5A623),
                    size: 30,
                  ),
                  value: _stats.customerRating.toStringAsFixed(1),
                  delta: null,
                  caption: 'Customer Rating',
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 112,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                WeeklyRevenueChart(
                  values: _stats.weeklyRevenue,
                  labels: _stats.weekdayLabels,
                  activeIndex: _stats.weekdayLabels.length - 1,
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0B1F3F),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _formatRevenue(_stats.totalRevenue),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _verticalDivider() =>
      Container(width: 1, height: 48, color: const Color(0xFFEDD9CB));

  Widget _statCell({
    required Widget leading,
    required String value,
    required String? delta,
    required String caption,
  }) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            leading,
            const SizedBox(width: 6),
            Flexible(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Flexible(
                    child: Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                        color: Color(0xFF102A43),
                      ),
                    ),
                  ),
                  if (delta != null) ...[
                    const SizedBox(width: 4),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.arrow_upward_rounded,
                            size: 11,
                            color: Color(0xFF16A34A),
                          ),
                          Text(
                            delta.replaceFirst('+', ''),
                            style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF16A34A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          caption,
          style: const TextStyle(
            fontSize: 10,
            color: Color(0xFF7A6A5C),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildPerformanceAndDishes() {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 10,
            child: _buildPerformanceCard(),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 11,
            child: _buildTopDishesCard(),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceCard() {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF12254E), Color(0xFF060F28)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF060F28).withValues(alpha: 0.35),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.emoji_events_rounded, size: 15, color: Color(0xFFFFC53D)),
              const SizedBox(width: 6),
              const Flexible(
                child: Text(
                  'Your Performance',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '+${_stats.performanceDeltaPct.toStringAsFixed(0)}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  height: 1,
                ),
              ),
              const SizedBox(width: 4),
              const Padding(
                padding: EdgeInsets.only(bottom: 2),
                child: Icon(
                  Icons.arrow_upward_rounded,
                  color: Color(0xFF2FD07F),
                  size: 16,
                ),
              ),
              const Spacer(),
              PerformanceBars(bars: _stats.performanceBars),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'vs last week',
            style: TextStyle(
              color: Color(0xFF9DB1D0),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: Material(
              color: const Color(0xFF1D3260),
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => pushScreen(context, const AnalyticsScreen()),
                                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 9),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          'View Details',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 13,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopDishesCard() {
    const badgeColors = [
      Color(0xFFFF6A00),
      Color(0xFF7C8BA1),
      Color(0xFFB4530A),
    ];
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF1E6), Color(0xFFFFFDFB)],
        ),
        border: Border.all(color: const Color(0xFFF3E2D4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(
                'assets/images/dashboard/top_dishes_bowl.png',
                height: 18,
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Top Dishes',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF102A43),
                  ),
                ),
              ),
              const Spacer(),
              InkWell(
                onTap: () => pushScreen(context, const MenuScreen()),
                borderRadius: BorderRadius.circular(8),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'See All',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF102A43),
                        ),
                      ),
                      SizedBox(width: 2),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 12,
                        color: Color(0xFF102A43),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (var i = 0; i < _dishes.length; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.asset(
                                _dishes[i].imageAsset,
                                width: double.infinity,
                                height: 64,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: -4,
                              left: -4,
                              child: Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  color: badgeColors[i % badgeColors.length],
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 1.5,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  '${_dishes[i].rank}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          height: 24,
                          child: Text(
                            _dishes[i].name,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF102A43),
                              height: 1.15,
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${_dishes[i].orders} orders',
                          style: const TextStyle(
                            fontSize: 9.5,
                            color: Color(0xFF7A6A5C),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSystemStatus() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFE2F7E8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFC4EDD2)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: Color(0xFF22C55E),
            size: 34,
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Service health',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF123B24),
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Check live backend and database status.',
                  style: TextStyle(
                    fontSize: 10.5,
                    color: Color(0xFF3F5A4A),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: () => pushScreen(context, const SystemStatusScreen()),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF16A34A),
              side: const BorderSide(color: Color(0xFF22C55E), width: 1.4),
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              minimumSize: Size.zero,
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'View Status',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(width: 3),
                Icon(Icons.arrow_forward_rounded, size: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveOrders() {
    final stage = _liveOrder.stage;
    final steps = [
      (icon: Icons.restaurant_rounded, label: 'New Order', sub: '#${_liveOrder.id}'),
      (icon: Icons.soup_kitchen_rounded, label: 'Preparing', sub: null),
      (icon: Icons.delivery_dining_rounded, label: 'On the Way', sub: null),
      (icon: Icons.check_rounded, label: 'Delivered', sub: null),
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDF0F5)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0B1F3F).withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.two_wheeler_rounded,
                size: 18,
                color: Color(0xFF102A43),
              ),
              const SizedBox(width: 5),
              const Flexible(
                child: Text(
                  'Live Orders',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF102A43),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE2F7E8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.circle,
                      size: 6,
                      color: Color(0xFF22C55E),
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Online',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF16A34A),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              InkWell(
                onTap: () => pushScreen(context, const OrdersScreen()),
                borderRadius: BorderRadius.circular(8),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                  child: Row(
                    children: [
                      Text(
                        'See All',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF102A43),
                        ),
                      ),
                      SizedBox(width: 3),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 13,
                        color: Color(0xFF102A43),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(steps.length * 2 - 1, (i) {
                    if (i.isOdd) {
                      final before = i ~/ 2;
                      final done = before < stage;
                      return SizedBox(
                        height: 34,
                        child: Center(
                          child: Icon(
                            Icons.keyboard_double_arrow_right_rounded,
                            size: 16,
                            color: done
                                ? const Color(0xFFFF6A00)
                                : const Color(0xFF22C55E),
                          ),
                        ),
                      );
                    }
                    final index = i ~/ 2;
                    return _liveStep(
                      icon: steps[index].icon,
                      label: steps[index].label,
                      sub: steps[index].sub,
                      index: index,
                      stage: stage,
                    );
                  }),
                ),
              ),
              Container(
                margin: const EdgeInsets.only(left: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE9D6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Order Amount',
                      style: TextStyle(
                        fontSize: 9.5,
                        color: Color(0xFF7A6A5C),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatRevenue(_liveOrder.amount),
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF102A43),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _liveStep({
    required IconData icon,
    required String label,
    required String? sub,
    required int index,
    required int stage,
  }) {
    final isDelivered = index == 3;
    final reached = index <= stage;
    Color iconColor;
    Widget iconWidget;
    if (index == 0) {
      iconWidget = Container(
        width: 34,
        height: 34,
        decoration: const BoxDecoration(
          color: Color(0xFFFF6A00),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 17, color: Colors.white),
      );
    } else if (isDelivered && reached) {
      iconWidget = Container(
        width: 34,
        height: 34,
        decoration: const BoxDecoration(
          color: Color(0xFF22C55E),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 19, color: Colors.white),
      );
    } else {
      iconColor = reached ? const Color(0xFF102A43) : const Color(0xFF9AA5B1);
      iconWidget = Icon(icon, size: 28, color: iconColor);
    }

    return Expanded(
      child: Column(
        children: [
          SizedBox(height: 34, child: Center(child: iconWidget)),
          const SizedBox(height: 4),
          SizedBox(
            height: 26,
            child: Center(
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF102A43),
                  height: 1.1,
                ),
              ),
            ),
          ),
          if (sub != null)
            Text(
              sub,
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: Color(0xFF42546B),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSpecialOffer() {
    const notchColor = Color(0xFFFBFCFF);
    return Container(
      height: 96,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF12254E), Color(0xFF060F28)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF060F28).withValues(alpha: 0.35),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned(
            left: 86,
            top: 12,
            bottom: 12,
            child: SizedBox(
              width: 1.5,
              child: _DashedDivider(),
            ),
          ),
          const Positioned(
            left: 78.5,
            top: -9,
            child: _Notch(color: notchColor),
          ),
          const Positioned(
            left: 78.5,
            bottom: -9,
            child: _Notch(color: notchColor),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
            child: Row(
              children: [
                Container(
                  width: 56,
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFFFFB020), Color(0xFFFF7A1A)],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFF7A1A).withValues(alpha: 0.45),
                              blurRadius: 10,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.confirmation_number_rounded,
                          size: 20,
                          color: Color(0xFF3A2500),
                        ),
                      ),
                      const SizedBox(height: 3),
                      const Text(
                        'OFFER',
                        style: TextStyle(
                          color: Color(0xFFFFB020),
                          fontSize: 8,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Special Offers for Partners',
                        maxLines: 2,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.1,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 3),
                      const Text(
                        'Exclusive partner offers to boost your orders',
                        maxLines: 2,
                        style: TextStyle(
                          color: Color(0xFFC4D2E8),
                          fontSize: 9,
                          fontWeight: FontWeight.w500,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => pushScreen(context, const OffersScreen()),
                    child: Ink(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFFFFD60A), Color(0xFFFFA800)],
                        ),
                        borderRadius: BorderRadius.all(Radius.circular(18)),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Know More',
                              style: TextStyle(
                                color: Color(0xFF3A2500),
                                fontSize: 10.5,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 13,
                              color: Color(0xFF3A2500),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


}

class _DashedDivider extends StatelessWidget {
  const _DashedDivider();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _DashPainter());
  }
}

class _DashPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x66FFFFFF)
      ..strokeWidth = 1.5;
    const dashHeight = 5.0;
    const gap = 4.0;
    var y = 0.0;
    while (y < size.height) {
      canvas.drawLine(
        Offset(size.width / 2, y),
        Offset(size.width / 2, (y + dashHeight).clamp(0, size.height)),
        paint,
      );
      y += dashHeight + gap;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Notch extends StatelessWidget {
  const _Notch({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _PressableCard extends StatefulWidget {
  const _PressableCard({required this.child});

  final Widget child;

  @override
  State<_PressableCard> createState() => _PressableCardState();
}

class _PressableCardState extends State<_PressableCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 160),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.92).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _press() => _controller.forward();
  void _release() => _controller.reverse();

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _press(),
      onPointerUp: (_) => _release(),
      onPointerCancel: (_) => _release(),
      child: ScaleTransition(scale: _scale, child: widget.child),
    );
  }
}
