import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

// removed demo auto-assign
import 'package:restaurant_partner/app/router/oxro_page_route.dart';
import 'package:restaurant_partner/app/widgets/oxro_bottom_nav.dart';
import 'package:restaurant_partner/features/rider/data/rider_models.dart';
import 'package:restaurant_partner/features/rider/data/rider_repository.dart';
import 'package:restaurant_partner/features/rider/presentation/screens/rider_track_live_screen.dart';
import 'package:restaurant_partner/features/rider/data/rider_flow_data.dart';
import 'package:restaurant_partner/features/rider/presentation/screens/rider_dispatch_screen.dart';
import 'package:restaurant_partner/features/rider/presentation/widgets/rider_chat_sheet.dart';

const _navy = Color(0xFF0B2A5B);
const _navyDark = Color(0xFF03102E);
const _ink = Color(0xFF1E2A44);
const _muted = Color(0xFF6B7A90);
const _softBlue = Color(0xFFEFF4FB);
const _softBorder = Color(0xFFDCE6F5);

class RiderHubScreen extends StatefulWidget {
  const RiderHubScreen({super.key, this.repository = const RiderRepository()});

  final RiderRepository repository;

  @override
  State<RiderHubScreen> createState() => _RiderHubScreenState();
}

class _RiderHubScreenState extends State<RiderHubScreen> {
  RiderStage _stage = RiderStage.searching;
  RiderTracking? _tracking;
  RiderOrderDetails? _order;
  bool _refreshing = false;
  Timer? _poll;

  RiderTracking? get _activeTracking => _tracking;

  @override
  void initState() {
    super.initState();
    _refresh();
    _poll = Timer.periodic(
      const Duration(seconds: 10),
      (_) => _refresh(silent: true),
    );
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _assignNearest() async {
    final order = _order;
    if (order == null) return;
    final avail = await widget.repository.fetchAvailability();
    if (!mounted) return;
    if (avail.partners.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No riders available to assign right now.'),
        ),
      );
      return;
    }
    final ok = await widget.repository.assignPartner(
      order.id,
      avail.partners.first.id,
    );
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not assign rider on the server.')),
      );
      return;
    }
    await _refresh(silent: true);
  }

  Future<void> _refresh({bool silent = false}) async {
    if (_refreshing) return;
    setState(() => _refreshing = true);
    final order = await widget.repository.fetchOrderDetails();
    RiderTracking? tracking;
    try {
      tracking = await widget.repository.fetchTracking(order.id);
    } catch (_) {
      tracking = null;
    }
    final avail = await widget.repository.fetchAvailability();
    if (!mounted) return;
    RiderStage stage = RiderStage.searching;
    if (tracking != null && tracking.hasPartner) {
      stage = tracking.pickedUpAt != null
          ? RiderStage.onTheWay
          : RiderStage.assigned;
    }
    setState(() {
      _order = order;
      _tracking = tracking;
      _stage = stage;
      _refreshing = false;
    });
    if (!silent) {
      final msg = avail.count > 0
          ? '${avail.count} rider${avail.count == 1 ? '' : 's'} available nearby'
          : 'No riders available right now';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final searching = _stage == RiderStage.searching;
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: Column(
        children: [
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              layoutBuilder: (current, previous) => Stack(
                fit: StackFit.expand,
                children: [...previous, ?current],
              ),
              child: searching
                  ? _buildSearchingView(context)
                  : _buildAssignedView(context),
            ),
          ),
          const OxroBottomNav(activeIndex: 2),
        ],
      ),
    );
  }

  Widget _buildSearchingView(BuildContext context) {
    return Column(
      key: const ValueKey('rider-searching'),
      children: [
        _buildHeader(context),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHero(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: _buildSearching(context),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAssignedView(BuildContext context) {
    return SingleChildScrollView(
      key: const ValueKey('rider-assigned'),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildRiderBand(context),
          Transform.translate(
            offset: const Offset(0, -14),
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
                child: _stage == RiderStage.onTheWay
                    ? _buildOnTheWay(context)
                    : _buildAssigned(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      color: _navyDark,
      child: SafeArea(bottom: false, child: _buildHeaderRow(context)),
    );
  }

  Widget _buildHeaderRow(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: SizedBox(
        height: 46,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Image.asset(
              'assets/images/rider/logo.png',
              height: 40,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Icon(
                Icons.local_shipping_rounded,
                color: Colors.white,
                size: 32,
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: _HeaderCircleButton(
                icon: Icons.arrow_back_rounded,
                onTap: () => Navigator.of(context).maybePop(),
              ),
            ),
            const Align(
              alignment: Alignment.centerRight,
              child: _HeaderCircleButton(
                icon: Icons.notifications_none_rounded,
                showDot: true,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHero() {
    return Image.asset(
      'assets/images/rider/hero_wave.png',
      width: double.infinity,
      fit: BoxFit.fitWidth,
      alignment: Alignment.topCenter,
      errorBuilder: (_, _, _) => const SizedBox(height: 120),
    );
  }

  Widget _buildRiderBand(BuildContext context) {
    final onTheWay = _stage == RiderStage.onTheWay;
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_navyDark, _navy],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeaderRow(context),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: const Color(0x1FFFFFFF),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0x40FFFFFF)),
                    ),
                    child: const Icon(
                      Icons.delivery_dining_rounded,
                      color: Colors.white,
                      size: 36,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Rider Details',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          onTheWay
                              ? 'Rider has picked up your order'
                              : 'Rider is on the way to your restaurant',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: Color(0xBFFFFFFF),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
              child: _buildStatusPill(onTheWay),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusPill(bool onTheWay) {
    final eta =
        _activeTracking?.etaLabel ?? '${_activeTracking?.etaMinutes ?? 0} min';
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFC8F5D6), Color(0xFFEFFCF3)],
        ),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: const BoxDecoration(
              color: Color(0xFF16A34A),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              size: 14,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            onTheWay ? 'On The Way' : 'Rider Assigned',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0E3B1F),
            ),
          ),
          const Spacer(),
          Text(
            'ETA: $eta',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0E3B1F),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearching(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2.2, color: _navy),
            ),
            const SizedBox(width: 10),
            const Text(
              'Finding a Rider...',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: _ink,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'We are looking for the nearest available rider for this order.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12.5, color: _muted, height: 1.35),
        ),
        const SizedBox(height: 14),
        if (_order != null) _buildOrderDetailsCard(),
        const SizedBox(height: 14),
        _buildTimeline(),
        const SizedBox(height: 16),
        _buildRobotTip(),
        const SizedBox(height: 16),
        _buildRefreshButton(),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _assignNearest,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFF0821D),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: const Icon(Icons.delivery_dining_rounded),
            label: const Text(
              'Assign nearest rider',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ),
        const SizedBox(height: 9),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => RiderDispatchScreen(data: RiderFlowData()),
              ),
            ),
            icon: const Icon(Icons.inventory_2_outlined),
            label: const Text(
              'Preview Kitchen Dispatch & Handover',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOrderDetailsCard() {
    final o = _order!;
    final item = o.firstItem;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: _softBlue,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.restaurant_rounded, size: 18, color: _navy),
              SizedBox(width: 8),
              Text(
                'Order Details',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 54,
                  height: 54,
                  child: item?.imageAsset != null
                      ? Image.asset(
                          item!.imageAsset!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _foodFallback(),
                        )
                      : _foodFallback(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item?.name ?? o.itemsSummary,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: _ink,
                      ),
                    ),
                    if (item != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        'x ${item.quantity}',
                        style: const TextStyle(fontSize: 12, color: _muted),
                      ),
                    ],
                  ],
                ),
              ),
              Container(width: 1, height: 44, color: const Color(0xFFC9D8EE)),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Order ID',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _muted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '#${o.id}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: _ink,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _foodFallback() {
    return Container(
      color: Colors.white,
      alignment: Alignment.center,
      child: const Icon(Icons.fastfood_rounded, size: 30, color: _muted),
    );
  }

  Widget _buildTimeline() {
    final rows = [
      ('Order Placed', '10:30 AM', true),
      ('Accepted by Restaurant', '10:32 AM', true),
      ('Searching for Rider...', 'In progress', false),
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EBF2)),
      ),
      child: Column(
        children: List.generate(rows.length, (i) {
          final r = rows[i];
          final last = i == rows.length - 1;
          return Padding(
            padding: EdgeInsets.only(bottom: last ? 0 : 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Image.asset(
                      r.$3
                          ? 'assets/images/rider/status_check_icon.png'
                          : 'assets/images/rider/search_rider_icon.png',
                      width: 26,
                      height: 26,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => Icon(
                        r.$3
                            ? Icons.check_circle_rounded
                            : Icons.search_rounded,
                        size: 22,
                        color: _ink,
                      ),
                    ),
                    if (!last)
                      Container(
                        width: 2,
                        height: 28,
                        margin: const EdgeInsets.only(top: 4),
                        color: const Color(0xFFBFD0F5),
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r.$1,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: _ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          r.$2,
                          style: const TextStyle(fontSize: 11, color: _muted),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildRobotTip() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFDAE6FE),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Image.asset(
            'assets/images/rider/robot_tip.png',
            width: 62,
            height: 68,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) =>
                const Icon(Icons.smart_toy_rounded, size: 52, color: _ink),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tip for Faster Assignment',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: _ink,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Keep your restaurant ready for quick pickup.',
                  style: TextStyle(fontSize: 11.5, color: _muted, height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRefreshButton() {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: ElevatedButton(
        onPressed: _refreshing ? null : () => _refresh(),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFDCE6FB),
          foregroundColor: _ink,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _refreshing
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: _ink),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/rider/refresh_icon.png',
                    width: 18,
                    height: 18,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.refresh_rounded,
                      size: 16,
                      color: _ink,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Refresh',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildAssigned(BuildContext context) {
    final t = _activeTracking!;
    final p = t.partner!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildRiderProfile(context, p),
        const SizedBox(height: 16),
        _buildArrivingCard(context, t),
        const SizedBox(height: 16),
        _buildOrderDetailsCard(),
        const SizedBox(height: 18),
        _buildAssignedTimeline(t),
        if (t.pickupOtp != null && _stage != RiderStage.onTheWay) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3E6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.key_rounded,
                  size: 16,
                  color: Color(0xFFE85D00),
                ),
                const SizedBox(width: 8),
                Text(
                  'Pickup OTP: ${t.pickupOtp}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFE85D00),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 18),
        _buildViewLocationButton(context, t),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => RiderDispatchScreen(data: RiderFlowData()),
            ),
          ),
          icon: const Icon(Icons.inventory_2_outlined),
          label: const Text(
            'Preview Kitchen Dispatch & Handover',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }

  Widget _buildOnTheWay(BuildContext context) => _buildAssigned(context);

  Widget _buildRiderProfile(BuildContext context, RiderPartner p) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 86,
              height: 86,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _softBlue,
                border: Border.all(color: _softBorder, width: 3),
                image: p.photoUrl != null
                    ? DecorationImage(
                        image: NetworkImage(p.photoUrl!),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: p.photoUrl == null
                  ? const Icon(
                      Icons.person_rounded,
                      size: 44,
                      color: Color(0xFF9FB3CF),
                    )
                  : null,
            ),
            Positioned(
              bottom: 2,
              right: 2,
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: const Color(0xFF16A34A),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 10,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: _ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 16,
                                color: Color(0xFFFFB300),
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '${p.rating ?? 4.8}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: _ink,
                                ),
                              ),
                              Text(
                                ' (${_formatCount(p.completedDeliveries ?? 0)} deliveries)',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: _muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  _CircleAction(
                    icon: Icons.call_rounded,
                    label: 'Call',
                    onTap: p.phone == null
                        ? null
                        : () async {
                            final uri = Uri(scheme: 'tel', path: p.phone);
                            if (await canLaunchUrl(uri)) launchUrl(uri);
                          },
                  ),
                  const SizedBox(width: 6),
                  _CircleAction(
                    icon: Icons.chat_bubble_rounded,
                    label: 'Chat',
                    onTap: () => showRiderChatSheet(
                      context,
                      widget.repository,
                      _order!.id,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Icon(Icons.two_wheeler_rounded, size: 20, color: _navy),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.vehicleNumber ?? '—',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: _ink,
                          ),
                        ),
                        Text(
                          p.vehicleType ?? 'Bike',
                          style: const TextStyle(fontSize: 12, color: _muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildArrivingCard(BuildContext context, RiderTracking t) {
    final onTheWay = _stage == RiderStage.onTheWay;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      decoration: BoxDecoration(
        color: _softBlue,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.location_on_rounded,
              size: 24,
              color: _navy,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  onTheWay
                      ? 'Heading to your customer'
                      : 'Arriving at your restaurant',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  t.distanceKm != null
                      ? 'in ${_etaText(t)} • ${t.distanceKm!.toStringAsFixed(1)} km'
                      : 'in ${_etaText(t)}',
                  style: const TextStyle(fontSize: 12, color: _muted),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: () => pushScreen(
              context,
              RiderTrackLiveScreen(
                tracking: t,
                repository: widget.repository,
                orderId: _order?.id,
              ),
            ),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFDCE9FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.navigation_rounded, size: 20, color: _navy),
                  SizedBox(height: 2),
                  Text(
                    'Track',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: _navy,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssignedTimeline(RiderTracking t) {
    final onTheWay = _stage == RiderStage.onTheWay;
    return Column(
      children: [
        _buildTimelineRow(
          icon: _checkCircle(),
          title: 'Order Placed',
          time: _formatTime(_order!.placedAt),
        ),
        _buildTimelineRow(
          icon: _checkCircle(),
          title: 'Accepted by Restaurant',
          time: _formatIsoTime(t.acceptedAt),
        ),
        _buildTimelineRow(
          icon: _riderCircle(),
          title: onTheWay ? 'Order Picked Up' : 'Rider Assigned',
          subtitle: onTheWay ? 'On the way to customer' : 'Rider is on the way',
          time: _formatIsoTime(onTheWay ? t.pickedUpAt : t.assignedAt),
          last: true,
        ),
      ],
    );
  }

  Widget _buildTimelineRow({
    required Widget icon,
    required String title,
    String? subtitle,
    String? time,
    bool last = false,
  }) {
    final hasTime = time != null && time.isNotEmpty;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            icon,
            if (!last)
              Container(
                width: 2,
                height: 30,
                margin: const EdgeInsets.symmetric(vertical: 4),
                color: const Color(0xFFD7E3F5),
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _ink,
                        ),
                      ),
                    ),
                    if (hasTime)
                      Text(
                        time,
                        style: const TextStyle(fontSize: 12, color: _muted),
                      ),
                  ],
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 11.5, color: _muted),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _checkCircle() {
    return Container(
      width: 28,
      height: 28,
      decoration: const BoxDecoration(
        color: Color(0xFF16A34A),
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.check_rounded, size: 18, color: Colors.white),
    );
  }

  Widget _riderCircle() {
    return Container(
      width: 28,
      height: 28,
      decoration: const BoxDecoration(color: _navy, shape: BoxShape.circle),
      child: const Icon(
        Icons.two_wheeler_rounded,
        size: 17,
        color: Colors.white,
      ),
    );
  }

  Widget _buildViewLocationButton(BuildContext context, RiderTracking t) {
    return InkWell(
      onTap: () => pushScreen(
        context,
        RiderTrackLiveScreen(
          tracking: t,
          repository: widget.repository,
          orderId: _order?.id,
        ),
      ),
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
        decoration: BoxDecoration(
          color: const Color(0xFFE4ECFB),
          borderRadius: BorderRadius.circular(30),
        ),
        child: const Row(
          children: [
            Icon(Icons.location_on_rounded, size: 20, color: _navy),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'View Live Location',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: _navy,
                ),
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 22, color: _navy),
          ],
        ),
      ),
    );
  }

  String _etaText(RiderTracking t) => t.etaLabel ?? '${t.etaMinutes ?? 0} min';

  String _formatCount(int n) {
    if (n >= 1000) {
      final v = n / 1000;
      return '${v >= 10 ? v.toStringAsFixed(0) : v.toStringAsFixed(1)}k';
    }
    return '$n';
  }

  String _formatTime(DateTime dt) {
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final meridiem = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $meridiem';
  }

  String _formatIsoTime(String? iso) {
    if (iso == null || iso.isEmpty) return '';
    final dt = DateTime.tryParse(iso)?.toLocal();
    return dt == null ? '' : _formatTime(dt);
  }
}

class _CircleAction extends StatelessWidget {
  const _CircleAction({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final color = enabled ? _navy : const Color(0xFFB7C4D6);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _softBlue,
              border: Border.all(color: _softBorder),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _HeaderCircleButton extends StatelessWidget {
  const _HeaderCircleButton({
    required this.icon,
    this.onTap,
    this.showDot = false,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0x1FFFFFFF),
          border: Border.all(color: const Color(0x33FFFFFF)),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Center(child: Icon(icon, color: Colors.white, size: 22)),
            if (showDot)
              Positioned(
                top: 10,
                right: 11,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF3B30),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
