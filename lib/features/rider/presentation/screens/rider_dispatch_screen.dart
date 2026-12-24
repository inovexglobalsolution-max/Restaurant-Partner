import 'dart:async';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/rider_flow_data.dart';
import '../theme/oxro_theme.dart';
import '../widgets/oxro_widgets.dart';
import 'rider_handover_screen.dart';

class RiderDispatchScreen extends StatefulWidget {
  const RiderDispatchScreen({super.key, required this.data});
  final RiderFlowData data;

  @override
  State<RiderDispatchScreen> createState() => _RiderDispatchScreenState();
}

class _RiderDispatchScreenState extends State<RiderDispatchScreen> {
  final List<bool> _prepReady = <bool>[false, true];
  int _stage = 0; // 0 preparing, 1 broadcasting, 2 accepted
  int _elapsedSeconds = 0;
  Timer? _elapsedTimer;
  Timer? _autoAcceptTimer;

  bool get _allPrepReady => _prepReady.every((ready) => ready);

  @override
  void dispose() {
    _elapsedTimer?.cancel();
    _autoAcceptTimer?.cancel();
    super.dispose();
  }

  void _startBroadcast() {
    if (!_allPrepReady) {
      showOxroMessage(context, 'Complete all kitchen prep items before notifying riders.');
      return;
    }
    _elapsedTimer?.cancel();
    _autoAcceptTimer?.cancel();
    setState(() {
      _stage = 1;
      _elapsedSeconds = 0;
    });
    showOxroMessage(context, 'Order #${RiderFlowData.orderId} alert sent to online riders.');
    _elapsedTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _stage == 1) setState(() => _elapsedSeconds++);
    });
    // Demo-only simulation. Replace this timer with the rider-acceptance API in production.
    _autoAcceptTimer = Timer(const Duration(milliseconds: 2400), () {
      if (mounted && _stage == 1) _acceptRider();
    });
  }

  void _acceptRider() {
    _elapsedTimer?.cancel();
    _autoAcceptTimer?.cancel();
    if (!mounted) return;
    setState(() => _stage = 2);
    showOxroMessage(context, '${RiderFlowData.riderName} accepted order #${RiderFlowData.orderId}.');
  }

  void _setDemoStage(int stage) {
    _elapsedTimer?.cancel();
    _autoAcceptTimer?.cancel();
    setState(() {
      _stage = stage;
      if (stage == 1) _elapsedSeconds = 0;
    });
  }

  Future<void> _callRider() async {
    final number = RiderFlowData.riderPhone.replaceAll(RegExp(r'[^+0-9]'), '');
    final uri = Uri(scheme: 'tel', path: number);
    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched && mounted) showOxroMessage(context, 'Unable to open the phone dialer on this device.');
    } catch (_) {
      if (mounted) showOxroMessage(context, 'Phone call is not available in this environment.');
    }
  }

  String _elapsedLabel() => '${(_elapsedSeconds ~/ 60).toString().padLeft(2, '0')}:${(_elapsedSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          OxroHeader(
            title: 'Rider Dispatch',
            subtitle: _stage == 0
                ? 'Royal Kitchens • Kitchen Prep'
                : _stage == 1
                    ? 'Royal Kitchens • Broadcasting alert'
                    : 'Royal Kitchens • ${RiderFlowData.riderName} assigned',
            progressStep: _stage + 1,
            trailing: TextButton.icon(
              onPressed: () => showOxroMessage(context, _stage == 0 ? 'Waiting for kitchen preparation.' : _stage == 1 ? 'Waiting for a rider to accept.' : '${RiderFlowData.riderName} is assigned.'),
              icon: const Icon(Icons.sync, color: Colors.white, size: 16),
              label: const Text('Sync', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 11)),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _orderSnapshot(),
                  const SizedBox(height: 14),
                  if (_stage == 0) _preparingPanel(),
                  if (_stage == 1) _broadcastPanel(),
                  if (_stage == 2) _acceptedPanel(),
                  const SizedBox(height: 14),
                  _demoStageControl(),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const OxroBottomNav(),
    );
  }

  Widget _orderSnapshot() {
    return OxroCard(
      padding: const EdgeInsets.all(14),
      borderColor: OxroColors.sky.withValues(alpha: .5),
      child: Row(
        children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('#${RiderFlowData.orderId}', style: const TextStyle(color: OxroColors.blue, fontSize: 11, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(RiderFlowData.customerName, style: const TextStyle(color: OxroColors.navy, fontWeight: FontWeight.w800, fontSize: 14)),
              const SizedBox(height: 3),
              const Text('2× Chicken Biryani • 1× Mint Lime Soda', style: TextStyle(color: OxroColors.muted, fontSize: 11)),
            ]),
          ),
          const Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('₹540', style: TextStyle(color: OxroColors.navy, fontSize: 18, fontWeight: FontWeight.w900)),
            Text('2.4 km • Prepaid', style: TextStyle(color: OxroColors.muted, fontSize: 10.5, fontWeight: FontWeight.w600)),
          ]),
        ],
      ),
    );
  }

  Widget _preparingPanel() {
    const names = ['2× Chicken Biryani', '1× Fresh Mint Lime Soda'];
    const notes = ['Hot foil container + raita cup', 'Spill-proof sealed bottle'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              Image.asset('assets/images/rider/rider_real_photo.jpg', height: 150, width: double.infinity, fit: BoxFit.cover),
              Container(height: 150, decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight, colors: [Color(0xDD06163D), Color(0x55203E8A), Colors.transparent]))),
              const Positioned(left: 16, top: 19, right: 16, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('READY FOR PICKUP?', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
                SizedBox(height: 5),
                Text('Pack it right.\nSend it fresh.', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 21, height: 1.08)),
              ])),
            ],
          ),
        ),
        const SizedBox(height: 14),
        OxroCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            sectionTitle('Kitchen preparation checklist', trailing: '${_prepReady.where((v) => v).length}/2 ready'),
            const SizedBox(height: 8),
            ...List.generate(2, (index) => CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              value: _prepReady[index],
              activeColor: OxroColors.success,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(names[index], style: const TextStyle(fontWeight: FontWeight.w800, color: OxroColors.navy, fontSize: 12.5)),
              subtitle: Text(notes[index], style: const TextStyle(fontSize: 10.5, color: OxroColors.muted)),
              onChanged: (value) => setState(() => _prepReady[index] = value ?? false),
            )),
            const SizedBox(height: 6),
            ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(
              minHeight: 6,
              value: _prepReady.where((v) => v).length / 2,
              backgroundColor: OxroColors.paleBlue,
              valueColor: const AlwaysStoppedAnimation(OxroColors.success),
            )),
            const SizedBox(height: 14),
            const Row(children: [
              Icon(Icons.location_on_outlined, color: OxroColors.success, size: 18),
              SizedBox(width: 6),
              Expanded(child: Text('Royal Kitchens • Anna Nagar', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: OxroColors.navy))),
              Text('Gate 2', style: TextStyle(color: OxroColors.success, fontWeight: FontWeight.w800, fontSize: 10.5)),
            ]),
            const SizedBox(height: 14),
            OxroPrimaryButton(
              label: 'Mark Ready & Notify Delivery Boys',
              icon: Icons.notifications_active_outlined,
              enabled: _allPrepReady,
              onPressed: _startBroadcast,
            ),
            if (!_allPrepReady) const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('Mark every preparation item ready to continue.', textAlign: TextAlign.center, style: TextStyle(color: OxroColors.muted, fontSize: 10.5)),
            ),
          ]),
        ),
      ],
    );
  }

  Widget _broadcastPanel() {
    return Column(children: [
      OxroCard(
        child: Column(children: [
          Row(children: [
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Broadcasting Order Alert', style: TextStyle(color: OxroColors.navy, fontSize: 15, fontWeight: FontWeight.w900)),
              SizedBox(height: 3),
              Text('Sending pickup alert to online riders', style: TextStyle(color: OxroColors.muted, fontSize: 11)),
            ])),
            Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6), decoration: BoxDecoration(color: OxroColors.navyDark, borderRadius: BorderRadius.circular(30)), child: Text(_elapsedLabel(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 11))),
          ]),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 18),
            decoration: BoxDecoration(color: OxroColors.paleBlue, borderRadius: BorderRadius.circular(14)),
            child: Column(children: [
              const Icon(Icons.radar, size: 62, color: OxroColors.blue),
              const SizedBox(height: 7),
              const Text('Alerting nearby delivery riders', style: TextStyle(color: OxroColors.navy, fontWeight: FontWeight.w800, fontSize: 13)),
              const SizedBox(height: 3),
              const Text('First rider to accept will be assigned', style: TextStyle(color: OxroColors.muted, fontSize: 10.5)),
              const SizedBox(height: 14),
              ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.asset('assets/images/rider/rider_pickup.jpg', height: 100, width: 230, fit: BoxFit.cover)),
            ]),
          ),
          const SizedBox(height: 13),
          Row(children: [
            _telemetry('ORDER', '#${RiderFlowData.orderId}'),
            const SizedBox(width: 8),
            _telemetry('DISTANCE', '2.4 km'),
            const SizedBox(width: 8),
            _telemetry('PAYOUT', '₹490'),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: OutlinedButton.icon(onPressed: () => showOxroMessage(context, 'Order alert re-sent to online riders.'), icon: const Icon(Icons.refresh, size: 16), label: const Text('Resend Alert'))),
            const SizedBox(width: 8),
            Expanded(child: FilledButton.icon(onPressed: _acceptRider, icon: const Icon(Icons.check_circle_outline, size: 16), label: const Text('Rider Accepted'))),
          ]),
        ]),
      ),
      const SizedBox(height: 10),
      const Text('Demo note: rider acceptance is simulated locally. Connect the dispatch API for real rider matching.', style: TextStyle(color: OxroColors.muted, fontSize: 10.5), textAlign: TextAlign.center),
    ]);
  }

  Widget _telemetry(String label, String value) {
    return Expanded(child: Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      decoration: BoxDecoration(color: const Color(0xFFF3F2FF), borderRadius: BorderRadius.circular(11)),
      child: Column(children: [
        Text(label, style: const TextStyle(color: OxroColors.muted, fontSize: 9, fontWeight: FontWeight.w700)),
        const SizedBox(height: 3),
        Text(value, style: const TextStyle(color: OxroColors.navy, fontSize: 11, fontWeight: FontWeight.w900), maxLines: 1, overflow: TextOverflow.ellipsis),
      ]),
    ));
  }

  Widget _acceptedPanel() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(color: OxroColors.successPale, border: Border.all(color: const Color(0xFFBBF7D0)), borderRadius: BorderRadius.circular(16)),
        child: Row(children: [
          const CircleAvatar(backgroundColor: OxroColors.success, child: Icon(Icons.verified, color: Colors.white)),
          const SizedBox(width: 10),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Delivery Rider Accepted!', style: TextStyle(color: Color(0xFF14532D), fontSize: 13.5, fontWeight: FontWeight.w900)),
            Text('En route to kitchen', style: TextStyle(color: Color(0xFF166534), fontSize: 10.5)),
          ])),
          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8), decoration: BoxDecoration(color: OxroColors.navyDark, borderRadius: BorderRadius.circular(10)), child: const Column(children: [
            Text('PICKUP OTP', style: TextStyle(color: Color(0xFFBFDBFE), fontSize: 8, fontWeight: FontWeight.w700)),
            Text(RiderFlowData.riderOtp, style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 2)),
          ])),
        ]),
      ),
      const SizedBox(height: 12),
      OxroCard(
        borderColor: const Color(0xFFBBF7D0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            ClipOval(child: Image.asset('assets/images/rider/rider_avatar.jpg', width: 54, height: 54, fit: BoxFit.cover)),
            const SizedBox(width: 11),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(RiderFlowData.riderName, style: TextStyle(color: OxroColors.navy, fontSize: 15, fontWeight: FontWeight.w900)),
              Text('4.9 ★  •  1.4k deliveries  •  Scooter', style: TextStyle(color: OxroColors.muted, fontSize: 10.5)),
            ])),
            const Text('2m ETA', style: TextStyle(color: OxroColors.success, fontWeight: FontWeight.w900, fontSize: 11)),
          ]),
          const SizedBox(height: 13),
          Row(children: [
            _detailBox(Icons.two_wheeler, 'Vehicle Number', RiderFlowData.riderPlate),
            const SizedBox(width: 8),
            _detailBox(Icons.phone_android, 'Mobile Number', RiderFlowData.riderPhone),
          ]),
          const SizedBox(height: 13),
          Row(children: [
            Expanded(child: OutlinedButton.icon(onPressed: _callRider, icon: const Icon(Icons.call, size: 16), label: const Text('Call Rider'))),
            const SizedBox(width: 8),
            Expanded(child: FilledButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RiderHandoverScreen(data: widget.data))),
              icon: const Icon(Icons.arrow_forward, size: 16),
              label: const Text('Handover Order'),
            )),
          ]),
        ]),
      ),
      const SizedBox(height: 12),
      ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(children: [
          Image.asset('assets/images/rider/city_map.jpg', height: 160, width: double.infinity, fit: BoxFit.cover),
          Container(height: 160, decoration: BoxDecoration(color: OxroColors.navyDark.withValues(alpha: .20))),
          const Positioned(left: 14, top: 13, child: _MapChip()),
          const Positioned(left: 14, bottom: 12, child: Text('Arun Kumar is 0.5 km away • 2m ETA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 11.5, shadows: [Shadow(color: Colors.black87, blurRadius: 6)]))),
        ]),
      ),
    ]);
  }

  Widget _detailBox(IconData icon, String label, String value) {
    return Expanded(child: Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(color: const Color(0xFFF3F2FF), borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        Icon(icon, color: OxroColors.blue, size: 19),
        const SizedBox(width: 6),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(color: OxroColors.muted, fontSize: 8.5)),
          Text(value, style: const TextStyle(color: OxroColors.navy, fontWeight: FontWeight.w800, fontSize: 9.5), maxLines: 1, overflow: TextOverflow.ellipsis),
        ])),
      ]),
    ));
  }

  Widget _demoStageControl() {
    return OxroCard(
      padding: const EdgeInsets.all(11),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Demo stage preview', style: TextStyle(color: OxroColors.muted, fontWeight: FontWeight.w700, fontSize: 10.5)),
        const SizedBox(height: 7),
        Row(children: [
          _stageChip(0, '1. Prep'),
          const SizedBox(width: 6),
          _stageChip(1, '2. Broadcast'),
          const SizedBox(width: 6),
          _stageChip(2, '3. Accepted'),
        ]),
      ]),
    );
  }

  Widget _stageChip(int stage, String label) {
    final active = _stage == stage;
    return Expanded(child: OutlinedButton(
      onPressed: () => _setDemoStage(stage),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        backgroundColor: active ? OxroColors.navyDark : Colors.white,
        foregroundColor: active ? Colors.white : OxroColors.navy,
        side: BorderSide(color: active ? OxroColors.navyDark : OxroColors.outline),
        visualDensity: VisualDensity.compact,
      ),
      child: Text(label, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800)),
    ));
  }
}

class _MapChip extends StatelessWidget {
  const _MapChip();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
    child: const Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.circle, color: OxroColors.success, size: 8),
      SizedBox(width: 6),
      Text('Rider route to kitchen', style: TextStyle(color: OxroColors.navy, fontSize: 10, fontWeight: FontWeight.w800)),
    ]),
  );
}
