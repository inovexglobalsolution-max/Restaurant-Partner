import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../state/dineout_store.dart';
import '../../data/dineout_models.dart';
import '../../theme/oxro_dineout_theme.dart';
import '../../widgets/dineout_widgets.dart';

class BookingDetailsScreen extends StatelessWidget {
  const BookingDetailsScreen({super.key, required this.bookingId});
  final String bookingId;

  @override
  Widget build(BuildContext context) => Consumer<DineOutStore>(builder: (context, store, _) {
    final Booking? booking = store.bookingById(bookingId);
    if (booking == null) return PartnerScaffold(title: 'Booking Details', selectedTab: 3, body: const Center(child: Text('This booking is no longer available.')));
    final preorderTotal = booking.dishes.fold<int>(0, (s, d) => s + d.qty * d.price);
    return PartnerScaffold(
      title: 'Booking Details', subtitle: '${booking.id} \u2022 OXRO Customer App', selectedTab: 3,
      bottomNavigationBar: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(padding: const EdgeInsets.fromLTRB(16, 9, 16, 9), decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: OxroDineoutTheme.border))), child: Row(children: [
          Expanded(child: OutlinedButton(onPressed: () async { final yes = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: const Text('Decline booking?'), content: const Text('This reservation will be cancelled.'), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Decline'))])); if (yes == true && context.mounted) { store.declineBooking(booking.id); Navigator.pop(context); } }, style: OutlinedButton.styleFrom(foregroundColor: OxroDineoutTheme.red, side: const BorderSide(color: OxroDineoutTheme.red), minimumSize: const Size(0, 42)), child: const Text('Decline'))),
          const SizedBox(width: 9),
          Expanded(flex: 2, child: FilledButton.icon(onPressed: () { if (booking.status == 'New Request') { store.acceptBooking(booking.id); showAppMessage(context, 'Booking confirmed'); } else { final success = store.checkInBooking(booking.id); if (success) { Navigator.pop(context); showAppMessage(context, 'Guest checked in at ${booking.tableId}'); } else { showAppMessage(context, 'Table is unavailable'); } } }, icon: Icon(booking.status == 'New Request' ? Icons.check_circle : Icons.how_to_reg), label: Text(booking.status == 'New Request' ? 'Accept Booking' : 'Guest Arrived'), style: FilledButton.styleFrom(minimumSize: const Size(0, 42), backgroundColor: OxroDineoutTheme.blue, foregroundColor: Colors.white))),
        ])),
        const DineOutBottomNavigationBar(),
      ]),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 28), children: [
        SectionCard(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [const Expanded(child: Text('Reservation overview', style: TextStyle(color: OxroDineoutTheme.navyMid, fontWeight: FontWeight.w800))), StatusPill(booking.status, kind: booking.status == 'New Request' ? 'amber' : 'green')]),
          const SizedBox(height: 13), Row(children: [Container(width: 58, height: 58, decoration: BoxDecoration(gradient: const LinearGradient(colors: [OxroDineoutTheme.navy, OxroDineoutTheme.blue]), borderRadius: BorderRadius.circular(15)), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text(booking.tableId, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)), Text('${store.tableById(booking.tableId)?.seats ?? booking.guests} seats', style: const TextStyle(color: Color(0xFFBFDBFE), fontSize: 9))])), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(booking.time, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: OxroDineoutTheme.navyMid)), Text('${booking.guests} Guests \u2022 ${booking.eta}', style: const TextStyle(fontSize: 11.5, color: OxroDineoutTheme.muted)), const SizedBox(height: 5), StatusPill(booking.offer)]))]),
        ])),
        const SizedBox(height: 12),
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SectionHeading('Customer Details'), const SizedBox(height: 12),
          Row(children: [CircleAvatar(radius: 25, backgroundColor: OxroDineoutTheme.paleBlue, child: Text(booking.guestName.split(' ').take(2).map((e) => e[0]).join(), style: const TextStyle(color: OxroDineoutTheme.blue, fontWeight: FontWeight.w900))), const SizedBox(width: 11), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(booking.guestName, style: const TextStyle(fontWeight: FontWeight.w800, color: OxroDineoutTheme.navyMid)), Text(booking.phone, style: const TextStyle(fontSize: 12, color: OxroDineoutTheme.muted)), Text('${booking.tier} \u2022 ${booking.history}', style: const TextStyle(fontSize: 10.5, color: OxroDineoutTheme.green))])), IconButton(onPressed: () async { final uri = Uri(scheme: 'tel', path: booking.phone.replaceAll(' ', '')); try { final launched = await launchUrl(uri); if (!launched && context.mounted) showAppMessage(context, 'Calling is not available on this device.'); } catch (_) { if (context.mounted) showAppMessage(context, 'Calling is not available on this device.'); } }, icon: const Icon(Icons.call, color: OxroDineoutTheme.blue))]),
        ])),
        const SizedBox(height: 12),
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SectionHeading('What They Booked'), const SizedBox(height: 12),
          _DetailRow('Table / zone', '${booking.tableId} \u2022 ${booking.zone}'), _DetailRow('Party', '${booking.guests} Guests \u2022 ${booking.diet}'), _DetailRow('Time slot', booking.slotRange), _DetailRow('Offer', booking.offer),
          const SizedBox(height: 7), Text('Special notes', style: TextStyle(color: OxroDineoutTheme.muted, fontSize: 11, fontWeight: FontWeight.w700)), Text(booking.notes, style: const TextStyle(fontSize: 12, color: OxroDineoutTheme.navyMid)),
        ])),
        const SizedBox(height: 12),
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SectionHeading('Pre-Ordered Dishes', trailing: Text(booking.dishes.isEmpty ? 'Table QR' : inr(preorderTotal), style: const TextStyle(color: OxroDineoutTheme.blue, fontWeight: FontWeight.w900))),
          const SizedBox(height: 10),
          if (booking.dishes.isEmpty) const Text('No pre-order yet. Guest can scan the table QR and order on arrival.', style: TextStyle(color: OxroDineoutTheme.muted, fontSize: 12))
          else ...booking.dishes.map((dish) => Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(children: [
            ClipRRect(borderRadius: BorderRadius.circular(8), child: SizedBox(width: 46, height: 46, child: Image.asset(_bookingDishAsset(dish.name), fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: OxroDineoutTheme.paleBlue, child: const Icon(Icons.restaurant))))),
            const SizedBox(width: 9), Container(width: 11, height: 11, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: dish.veg ? OxroDineoutTheme.green : OxroDineoutTheme.red), color: (dish.veg ? OxroDineoutTheme.green : OxroDineoutTheme.red).withValues(alpha: .15))), const SizedBox(width: 8), Expanded(child: Text('${dish.qty}x ${dish.name}', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700))), Text(inr(dish.qty * dish.price), style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800))]))),
          if (booking.dishes.isNotEmpty) ...[
            const Divider(), Row(children: [Expanded(child: Text(booking.prepStarted ? 'Kitchen preparing pre-order for ${booking.tableId}' : 'Hold kitchen prep until guest arrives', style: const TextStyle(fontSize: 11.5, color: OxroDineoutTheme.muted))), OutlinedButton(onPressed: () { store.setBookingPrep(booking.id, !booking.prepStarted); showAppMessage(context, booking.prepStarted ? 'KOT sent to kitchen' : 'Pre-order prep paused'); }, child: Text(booking.prepStarted ? 'KOT Sent \u2713' : 'Start Prep Now'))]),
          ],
        ])),
      ]),
    );
  });
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);
  final String label; final String value;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 9), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [SizedBox(width: 105, child: Text(label, style: const TextStyle(color: OxroDineoutTheme.muted, fontSize: 11.5))), Expanded(child: Text(value, style: const TextStyle(color: OxroDineoutTheme.navyMid, fontSize: 12, fontWeight: FontWeight.w700)))]));
}


String _bookingDishAsset(String name) {
  final n = name.toLowerCase();
  if (n.contains('biryani')) return 'assets/images/dineout/oxro_biryani.png';
  if (n.contains('naan')) return 'assets/images/dineout/oxro_butter_naan.jpg';
  if (n.contains('paneer')) return 'assets/images/dineout/oxro_paneer_tikka.jpg';
  if (n.contains('soda') || n.contains('lime')) return 'assets/images/dineout/drink.png';
  return 'assets/images/dineout/chicken.png';
}
