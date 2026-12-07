import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/router/oxro_page_route.dart';
import '../../../../app/session/session_service.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../auth/presentation/screens/logout_success_screen.dart';
import '../../../dashboard/data/dashboard_models.dart';
import '../../../dashboard/data/dashboard_repository.dart';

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
  String? _avatarPath;
  bool _notifications = true;
  bool _riderUpdates = true;
  bool _promotions = false;
  bool _emailAlerts = true;

  DashboardStats _stats = DashboardStats.fallback();

  late final AnimationController _entrance;
  late final AnimationController _pulse;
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
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    _fades = List.generate(_fadeStarts.length, (i) {
      final start = _fadeStarts[i];
      return CurvedAnimation(
        parent: _entrance,
        curve: Interval(start, (start + 0.40).clamp(0.0, 1.0),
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
    _pulse.dispose();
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
      if (name != null && name.isNotEmpty) _restaurant = name;
      if (email != null && email.isNotEmpty) _email = email;
      if (phone != null && phone.isNotEmpty) _phone = phone;
      if (address != null && address.isNotEmpty) _address = address;
      _avatarPath = prefs.getString('profile_avatar_path');
      _notifications = prefs.getBool('pref_notifications') ?? true;
      _riderUpdates = prefs.getBool('pref_rider_updates') ?? true;
      _promotions = prefs.getBool('pref_promotions') ?? false;
      _emailAlerts = prefs.getBool('pref_email_alerts') ?? true;
    });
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
    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (file == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_avatar_path', file.path);
    if (!mounted) return;
    setState(() => _avatarPath = file.path);
  }

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0D2148),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Logout', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
        content: const Text('Are you sure you want to sign out?',
            style: TextStyle(color: Color(0xFFC4D2E8))),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFFC4D2E8))),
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

  void _openEditProfile() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditProfileSheet(
        restaurant: _restaurant,
        phone: _phone,
        address: _address,
        onSave: (name, phone, address) async {
          final cached = await SessionService.partner();
          final updated = {...?cached, 'restaurantName': name, 'phone': phone, 'address': address};
          await SessionService.savePartner(updated);
          if (!mounted) return;
          setState(() {
            _restaurant = name;
            _phone = phone;
            _address = address;
          });
        },
      ),
    );
  }

  void _openBankDetails() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _BankDetailsSheet(),
    );
  }

  void _openHelpSupport() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _HelpSupportSheet(phone: _phone, email: _email),
    );
  }

  void _openAbout() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0D2148),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('About OXRO Partner',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
        content: const Text(
          'Version 1.0.0\n\nRestaurant partner app for managing orders, menu, riders and analytics.\n\n© 2026 OXRO',
          style: TextStyle(color: Color(0xFFC4D2E8), height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close', style: TextStyle(color: OxroColors.orange)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050F28),
      body: DecoratedBox(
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
              top: -70,
              child: IgnorePointer(
                child: Container(
                  width: 230,
                  height: 230,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFFFF7A1A).withValues(alpha: 0.35),
                        const Color(0xFFFF7A1A).withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  _buildTopBar(context),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      children: [
                        _animated(0, _buildHero()),
                        const SizedBox(height: 16),
                        _animated(1, _buildStatsStrip()),
                        const SizedBox(height: 20),
                        _animated(2, _sectionLabel('Account')),
                        _animated(3, _buildMenuCard(_accountRows())),
                        const SizedBox(height: 14),
                        _animated(4, _sectionLabel('Preferences')),
                        _animated(5, _buildMenuCard(_prefRows())),
                        const SizedBox(height: 14),
                        _animated(6, _sectionLabel('Support')),
                        _animated(7, _buildMenuCard(_supportRows())),
                        const SizedBox(height: 14),
                        _animated(8, _buildLogoutCard()),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _animated(int i, Widget child) => FadeTransition(
        opacity: _fades[i],
        child: SlideTransition(position: _slides[i], child: child),
      );

  Widget _buildTopBar(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0x14FFFFFF), width: 1)),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 24),
          ),
          const Expanded(
            child: Center(
              child: Text(
                'Profile',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Edit profile',
            onPressed: _openEditProfile,
            icon: const Icon(Icons.edit_rounded, color: Colors.white, size: 22),
          ),
        ],
      ),
    );
  }

  Widget _buildHero() {
    return Column(
      children: [
        FadeTransition(
          opacity: _fades[0],
          child: ScaleTransition(
            scale: _entrance.drive(
              Tween<double>(begin: 0.7, end: 1.0)
                  .chain(CurveTween(curve: Curves.easeOutCubic)),
            ),
            child: AnimatedBuilder(
              animation: _pulse,
              builder: (context, child) {
                final glow = 0.25 + (_pulse.value * 0.30);
                return Container(
                  width: 116,
                  height: 116,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFFFF7A1A).withValues(alpha: glow),
                        const Color(0xFFFF7A1A).withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                  alignment: Alignment.center,
                  child: child,
                );
              },
              child: GestureDetector(
                onTap: _pickAvatar,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.fromBorderSide(
                      BorderSide(color: Color(0xFF3B5A85), width: 2),
                    ),
                  ),
                  child: ClipOval(
                    child: _avatarPath != null && File(_avatarPath!).existsSync()
                        ? Image.file(File(_avatarPath!), fit: BoxFit.cover)
                        : const Image(
                            image: AssetImage('assets/images/dashboard/profile.png'),
                            fit: BoxFit.cover,
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        FadeTransition(
          opacity: _fades[1],
          child: SlideTransition(
            position: _slides[1],
            child: Text(
              _restaurant,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        FadeTransition(
          opacity: _fades[2],
          child: SlideTransition(
            position: _slides[2],
            child: Text(
              _email,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: Color(0xFFC4D2E8),
                letterSpacing: 0.2,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        FadeTransition(
          opacity: _fades[2],
          child: Text(
            _phone,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: Color(0xFF9FB3CF)),
          ),
        ),
        const SizedBox(height: 12),
        FadeTransition(
          opacity: _fades[3],
          child: ScaleTransition(
            scale: _entrance.drive(
              Tween<double>(begin: 0.85, end: 1.0)
                  .chain(CurveTween(curve: Curves.easeOutCubic)),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFF16A34A).withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF16A34A).withValues(alpha: 0.40),
                  width: 1,
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.verified_rounded, size: 13, color: Color(0xFF6EE7B7)),
                  SizedBox(width: 5),
                  Text(
                    'Verified Partner',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF6EE7B7),
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsStrip() {
    return _frostedCard(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Row(
          children: [
            _stat('Orders', '${_stats.totalOrders}', Icons.shopping_bag_rounded),
            _divider(),
            _stat('Revenue', '₹${(_stats.totalRevenue / 1000).toStringAsFixed(1)}k',
                Icons.payments_rounded),
            _divider(),
            _stat('Rating', _stats.customerRating.toStringAsFixed(1),
                Icons.star_rounded),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, String value, IconData icon) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 18, color: OxroColors.orange),
          const SizedBox(height: 6),
          Text(value,
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(fontSize: 11, color: Color(0xFF9FB3CF))),
        ],
      ),
    );
  }

  Widget _divider() => Container(
        width: 1,
        height: 42,
        color: const Color(0x1FFFFFFF),
      );

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: Color(0xFF9FB3CF),
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  List<_MenuRowData> _accountRows() => [
        const _MenuRowData(
          icon: Icons.storefront_rounded,
          fg: Color(0xFFFFB86B),
          label: 'Restaurant Info',
          subtitle: 'Name, phone, address',
        ),
        const _MenuRowData(
          icon: Icons.account_balance_rounded,
          fg: Color(0xFF93C5FD),
          label: 'Bank Details',
          subtitle: 'Account & UPI',
        ),
        const _MenuRowData(
          icon: Icons.verified_user_rounded,
          fg: Color(0xFF86EFAC),
          label: 'Documents & Verification',
          subtitle: 'Status & uploads',
        ),
      ];

  List<_MenuRowData> _prefRows() => [
        const _MenuRowData(
          icon: Icons.notifications_rounded,
          fg: Color(0xFFC4B5FD),
          label: 'Notifications',
          isSwitch: true,
          switchKey: 'pref_notifications',
        ),
        const _MenuRowData(
          icon: Icons.delivery_dining_rounded,
          fg: Color(0xFF86EFAC),
          label: 'Rider Updates',
          isSwitch: true,
          switchKey: 'pref_rider_updates',
        ),
        const _MenuRowData(
          icon: Icons.campaign_rounded,
          fg: Color(0xFFFFB86B),
          label: 'Promotions',
          isSwitch: true,
          switchKey: 'pref_promotions',
        ),
        const _MenuRowData(
          icon: Icons.email_rounded,
          fg: Color(0xFF93C5FD),
          label: 'Email Alerts',
          isSwitch: true,
          switchKey: 'pref_email_alerts',
        ),
      ];

  List<_MenuRowData> _supportRows() => [
        const _MenuRowData(
          icon: Icons.headset_mic_rounded,
          fg: Color(0xFF86EFAC),
          label: 'Help & Support',
          subtitle: 'Call, email, FAQ',
        ),
        const _MenuRowData(
          icon: Icons.analytics_rounded,
          fg: Color(0xFF93C5FD),
          label: 'Analytics',
          subtitle: 'Sales & performance',
        ),
        const _MenuRowData(
          icon: Icons.language_rounded,
          fg: Color(0xFFC4B5FD),
          label: 'Language',
          subtitle: 'English',
        ),
        const _MenuRowData(
          icon: Icons.info_rounded,
          fg: Color(0xFFCBD5E1),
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
                color: Color(0x14FFFFFF),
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: row.fg.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: row.fg.withValues(alpha: 0.38), width: 1),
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
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.15,
                    ),
                  ),
                  if (row.subtitle != null)
                    Text(
                      row.subtitle!,
                      style: const TextStyle(fontSize: 11, color: Color(0xFF9FB3CF)),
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
                inactiveTrackColor: const Color(0xFF3B4A63),
              )
            else
              const Icon(
                Icons.chevron_right_rounded,
                size: 22,
                color: Color(0x8CFFFFFF),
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
      case 'Bank Details':
        _openBankDetails();
        break;
      case 'Documents & Verification':
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Verification screen coming soon')),
        );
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

  Widget _buildLogoutCard() {
    return _frostedCard(
      tint: const Color(0xFFEF4444).withValues(alpha: 0.13),
      borderColor: const Color(0xFFEF4444).withValues(alpha: 0.38),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: _logout,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              _LogoutIcon(),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Logout',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFF87171),
                    letterSpacing: 0.2,
                  ),
                ),
              ),
              Icon(Icons.chevron_right_rounded, size: 22, color: Color(0xFFF87171)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _frostedCard({
    required Widget child,
    Color tint = const Color(0x12FFFFFF),
    Color borderColor = const Color(0x1FFFFFFF),
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          decoration: BoxDecoration(
            color: tint,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderColor, width: 1),
            boxShadow: const [
              BoxShadow(color: Color(0x33000000), blurRadius: 18, offset: Offset(0, 8)),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class _LogoutIcon extends StatelessWidget {
  const _LogoutIcon();
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: const Color(0xFFEF4444).withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.40), width: 1),
      ),
      child: const Icon(Icons.logout_rounded, size: 20, color: Color(0xFFF87171)),
    );
  }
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

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({
    required this.restaurant,
    required this.phone,
    required this.address,
    required this.onSave,
  });

  final String restaurant;
  final String phone;
  final String address;
  final Future<void> Function(String name, String phone, String address) onSave;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _address;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.restaurant);
    _phone = TextEditingController(text: widget.phone);
    _address = TextEditingController(text: widget.address);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await widget.onSave(_name.text.trim(), _phone.text.trim(), _address.text.trim());
    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return _SheetContainer(
      title: 'Edit Restaurant Info',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SheetField(label: 'Restaurant Name', controller: _name),
          const SizedBox(height: 12),
          _SheetField(label: 'Phone', controller: _phone, keyboardType: TextInputType.phone),
          const SizedBox(height: 12),
          _SheetField(label: 'Address', controller: _address, maxLines: 2),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: OxroColors.orange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Save', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ),
        ],
      ),
    );
  }
}

class _BankDetailsSheet extends StatelessWidget {
  const _BankDetailsSheet();

  @override
  Widget build(BuildContext context) {
    return _SheetContainer(
      title: 'Bank Details',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          _InfoRow(label: 'Account Holder', value: 'Royal Kitchens'),
          _InfoRow(label: 'Account Number', value: 'XXXX XXXX 4521'),
          _InfoRow(label: 'IFSC', value: 'HDFC0001234'),
          _InfoRow(label: 'UPI ID', value: 'royalkitchens@upi'),
          SizedBox(height: 8),
          Text('Edit via verification documents.',
              style: TextStyle(fontSize: 11.5, color: Color(0xFF9FB3CF))),
        ],
      ),
    );
  }
}

class _HelpSupportSheet extends StatelessWidget {
  const _HelpSupportSheet({required this.phone, required this.email});

  final String phone;
  final String email;

  Future<void> _launch(Uri uri) async {
    if (await canLaunchUrl(uri)) launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    return _SheetContainer(
      title: 'Help & Support',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _actionTile(Icons.call_rounded, 'Call support', '+91 1800 123 4567',
              () => _launch(Uri(scheme: 'tel', path: '+9118001234567'))),
          _actionTile(Icons.email_rounded, 'Email us', 'support@oxro.in',
              () => _launch(Uri(scheme: 'mailto', path: 'support@oxro.in'))),
          _actionTile(Icons.chat_rounded, 'WhatsApp', 'Chat with us',
              () => _launch(Uri.parse('https://wa.me/919876543210'))),
          const SizedBox(height: 6),
          const _InfoRow(label: 'FAQ', value: 'How to add menu items, orders, riders…'),
        ],
      ),
    );
  }

  Widget _actionTile(IconData icon, String title, String subtitle, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0x1FFFFFFF),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: OxroColors.orange, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 13.5, fontWeight: FontWeight.w700, color: Colors.white)),
                  Text(subtitle,
                      style: const TextStyle(fontSize: 11, color: Color(0xFF9FB3CF))),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Color(0x8CFFFFFF)),
          ],
        ),
      ),
    );
  }
}

class _SheetContainer extends StatelessWidget {
  const _SheetContainer({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF0D2148),
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0x33FFFFFF),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(title,
              style: const TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white)),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _SheetField extends StatelessWidget {
  const _SheetField({
    required this.label,
    required this.controller,
    this.keyboardType,
    this.maxLines = 1,
  });

  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xFF9FB3CF)),
        filled: true,
        fillColor: const Color(0x1FFFFFFF),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0x1FFFFFFF)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0x1FFFFFFF)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: OxroColors.orange),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                style: const TextStyle(fontSize: 12.5, color: Color(0xFF9FB3CF))),
          ),
          Text(value,
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
        ],
      ),
    );
  }
}
