import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/rider_flow_data.dart';
import '../theme/oxro_theme.dart';
import '../widgets/oxro_widgets.dart';
import 'rider_otp_screen.dart';

class RiderHandoverScreen extends StatefulWidget {
  const RiderHandoverScreen({super.key, required this.data});
  final RiderFlowData data;

  @override
  State<RiderHandoverScreen> createState() => _RiderHandoverScreenState();
}

class _RiderHandoverScreenState extends State<RiderHandoverScreen> {
  static const _items = <_PackingItem>[
    _PackingItem('2× Hyderabadi Chicken Biryani', 'Hot foil container + raita cup', '₹440', Icons.rice_bowl_outlined),
    _PackingItem('1× Fresh Mint Lime Soda', 'Spill-proof sealed bottle', '₹100', Icons.local_drink_outlined),
    _PackingItem('Cutlery, Tissues & Bill Copy', '2 sets packed inside outer pouch', 'Included', Icons.restaurant_outlined),
    _PackingItem('Tamper-Evident OXRO Seal', 'Bag sealed & labelled #OX-4928', 'Sealed', Icons.verified_user_outlined),
  ];

  Future<void> _callRider() async {
    final number = RiderFlowData.riderPhone.replaceAll(RegExp(r'[^+0-9]'), '');
    try {
      final opened = await launchUrl(Uri(scheme: 'tel', path: number), mode: LaunchMode.externalApplication);
      if (!opened && mounted) showOxroMessage(context, 'Unable to open the phone dialer.');
    } catch (_) {
      if (mounted) showOxroMessage(context, 'Phone call is not available on this device.');
    }
  }

  Future<void> _proceed() async {
    if (!widget.data.allPacked) {
      showOxroMessage(context, 'Please verify all ${_items.length} packing items first.');
      return;
    }
    await Navigator.push(context, MaterialPageRoute(builder: (_) => RiderOtpScreen(data: widget.data)));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.data.packedCount;
    return Scaffold(
      body: Column(children: [
        OxroHeader(
          title: 'Rider Handover',
          subtitle: 'Royal Kitchens • Order #${RiderFlowData.orderId}',
          progressStep: 1,
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            decoration: BoxDecoration(color: const Color(0xFF064E3B), borderRadius: BorderRadius.circular(24), border: Border.all(color: const Color(0xFF34D399))),
            child: const Text('Gate 2 Ready', style: TextStyle(color: Color(0xFFD1FAE5), fontSize: 9.5, fontWeight: FontWeight.w800)),
          ),
        ),
        Expanded(child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 24), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Container(
              height: 132,
              width: double.infinity,
              decoration: const BoxDecoration(gradient: LinearGradient(colors: [OxroColors.navyDark, OxroColors.navy, OxroColors.blue])),
              child: Stack(children: [
                Positioned(right: -8, bottom: -20, child: Image.asset('assets/images/rider/rider_handover.png', width: 185, height: 150, fit: BoxFit.contain)),
                const Positioned(left: 15, top: 19, right: 120, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('SEAL & HAND OVER', style: TextStyle(color: Color(0xFFBAE6FD), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.1)),
                  SizedBox(height: 7),
                  Text('Verify every item before sharing the pickup OTP.', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900, height: 1.2)),
                ])),
              ]),
            ),
          ),
          const SizedBox(height: 13),
          OxroCard(child: Column(children: [
            Row(children: [
              ClipOval(child: Image.asset('assets/images/rider/rider_avatar.jpg', width: 48, height: 48, fit: BoxFit.cover)),
              const SizedBox(width: 10),
              const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(RiderFlowData.riderName, style: TextStyle(color: OxroColors.navy, fontSize: 14, fontWeight: FontWeight.w900)),
                Text('4.9 ★  •  Scooter  •  TN 09 CX 4821', style: TextStyle(color: OxroColors.muted, fontSize: 10.5)),
                Text('Waiting at Pickup Gate 2 • 1 min', style: TextStyle(color: OxroColors.success, fontSize: 10, fontWeight: FontWeight.w700)),
              ])),
              const Text('AT COUNTER', style: TextStyle(color: OxroColors.success, fontSize: 9.5, fontWeight: FontWeight.w900)),
            ]),
            const Divider(height: 22),
            Row(children: [
              Expanded(child: OutlinedButton.icon(onPressed: _callRider, icon: const Icon(Icons.call, size: 16), label: const Text('Call Rider'))),
              const SizedBox(width: 8),
              Expanded(child: OutlinedButton.icon(onPressed: () => showOxroMessage(context, 'Rider notified: bag ready at Gate 2.'), icon: const Icon(Icons.campaign_outlined, size: 16), label: const Text('Ping at Gate 2'))),
            ]),
          ])),
          const SizedBox(height: 13),
          OxroCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: sectionTitle('Packing & Seal Checklist', trailing: '$count / 4 Ready')),
              Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), decoration: BoxDecoration(color: widget.data.allPacked ? OxroColors.success : const Color(0xFFB45309), borderRadius: BorderRadius.circular(20)), child: Text('$count / 4', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900))),
            ]),
            const SizedBox(height: 10),
            ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: count / 4, minHeight: 6, backgroundColor: OxroColors.paleBlue, valueColor: const AlwaysStoppedAnimation(OxroColors.success))),
            const SizedBox(height: 9),
            const Text('Customer: Ravi Kumar  •  Paid via UPI  •  ₹540', style: TextStyle(color: OxroColors.muted, fontSize: 10.5, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            ...List.generate(_items.length, (index) {
              final item = _items[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 7),
                decoration: BoxDecoration(color: const Color(0xFFF5F7FC), border: Border.all(color: OxroColors.outline.withValues(alpha: .4)), borderRadius: BorderRadius.circular(12)),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => setState(() => widget.data.packingChecks[index] = !widget.data.packingChecks[index]),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                    child: Row(children: [
                      Checkbox(
                        value: widget.data.packingChecks[index],
                        activeColor: OxroColors.success,
                        onChanged: (value) => setState(() => widget.data.packingChecks[index] = value ?? false),
                      ),
                      Icon(item.icon, color: OxroColors.blue, size: 19),
                      const SizedBox(width: 8),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(item.title, style: const TextStyle(color: OxroColors.navy, fontSize: 11.5, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 2),
                        Text(item.subtitle, style: const TextStyle(color: OxroColors.muted, fontSize: 9.5)),
                      ])),
                      const SizedBox(width: 5),
                      Text(item.amount, style: const TextStyle(color: OxroColors.navy, fontSize: 10.5, fontWeight: FontWeight.w800)),
                    ]),
                  ),
                ),
              );
            }),
            const SizedBox(height: 9),
            OxroPrimaryButton(label: 'Verify Rider OTP & Hand Over', icon: Icons.pin, enabled: widget.data.allPacked, onPressed: _proceed),
            const SizedBox(height: 7),
            Text(widget.data.allPacked ? 'All items are verified. Continue to the 4-digit pickup OTP.' : 'Confirm all 4 items are packed and sealed before requesting the OTP.', textAlign: TextAlign.center, style: const TextStyle(color: OxroColors.muted, fontSize: 10)),
          ])),
        ]))),
      ]),
      bottomNavigationBar: const OxroBottomNav(),
    );
  }
}

class _PackingItem {
  const _PackingItem(this.title, this.subtitle, this.amount, this.icon);
  final String title;
  final String subtitle;
  final String amount;
  final IconData icon;
}
