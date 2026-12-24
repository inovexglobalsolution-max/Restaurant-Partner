import 'dart:convert';
import 'dart:typed_data';
import 'settings_subpages.dart';
import '../../../../app/widgets/oxro_bottom_nav.dart';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../app/router/oxro_page_route.dart';
import '../../../../app/session/session_service.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../auth/presentation/screens/logout_success_screen.dart';
import '../../../dashboard/data/dashboard_models.dart';
import '../../../../app/api/partner_api.dart';
import '../../../dashboard/data/dashboard_repository.dart';
import '../../../verification/presentation/screens/documentation_status_screen.dart';
import '../../../placeholders/presentation/screens/placeholder_screens.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with TickerProviderStateMixin {
  String _restaurant = 'Royal Kitchens';
  String _email = 'owner@restobite.in';
  String _phone = '+91 98401 23456';
  String _address = 'Anna Nagar, Chennai';
  Uint8List? _avatarBytes;
  bool _notifications = true;
  bool _riderUpdates = true;
  bool _promotions = false;
  bool _emailAlerts = true;

  DashboardStats _stats = DashboardStats.fallback();

  late final AnimationController _entrance;
  late final List<Animation<double>> _fades;
  late final List<Animation<Offset>> _slides;

  static const _fadeStarts = [
    0.00, 0.10, 0.18, 0.26, 0.32, 0.40, 0.46, 0.52, 0.58, 0.64, 0.70, 0.76,
  ];

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fades = List.generate(_fadeStarts.length, (i) {
      final start = _fadeStarts[i];
      return CurvedAnimation(
        parent: _entrance,
        curve: Interval(start, (start + 0.40).clamp(0.0, 1.0).toDouble(),
            curve: Curves.easeOutCubic),
      );
    });
    _slides = List.generate(_fadeStarts.length, (i) {
      return Tween<Offset>(
        begin: const Offset(0, 0.28),
        end: Offset.zero,
      ).animate(_fades[i]);
    });

    _entrance.forward();
    _loadProfile();
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final cached = await SessionService.partner();
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      final name = (cached?['restaurantName'] as String?)?.trim();
      final email = (cached?['email'] as String?)?.trim();
      final phone = (cached?['phone'] as String?)?.trim();
      final address = (cached?['address'] as String?)?.trim();
      final city = (cached?['city'] as String?)?.trim();
      if (name != null && name.isNotEmpty) _restaurant = name;
      if (email != null && email.isNotEmpty) _email = email;
      if (phone != null && phone.isNotEmpty) _phone = phone;
      if (address != null && address.isNotEmpty) {
        _address = address;
      } else if (city != null && city.isNotEmpty) {
        _address = city;
      }
      try { final encoded = cached?['profileAvatarBase64']; _avatarBytes = encoded is String ? base64Decode(encoded) : null; } catch (_) { _avatarBytes = null; }
      _notifications = prefs.getBool('pref_notifications') ?? true;
      _riderUpdates = prefs.getBool('pref_rider_updates') ?? true;
      _promotions = prefs.getBool('pref_promotions') ?? false;
      _emailAlerts = prefs.getBool('pref_email_alerts') ?? true;
    });
    try {
      final res = await PartnerApi.get('/partner/v1/auth/me');
      final p = res.body['partner'];
      if (p is Map) {
        final partner = Map<String, dynamic>.from(p);
        await SessionService.savePartner({...?cached, ...partner});
        if (!mounted) return;
        setState(() {
          final name = (partner['restaurantName'] as String?)?.trim();
          final email = (partner['email'] as String?)?.trim();
          final phone = (partner['phone'] as String?)?.trim();
          final city = (partner['city'] as String?)?.trim();
          if (name != null && name.isNotEmpty) _restaurant = name;
          if (email != null && email.isNotEmpty) _email = email;
          if (phone != null && phone.isNotEmpty) _phone = phone;
          if (city != null && city.isNotEmpty && (_address.isEmpty || _address == 'Anna Nagar, Chennai')) _address = city;
        });
      }
    } catch (_) {}
    try {
      final stats = await const DashboardRepository().fetchStats();
      if (mounted) setState(() => _stats = stats);
    } catch (_) {}
  }

  Future<void> _savePref(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery, maxWidth: 900, maxHeight: 900, imageQuality: 80);
    if (file == null) return;
    final data = await file.readAsBytes();
    final profile = await SessionService.partner() ?? {};
    await SessionService.savePartner({...profile, 'profileAvatarBase64': base64Encode(data)});
    if (!mounted) return;
    setState(() => _avatarBytes = data);
  }

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Logout', style: TextStyle(color: Color(0xFF06163D), fontWeight: FontWeight.w800)),
        content: const Text('Are you sure you want to sign out?',
            style: TextStyle(color: Color(0xFF434657))),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF434657))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await SessionService.clearSession();
    if (!mounted) return;
    replaceAllWith(context, const LogoutSuccessScreen());
  }

  Future<void> _openEditProfile() async {
    await Navigator.of(context).push(OxroPageRoute(builder: (_) => const RestaurantInfoScreen()));
    if (mounted) await _loadProfile();
  }
  void _openBankDetails() => pushScreen(context, const BankPayoutsScreen());
  void _openHelpSupport() => pushScreen(context, const PartnerHelpScreen());
  void _openAbout() => pushScreen(context, const PartnerAboutScreen());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050F28),
      bottomNavigationBar: const Material(color: Colors.white, child: OxroBottomNav(activeIndex: 4)),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0D2148), Color(0xFF081A3C), Color(0xFF050F28)],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildTopBar(context),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
                      child: Column(children: [
                        _animated(0, _buildHero()),
                        const SizedBox(height: 18),
                        _animated(1, _buildStatsStrip()),
                      ]),
                    ),
                    Container(
                      decoration: const BoxDecoration(
                        color: Color(0xFFFBF8FF),
                        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                      ),
                      padding: EdgeInsets.fromLTRB(16, 17, 16,
                          20 + MediaQuery.of(context).padding.bottom),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Center(child: _AccentBar()),
                          const SizedBox(height: 18),
                          _animated(2, _sectionLabel('Account')),
                          _animated(3, _buildMenuCard(_accountRows())),
                          const SizedBox(height: 19),
                          _animated(4, _sectionLabel('Preferences')),
                          _animated(5, _buildMenuCard(_prefRows())),
                          const SizedBox(height: 19),
                          _animated(6, _sectionLabel('Support')),
                          _animated(7, _buildMenuCard(_supportRows())),
                          const SizedBox(height: 20),
                          _animated(8, _buildLogoutCard()),
                          const SizedBox(height: 16),
                          const Text('OXRO Restaurant Partner  •  Version 1.0.0',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 11, color: Color(0xFF747688))),
                        ],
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

  Widget _animated(int i, Widget child) {
    if (MediaQuery.of(context).disableAnimations) return child;
    return FadeTransition(opacity: _fades[i],
        child: SlideTransition(position: _slides[i], child: child));
  }

  Widget _buildTopBar(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
    child: Row(children: [
      _headerButton(Icons.arrow_back_rounded, 'Back',
          () { Navigator.of(context).maybePop(); }),
      const Expanded(child: Column(children: [
        Text('Settings', style: TextStyle(color: Colors.white,
            fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.4)),
        SizedBox(height: 5),
        _AccentBar(),
      ])),
      _headerButton(Icons.edit_outlined, 'Edit profile', _openEditProfile),
    ]),
  );

  Widget _headerButton(IconData icon, String tooltip, VoidCallback onTap) => Material(
    color: Colors.white.withValues(alpha: 0.10),
    shape: const CircleBorder(),
    child: IconButton(tooltip: tooltip, onPressed: onTap,
        icon: Icon(icon, color: Colors.white, size: 21)),
  );

  Widget _buildHero() => Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      GestureDetector(
        onTap: _pickAvatar,
        child: SizedBox(
          width: 92, height: 92,
          child: Stack(children: [
            Positioned.fill(child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(shape: BoxShape.circle,
                gradient: LinearGradient(colors: [Color(0xFFFFB13D), Color(0xFFFF6A00), Color(0xFF2950A1)])),
              child: ClipOval(child: _avatarBytes != null
                ? Image.memory(_avatarBytes!, fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _defaultAvatar())
                : _defaultAvatar()),
            )),
            Positioned(right: 0, bottom: 0, child: Container(
              width: 27, height: 27,
              decoration: BoxDecoration(color: const Color(0xFFFF6A00),
                shape: BoxShape.circle, border: Border.all(color: const Color(0xFF0D2148), width: 2)),
              child: const Icon(Icons.camera_alt_rounded, size: 14, color: Colors.white),
            )),
          ]),
        ),
      ),
      const SizedBox(width: 15),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(_restaurant, maxLines: 2, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 20, height: 1.15,
                fontWeight: FontWeight.w800, color: Colors.white)),
        const SizedBox(height: 5),
        Text(_email, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: Color(0xFFC4D2E8))),
        const SizedBox(height: 3),
        Text(_phone, style: const TextStyle(fontSize: 12, color: Color(0xFFC4D2E8))),
        const SizedBox(height: 9),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(color: const Color(0xFFFF7A00).withValues(alpha: .18),
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: const Color(0xFFFFB13D).withValues(alpha: .4))),
          child: const Text('Restaurant Partner', style: TextStyle(fontSize: 10,
              color: Color(0xFFFFD1A3), fontWeight: FontWeight.w700)),
        ),
      ])),
    ],
  );

  Widget _defaultAvatar() => Image.asset('assets/images/dashboard/profile.png',
      fit: BoxFit.cover, errorBuilder: (_, _, _) => const ColoredBox(
        color: Color(0xFF16376C), child: Icon(Icons.storefront_rounded, size: 36, color: Colors.white)));

  Widget _buildStatsStrip() => _frostedCard(
    child: Padding(padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 5),
      child: Row(children: [
        _stat('Orders', '${_stats.totalOrders}', Icons.shopping_bag_outlined),
        _divider(),
        _stat('Revenue', '₹${(_stats.totalRevenue / 1000).toStringAsFixed(1)}k', Icons.payments_outlined),
        _divider(),
        _stat('Rating', _stats.customerRating.toStringAsFixed(1), Icons.star_rounded),
      ])),
  );

  Widget _stat(String label, String value, IconData icon) => Expanded(
    child: Column(children: [
      Icon(icon, size: 21, color: const Color(0xFFC2410C)),
      const SizedBox(height: 6),
      FittedBox(fit: BoxFit.scaleDown, child: Text(value,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF06163D)))),
      const SizedBox(height: 3),
      Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF434657))),
    ]),
  );

  Widget _divider() => Container(width: 1, height: 42, color: const Color(0xFFE7E7F5));

  Widget _sectionLabel(String text) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 9),
    child: Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800,
      color: Color(0xFF06163D), letterSpacing: .1)),
  );

  List<_MenuRowData> _accountRows() => [
        const _MenuRowData(
          icon: Icons.storefront_rounded,
          fg: Color(0xFFC2410C),
          label: 'Restaurant Info',
          subtitle: 'Name, phone, address',
        ),
        const _MenuRowData(
          icon: Icons.account_balance_rounded,
          fg: Color(0xFF1D4ED8),
          label: 'Bank & Payouts',
          subtitle: 'Account & UPI',
        ),
        const _MenuRowData(
          icon: Icons.payments_rounded,
          fg: Color(0xFF7C3AED),
          label: 'Earnings',
          subtitle: 'Revenue & orders',
        ),
        const _MenuRowData(
          icon: Icons.verified_user_rounded,
          fg: Color(0xFF15803D),
          label: 'Documents & Verification',
          subtitle: 'Status & uploads',
        ),
      ];

  List<_MenuRowData> _prefRows() => [
        const _MenuRowData(
          icon: Icons.notifications_rounded,
          fg: Color(0xFF6D28D9),
          label: 'Notifications',
          isSwitch: true,
          switchKey: 'pref_notifications',
        ),
        const _MenuRowData(
          icon: Icons.delivery_dining_rounded,
          fg: Color(0xFF15803D),
          label: 'Rider Updates',
          isSwitch: true,
          switchKey: 'pref_rider_updates',
        ),
        const _MenuRowData(
          icon: Icons.campaign_rounded,
          fg: Color(0xFFC2410C),
          label: 'Promotions',
          isSwitch: true,
          switchKey: 'pref_promotions',
        ),
        const _MenuRowData(
          icon: Icons.email_rounded,
          fg: Color(0xFF1D4ED8),
          label: 'Email Alerts',
          isSwitch: true,
          switchKey: 'pref_email_alerts',
        ),
      ];

  List<_MenuRowData> _supportRows() => [
        const _MenuRowData(
          icon: Icons.headset_mic_rounded,
          fg: Color(0xFF15803D),
          label: 'Help & Support',
          subtitle: 'Call, email, FAQ',
        ),
        const _MenuRowData(
          icon: Icons.analytics_rounded,
          fg: Color(0xFF1D4ED8),
          label: 'Analytics',
          subtitle: 'Sales & performance',
        ),
        const _MenuRowData(
          icon: Icons.language_rounded,
          fg: Color(0xFF6D28D9),
          label: 'Language',
          subtitle: 'English',
        ),
        const _MenuRowData(
          icon: Icons.info_rounded,
          fg: Color(0xFF475569),
          label: 'About App',
          subtitle: 'Version 1.0.0',
        ),
      ];

  Widget _buildMenuCard(List<_MenuRowData> rows) {
    return _frostedCard(
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            _buildRow(rows[i]),
            if (i != rows.length - 1)
              const Divider(
                height: 1,
                thickness: 1,
                color: Color(0xFFEDEDFB),
                indent: 56,
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildRow(_MenuRowData row) {
    final isSwitch = row.isSwitch;
    final switchValue = row.switchKey == null
        ? false
        : _switchValue(row.switchKey!);
    return InkWell(
      onTap: isSwitch ? null : () => _handleRowTap(row),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: row.fg.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: row.fg.withValues(alpha: 0.12), width: 1),
              ),
              child: Icon(row.icon, size: 20, color: row.fg),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    row.label,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF191B25),
                      letterSpacing: 0.15,
                    ),
                  ),
                  if (row.subtitle != null)
                    Text(
                      row.subtitle!,
                      style: const TextStyle(fontSize: 12, color: Color(0xFF626579)),
                    ),
                ],
              ),
            ),
            if (isSwitch)
              Switch.adaptive(
                value: switchValue,
                onChanged: (v) {
                  setState(() {
                    _setSwitch(row.switchKey!, v);
                  });
                  _savePref(row.switchKey!, v);
                },
                activeThumbColor: Colors.white,
                activeTrackColor: OxroColors.orange,
                inactiveThumbColor: Colors.white,
                inactiveTrackColor: const Color(0xFFC4C5DA),
              )
            else
              const Icon(
                Icons.chevron_right_rounded,
                size: 22,
                color: Color(0xFF747688),
              ),
          ],
        ),
      ),
    );
  }

  bool _switchValue(String key) {
    switch (key) {
      case 'pref_notifications':
        return _notifications;
      case 'pref_rider_updates':
        return _riderUpdates;
      case 'pref_promotions':
        return _promotions;
      case 'pref_email_alerts':
        return _emailAlerts;
    }
    return false;
  }

  void _setSwitch(String key, bool v) {
    switch (key) {
      case 'pref_notifications':
        _notifications = v;
        break;
      case 'pref_rider_updates':
        _riderUpdates = v;
        break;
      case 'pref_promotions':
        _promotions = v;
        break;
      case 'pref_email_alerts':
        _emailAlerts = v;
        break;
    }
  }

  void _handleRowTap(_MenuRowData row) {
    switch (row.label) {
      case 'Restaurant Info':
        _openEditProfile();
        break;
      case 'Bank & Payouts':
        _openBankDetails();
        break;
      case 'Earnings':
        pushScreen(context, const EarningsScreen());
        break;
      case 'Documents & Verification':
        pushScreen(context, const DocumentationStatusScreen());
        break;
      case 'Help & Support':
        _openHelpSupport();
        break;
      case 'Analytics':
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Analytics tab available in bottom nav')),
        );
        break;
      case 'About App':
        _openAbout();
        break;
      default:
        break;
    }
  }

  Widget _buildLogoutCard() => Material(
    color: const Color(0xFFFFF3F1),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: Color(0xFFFBD5D1))),
    child: InkWell(
      borderRadius: BorderRadius.circular(16), onTap: _logout,
      child: const Padding(padding: EdgeInsets.all(14), child: Row(children: [
        _LogoutIcon(), SizedBox(width: 12), Expanded(child: Text('Logout',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFFB42318)))),
        Icon(Icons.chevron_right_rounded, color: Color(0xFFB42318)),
      ])),
    ),
  );

  Widget _frostedCard({required Widget child}) => Material(
    color: Colors.white, elevation: 1, shadowColor: const Color(0x1606163D),
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: Color(0xFFE7E7F5))),
    child: child,
  );
}

class _AccentBar extends StatelessWidget {
  const _AccentBar();
  @override
  Widget build(BuildContext context) => Container(width: 48, height: 4,
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(99),
      gradient: const LinearGradient(colors: [Color(0xFF06163D), Color(0xFFFF6A00), Color(0xFFFFB13D)])));
}

class _LogoutIcon extends StatelessWidget {
  const _LogoutIcon();
  @override
  Widget build(BuildContext context) => Container(width: 38, height: 38,
    decoration: BoxDecoration(color: const Color(0xFFFDE4E1), borderRadius: BorderRadius.circular(11)),
    child: const Icon(Icons.logout_rounded, size: 20, color: Color(0xFFB42318)));
}

class _MenuRowData {
  const _MenuRowData({
    required this.icon,
    required this.fg,
    required this.label,
    this.subtitle,
    this.isSwitch = false,
    this.switchKey,
  });

  final IconData icon;
  final Color fg;
  final String label;
  final String? subtitle;
  final bool isSwitch;
  final String? switchKey;
}

