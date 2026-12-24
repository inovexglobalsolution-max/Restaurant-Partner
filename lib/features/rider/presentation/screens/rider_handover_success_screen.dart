import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/rider_flow_data.dart';
import '../theme/oxro_theme.dart';
import '../widgets/oxro_widgets.dart';

class RiderHandoverSuccessScreen extends StatelessWidget {
  const RiderHandoverSuccessScreen({super.key});

  Future<void> _callRider(BuildContext context) async {
    final number = RiderFlowData.riderPhone.replaceAll(RegExp(r'[^+0-9]'), '');
    try {
      final ok = await launchUrl(Uri(scheme: 'tel', path: number), mode: LaunchMode.externalApplication);
      if (!ok && context.mounted) showOxroMessage(context, 'Unable to open the phone dialer.');
    } catch (_) {
      if (context.mounted) showOxroMessage(context, 'Phone call is not available on this device.');
    }
  }

  void _openRiderHub(BuildContext context) {
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  void _showTrackingInfo(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Live order tracking'),
        content: const Text('This demo shows the route illustration only. Connect the OXRO order-tracking API and rider GPS stream to show a live location and ETA.'),
        actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Close'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(children: [
        OxroHeader(
          title: 'Handover Complete',
          subtitle: 'Royal Kitchens • Order #${RiderFlowData.orderId}',
          progressStep: 3,
          trailing: Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6), decoration: BoxDecoration(color: const Color(0xFF064E3B), borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFF34D399))), child: const Text('On Trip', style: TextStyle(color: Color(0xFFD1FAE5), fontSize: 9.5, fontWeight: FontWeight.w800))),
        ),
        Expanded(child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 22), child: Column(children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(color: OxroColors.successPale, borderRadius: BorderRadius.circular(17), border: Border.all(color: const Color(0xFFBBF7D0))),
            child: Column(children: [
              const CircleAvatar(radius: 25, backgroundColor: OxroColors.success, child: Icon(Icons.check_rounded, color: Colors.white, size: 31)),
              const SizedBox(height: 9),
              const Text('Order Successfully Handed Over!', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF14532D), fontSize: 16, fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              Text('#${RiderFlowData.orderId} picked up by ${RiderFlowData.riderName}', style: const TextStyle(color: Color(0xFF166534), fontSize: 11, fontWeight: FontWeight.w600)),
              const SizedBox(height: 9),
              Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: OxroColors.success, borderRadius: BorderRadius.circular(30)), child: const Text('OTP VERIFIED  •  4829', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .4))),
            ]),
          ),
          const SizedBox(height: 13),
          OxroCard(child: Column(children: [
            Row(children: [
              _summary('COUNTER WAIT', '1m 20s'),
              _summary('SEAL STATUS', 'Tamper-safe'),
              _summary('ORDER VALUE', '₹540'),
            ]),
            const Divider(height: 22),
            Row(children: [
              ClipOval(child: Image.asset('assets/images/rider/rider_avatar.jpg', width: 45, height: 45, fit: BoxFit.cover)),
              const SizedBox(width: 10),
              const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(RiderFlowData.riderName, style: TextStyle(color: OxroColors.navy, fontSize: 13.5, fontWeight: FontWeight.w900)),
                Text('4.9 ★  •  2× Chicken Biryani, 1× Mint Lime Soda', style: TextStyle(color: OxroColors.muted, fontSize: 10)),
              ])),
              IconButton(onPressed: () => _callRider(context), icon: const Icon(Icons.call, color: OxroColors.navy)),
            ]),
          ])),
          const SizedBox(height: 13),
          ClipRRect(borderRadius: BorderRadius.circular(16), child: Stack(children: [
            Image.asset('assets/images/rider/city_map.jpg', height: 172, width: double.infinity, fit: BoxFit.cover),
            Container(height: 172, color: OxroColors.navyDark.withValues(alpha: .28)),
            Positioned(top: 11, left: 11, child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)), child: const Row(children: [Icon(Icons.circle, color: OxroColors.success, size: 8), SizedBox(width: 6), Text('En route to Ravi Kumar', style: TextStyle(color: OxroColors.navy, fontSize: 10, fontWeight: FontWeight.w800))]))),
            const Positioned(left: 13, right: 13, bottom: 12, child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('12 min ETA • 1.8 km', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900, shadows: [Shadow(color: Colors.black87, blurRadius: 6)])),
              Text('TN 09 CX 4821', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800, shadows: [Shadow(color: Colors.black87, blurRadius: 6)])),
            ])),
          ])),
          const SizedBox(height: 13),
          OxroCard(child: Column(children: [
            const _InfoRow(label: 'Payment Mode', value: 'Paid via UPI • ₹540'),
            const Divider(height: 18),
            const _InfoRow(label: 'Partner Settlement', value: 'Queued for Payout', valueColor: OxroColors.success),
            const SizedBox(height: 12),
            OxroPrimaryButton(label: 'Track Live Order', icon: Icons.my_location, onPressed: () => _showTrackingInfo(context)),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: OutlinedButton(onPressed: () => showOxroMessage(context, 'Live orders screen is outside this uploaded Rider Dispatch flow.'), child: const Text('Live Orders'))),
              const SizedBox(width: 8),
              Expanded(child: OutlinedButton(onPressed: () => _openRiderHub(context), child: const Text('Back to Rider Hub'))),
            ]),
          ])),
        ]))),
      ]),
      bottomNavigationBar: const OxroBottomNav(),
    );
  }

  Widget _summary(String label, String value) => Expanded(child: Column(children: [
    Text(label, textAlign: TextAlign.center, style: const TextStyle(color: OxroColors.muted, fontSize: 8.5, fontWeight: FontWeight.w600)),
    const SizedBox(height: 4),
    Text(value, textAlign: TextAlign.center, style: const TextStyle(color: OxroColors.navy, fontSize: 11, fontWeight: FontWeight.w900)),
  ]));
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.valueColor = OxroColors.navy});
  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) => Row(children: [
    Expanded(child: Text(label, style: const TextStyle(color: OxroColors.muted, fontSize: 11, fontWeight: FontWeight.w600))),
    Text(value, style: TextStyle(color: valueColor, fontSize: 11, fontWeight: FontWeight.w900)),
  ]);
}
