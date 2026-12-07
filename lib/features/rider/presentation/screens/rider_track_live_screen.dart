import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:restaurant_partner/features/rider/data/rider_models.dart';
import 'package:restaurant_partner/features/rider/data/rider_repository.dart';
import 'package:restaurant_partner/features/rider/presentation/widgets/rider_chat_sheet.dart';

const _navy = Color(0xFF082B66);
const _navyDark = Color(0xFF051D47);
const _ink = Color(0xFF102A43);
const _muted = Color(0xFF62758A);
const _soft = Color(0xFFEFF4FB);
const _softBorder = Color(0xFFDCE6F5);
const _orange = Color(0xFFFF6A00);

class RiderTrackLiveScreen extends StatefulWidget {
  const RiderTrackLiveScreen({
    super.key,
    required this.tracking,
    this.repository,
    this.orderId,
  });

  final RiderTracking tracking;
  final RiderRepository? repository;
  final String? orderId;

  @override
  State<RiderTrackLiveScreen> createState() => _RiderTrackLiveScreenState();
}

class _RiderTrackLiveScreenState extends State<RiderTrackLiveScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _call(String? phone) async {
    if (phone == null) return;
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) launchUrl(uri);
  }

  void _openChat() {
    final repository = widget.repository;
    final orderId = widget.orderId;
    if (repository == null || orderId == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Chat unavailable')));
      return;
    }
    showRiderChatSheet(context, repository, orderId);
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tracking;
    return Scaffold(
      backgroundColor: const Color(0xFFE9EFF7),
      appBar: AppBar(
        backgroundColor: _navyDark,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Track Live',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(child: _LiveMap(animation: _ctrl)),
          Positioned(
            top: 14,
            left: 0,
            right: 0,
            child: Center(child: _statusChip(t)),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _riderCard(context, t),
          ),
        ],
      ),
    );
  }

  Widget _statusChip(RiderTracking t) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(color: Color(0x14000000), blurRadius: 14, offset: Offset(0, 5)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: const BoxDecoration(
              color: Color(0xFF16A34A),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          const Text('Rider is on the way',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: _ink)),
        ],
      ),
    );
  }

  Widget _riderCard(BuildContext context, RiderTracking t) {
    final p = t.partner;
    final eta = t.etaLabel ?? '${t.etaMinutes ?? 0} min';
    final distance = t.distanceKm;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(color: Color(0x1A000000), blurRadius: 18, offset: Offset(0, -4)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCE3EC),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: const BoxDecoration(
                      color: _soft,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person_rounded,
                        size: 30, color: Color(0xFF9FB3CF)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p?.name ?? 'Rider',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w800, color: _ink)),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(Icons.star_rounded,
                                size: 14, color: Color(0xFFFFB300)),
                            const SizedBox(width: 3),
                            Text('${p?.rating ?? 4.8}',
                                style: const TextStyle(
                                    fontSize: 12.5, fontWeight: FontWeight.w700, color: _ink)),
                            Text(' · ${p?.vehicleNumber ?? ''}',
                                style: const TextStyle(fontSize: 12, color: _muted)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  _roundAction(
                    icon: Icons.call_rounded,
                    onTap: p?.phone == null ? null : () => _call(p?.phone),
                  ),
                  const SizedBox(width: 8),
                  _roundAction(
                    icon: Icons.chat_bubble_rounded,
                    onTap: _openChat,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: _soft,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(eta,
                              style: const TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.w800, color: _navy)),
                          const SizedBox(height: 2),
                          Text(
                              distance != null
                                  ? '${distance.toStringAsFixed(1)} km away · arriving soon'
                                  : 'Arriving soon',
                              style: const TextStyle(fontSize: 11.5, color: _muted)),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('Rider Assigned',
                            style: TextStyle(fontSize: 11, color: _muted)),
                        const SizedBox(height: 3),
                        Text(
                            t.status.isEmpty
                                ? 'On the way'
                                : t.status[0].toUpperCase() + t.status.substring(1),
                            style: const TextStyle(
                                fontSize: 12.5, fontWeight: FontWeight.w700, color: _ink)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: const LinearProgressIndicator(
                  value: 0.6,
                  minHeight: 6,
                  backgroundColor: Color(0xFFE4ECF7),
                  color: _navy,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _roundAction({required IconData icon, required VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _soft,
          border: Border.all(color: _softBorder),
        ),
        child: Icon(icon,
            size: 20, color: onTap == null ? const Color(0xFFB7C4D6) : _navy),
      ),
    );
  }
}

class _LiveMap extends StatelessWidget {
  const _LiveMap({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final path = _routePath(size);
        final metric = path.computeMetrics().first;
        final end = metric.getTangentForOffset(metric.length)!.position;
        return Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _MapPainter())),
            Positioned(
              left: end.dx - 26,
              top: end.dy - 52,
              child: const _DestinationMarker(),
            ),
            AnimatedBuilder(
              animation: animation,
              builder: (context, _) {
                final t = 0.10 + 0.80 * animation.value;
                final pos = metric
                    .getTangentForOffset(metric.length * t)!
                    .position;
                return Positioned(
                  left: pos.dx - 22,
                  top: pos.dy - 22,
                  child: const _RiderMarker(),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

Path _routePath(Size size) {
  final path = Path();
  final start = Offset(size.width * 0.16, size.height * 0.52);
  final c1 = Offset(size.width * 0.30, size.height * 0.46);
  final c2 = Offset(size.width * 0.50, size.height * 0.24);
  final end = Offset(size.width * 0.82, size.height * 0.18);
  path.moveTo(start.dx, start.dy);
  path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, end.dx, end.dy);
  return path;
}

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()..color = const Color(0xFFE9EFF7);
    canvas.drawRect(Offset.zero & size, background);

    final park = Paint()..color = const Color(0xFFDCEEDF);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-20, size.height * 0.08, size.width * 0.40, size.height * 0.20),
        const Radius.circular(28),
      ),
      park,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.62, size.height * 0.34, size.width * 0.5, size.height * 0.18),
        const Radius.circular(28),
      ),
      park,
    );

    final roadOuter = Paint()
      ..color = Colors.white
      ..strokeWidth = 16
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final roadInner = Paint()
      ..color = const Color(0xFFF6F9FD)
      ..strokeWidth = 9
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    void road(Offset a, Offset b) {
      canvas.drawLine(a, b, roadOuter);
      canvas.drawLine(a, b, roadInner);
    }

    road(Offset(0, size.height * 0.36), Offset(size.width, size.height * 0.31));
    road(Offset(0, size.height * 0.58), Offset(size.width, size.height * 0.55));
    road(Offset(size.width * 0.30, 0), Offset(size.width * 0.24, size.height));
    road(Offset(size.width * 0.66, 0), Offset(size.width * 0.72, size.height));

    final route = _routePath(size);
    final routePaint = Paint()
      ..color = const Color(0xFF7FA6E0)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    _drawDashed(canvas, route, routePaint);
  }

  void _drawDashed(Canvas canvas, Path path, Paint paint) {
    const dash = 9.0;
    const gap = 7.0;
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RiderMarker extends StatelessWidget {
  const _RiderMarker();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFFFE0C7), width: 2),
        boxShadow: const [
          BoxShadow(color: Color(0x33000000), blurRadius: 10, offset: Offset(0, 3)),
        ],
      ),
      child: const Icon(Icons.two_wheeler_rounded, color: _orange, size: 24),
    );
  }
}

class _DestinationMarker extends StatelessWidget {
  const _DestinationMarker();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: _navy,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: const [
              BoxShadow(color: Color(0x33000000), blurRadius: 10, offset: Offset(0, 3)),
            ],
          ),
          child: const Icon(Icons.restaurant_rounded, color: Colors.white, size: 22),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Text('Restaurant',
              style: TextStyle(
                  fontSize: 10, fontWeight: FontWeight.w700, color: _navy)),
        ),
      ],
    );
  }
}
