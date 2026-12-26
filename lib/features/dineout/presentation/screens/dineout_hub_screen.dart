import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_partner/app/router/oxro_page_route.dart';

import '../../data/dineout_models.dart';
import '../../state/dineout_store.dart';
import '../../theme/oxro_dineout_theme.dart';
import '../../widgets/dineout_widgets.dart';
import 'booking_details_screen.dart';
import 'dineout_bill_screen.dart';
import 'dining_history_screen.dart';
import 'dining_setup_screen.dart';
import 'table_order_screen.dart';

class DineOutHubScreen extends StatefulWidget {
  const DineOutHubScreen({super.key});
  @override
  State<DineOutHubScreen> createState() => _DineOutHubScreenState();
}

class _DineOutHubScreenState extends State<DineOutHubScreen> {
  int selectedView = 0;

  Future<void> _openWalkIn(DineOutStore store) async {
    final result = await showModalBottomSheet<_WalkInResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (_) => _WalkInSeatSheet(maxParty: store.maxParty, tables: List<DiningTable>.from(store.tables)),
    );
    if (!mounted || result == null) return;
    final ok = store.seatWalkIn(name: result.name, guests: result.guests, tableId: result.tableId);
    showAppMessage(context, ok ? '${result.name.isEmpty ? 'Walk-in Guest' : result.name} seated at ${result.tableId}' : 'Unable to assign this table');
  }

  @override
  Widget build(BuildContext context) => Consumer<DineOutStore>(builder: (context, store, _) {
    final occupied = store.tables.where((t) => t.status == 'seated').length;
    final guests = store.seatedGuests + store.tables.where((t) => t.status == 'seated' && store.orderByTable(t.id) == null).fold<int>(0, (sum, t) => sum + t.seats);
    return PartnerScaffold(
      title: 'Dine-Out',
      subtitle: 'Royal Kitchens • Table Hub',
      selectedTab: 3,
      headerBottomHeight: 112,
      actions: [
        TextButton.icon(
          onPressed: () => pushScreen(context, const DiningHistoryScreen()),
          icon: const Icon(Icons.history, size: 16, color: Colors.white),
          label: const Text('History', style: TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w800)),
        ),
      ],
      headerBottom: Column(children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(color: OxroDineoutTheme.navy.withValues(alpha: .55), border: Border.all(color: const Color(0xFF60A5FA).withValues(alpha: .25)), borderRadius: BorderRadius.circular(13)),
          child: Row(children: [
            ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.asset('assets/images/dineout/dineout_ambience_banner.jpg', width: 54, height: 42, fit: BoxFit.cover)),
            const SizedBox(width: 9),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Floor Capacity', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900)),
              Text('$occupied of ${store.tables.length} tables occupied • $guests guests', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFFBFDBFE), fontSize: 10.5, fontWeight: FontWeight.w600)),
            ])),
            InkWell(
              onTap: store.toggleAccepting,
              borderRadius: BorderRadius.circular(20),
              child: Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6), decoration: BoxDecoration(color: store.accepting ? const Color(0x3334D399) : const Color(0x33F59E0B), border: Border.all(color: store.accepting ? const Color(0xFF34D399) : const Color(0xFFFBBF24)), borderRadius: BorderRadius.circular(22)), child: Text(store.accepting ? 'Accepting' : 'Paused', style: TextStyle(color: store.accepting ? const Color(0xFFD1FAE5) : const Color(0xFFFEF3C7), fontSize: 10, fontWeight: FontWeight.w900))),
            ),
            const SizedBox(width: 5),
            IconButton(onPressed: () => pushScreen(context, const DiningSetupScreen()), tooltip: 'Dining setup', visualDensity: VisualDensity.compact, constraints: const BoxConstraints.tightFor(width: 32, height: 32), padding: EdgeInsets.zero, icon: const Icon(Icons.tune, color: Colors.white, size: 18)),
          ]),
        ),
        const SizedBox(height: 9),
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(color: OxroDineoutTheme.navy.withValues(alpha: .56), border: Border.all(color: const Color(0xFF60A5FA).withValues(alpha: .24)), borderRadius: BorderRadius.circular(28)),
          child: Row(children: [
            _HubTab(label: 'Bookings (${store.bookings.length})', selected: selectedView == 0, onTap: () => setState(() => selectedView = 0)),
            _HubTab(label: 'Dining (${store.activeOrders.length})', selected: selectedView == 1, onTap: () => setState(() => selectedView = 1)),
            _HubTab(label: 'Tables (${store.tables.length})', selected: selectedView == 2, onTap: () => setState(() => selectedView = 2)),
          ]),
        ),
      ]),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 13, 16, 24),
        children: [
          Row(children: [
            const StatTile(label: 'Today Covers', value: '42', note: '+14% wk'),
            const SizedBox(width: 8),
            const StatTile(label: 'Dine-Out Bill', value: '₹18.4k', note: 'Avg ₹1,150'),
            const SizedBox(width: 8),
            const StatTile(label: 'Avg Stay', value: '52m', note: 'On-time'),
          ]),
          const SizedBox(height: 14),
          if (selectedView == 0) ...[
            Row(children: [const Expanded(child: SectionHeading('OXRO App Reservations')), const Text('Evening Slot • 7–10 PM', style: TextStyle(color: OxroDineoutTheme.blue, fontSize: 10.5, fontWeight: FontWeight.w700))]),
            const SizedBox(height: 8),
            if (store.bookings.isEmpty) const _EmptyState(icon: Icons.event_available, title: 'No upcoming bookings', detail: 'New table reservations will appear here.'),
            ...store.bookings.map((booking) => _BookingCard(booking: booking)),
          ] else if (selectedView == 1) ...[
            Row(children: [const Expanded(child: SectionHeading('Active Seated Tables')), const StatusPill('Customer App Synced', kind: 'green')]),
            const SizedBox(height: 8),
            if (store.activeOrders.isEmpty) const _EmptyState(icon: Icons.table_restaurant, title: 'No active diners', detail: 'Accepted bookings and walk-in guests appear here.'),
            ...store.activeOrders.map((order) => _SeatedCard(order: order)),
          ] else ...[
            Row(children: [
              const Expanded(child: SectionHeading('Floor Map (Tap to Toggle)')),
              const StatusPill('Free', kind: 'grey'), const SizedBox(width: 4), const StatusPill('Reserved'), const SizedBox(width: 4), const StatusPill('Seated', kind: 'green'),
            ]),
            const SizedBox(height: 9),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: store.tables.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 9, mainAxisSpacing: 9, childAspectRatio: 1.12),
              itemBuilder: (context, index) {
                final table = store.tables[index];
                final seated = table.status == 'seated';
                final reserved = table.status == 'reserved';
                final bg = seated ? OxroDineoutTheme.navy : reserved ? const Color(0xFFEFF6FF) : Colors.white;
                final fg = seated ? Colors.white : reserved ? OxroDineoutTheme.blue : OxroDineoutTheme.navyMid;
                return InkWell(
                  onTap: () {
                    store.cycleFloorTable(table.id);
                    showAppMessage(context, 'Table ${table.id} updated: ${store.tableById(table.id)?.status ?? table.status}');
                  },
                  borderRadius: BorderRadius.circular(13),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(13), border: Border.all(color: seated ? OxroDineoutTheme.blue : reserved ? const Color(0xFF93C5FD) : OxroDineoutTheme.border)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Row(children: [Expanded(child: Text(table.id, style: TextStyle(color: fg, fontSize: 14, fontWeight: FontWeight.w900)),), Text('${table.seats}P', style: TextStyle(color: fg.withValues(alpha: .8), fontSize: 9.5, fontWeight: FontWeight.w800))]),
                      Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3), decoration: BoxDecoration(color: seated ? Colors.white.withValues(alpha: .16) : reserved ? const Color(0xFFDBEAFE) : const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(20)), child: Text(table.status.toUpperCase(), style: TextStyle(color: fg, fontSize: 8.5, fontWeight: FontWeight.w900))),
                    ]),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(onPressed: () => _openWalkIn(store), icon: const Icon(Icons.person_add_alt_1), label: const Text('Seat Walk-in Guest')),
          ],
        ],
      ),
    );
  });
}

class _HubTab extends StatelessWidget {
  const _HubTab({required this.label, required this.selected, required this.onTap});
  final String label; final bool selected; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Expanded(child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(24), child: AnimatedContainer(duration: const Duration(milliseconds: 140), padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2), decoration: BoxDecoration(gradient: selected ? OxroDineoutTheme.ctaGradient : null, borderRadius: BorderRadius.circular(24)), child: Text(label, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white, fontWeight: selected ? FontWeight.w900 : FontWeight.w700, fontSize: 10.5)))));
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking});
  final Booking booking;
  @override
  Widget build(BuildContext context) {
    final isNew = booking.status == 'New Request';
    return Padding(padding: const EdgeInsets.only(top: 10), child: SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(width: 43, height: 43, alignment: Alignment.center, decoration: BoxDecoration(color: OxroDineoutTheme.paleBlue, border: Border.all(color: const Color(0xFFBFDBFE)), borderRadius: BorderRadius.circular(10)), child: Text(booking.guestName.split(' ').take(2).map((s) => s.isEmpty ? '' : s[0]).join().toUpperCase(), style: const TextStyle(color: OxroDineoutTheme.blue, fontWeight: FontWeight.w900))),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(booking.guestName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: OxroDineoutTheme.navyMid, fontSize: 13, fontWeight: FontWeight.w900)), Text('${booking.guests} Guests • ${booking.time} • Table ${booking.tableId}', maxLines: 2, style: const TextStyle(color: OxroDineoutTheme.muted, fontSize: 10.5))])),
        const SizedBox(width: 6), StatusPill(booking.status, kind: isNew ? 'amber' : 'green'),
      ]),
      const SizedBox(height: 10),
      InkWell(onTap: () => pushScreen(context, BookingDetailsScreen(bookingId: booking.id)), borderRadius: BorderRadius.circular(10), child: Container(width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9), decoration: BoxDecoration(color: const Color(0xFFF7F9FD), border: Border.all(color: OxroDineoutTheme.border.withValues(alpha: .7)), borderRadius: BorderRadius.circular(10)), child: Row(children: [const Icon(Icons.smartphone, size: 16, color: OxroDineoutTheme.blue), const SizedBox(width: 7), Expanded(child: Text(booking.dishes.isEmpty ? booking.notes : 'OXRO App • ${booking.dishes.map((d) => '${d.qty}x ${d.name}').join(', ')}', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5, color: OxroDineoutTheme.navyMid, fontWeight: FontWeight.w600))), const Text('Details ›', style: TextStyle(color: OxroDineoutTheme.blue, fontSize: 10.5, fontWeight: FontWeight.w900))]))),
      const SizedBox(height: 9),
      Row(children: [
        Expanded(child: OutlinedButton(onPressed: () async { final yes = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: Text(isNew ? 'Decline booking?' : 'Cancel booking?'), content: Text('Remove ${booking.guestName} reservation?'), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Confirm'))])) ?? false; if (yes && context.mounted) { context.read<DineOutStore>().declineBooking(booking.id); showAppMessage(context, 'Reservation cancelled'); } }, style: OutlinedButton.styleFrom(minimumSize: const Size(0, 38)), child: Text(isNew ? 'Decline' : 'Cancel'))),
        const SizedBox(width: 8),
        Expanded(child: FilledButton.icon(onPressed: () { final store = context.read<DineOutStore>(); if (isNew) { store.acceptBooking(booking.id); showAppMessage(context, 'Booking confirmed for ${booking.guestName}'); } else { final ok = store.checkInBooking(booking.id); showAppMessage(context, ok ? '${booking.guestName} checked in at ${booking.tableId}' : 'Assigned table is unavailable'); } }, style: FilledButton.styleFrom(minimumSize: const Size(0, 38), backgroundColor: OxroDineoutTheme.blue, foregroundColor: Colors.white), icon: Icon(isNew ? Icons.check_circle : Icons.how_to_reg, size: 16), label: Text(isNew ? 'Accept Booking' : 'Guest Arrived', maxLines: 1, overflow: TextOverflow.ellipsis))),
      ]),
    ])));
  }
}

class _SeatedCard extends StatelessWidget {
  const _SeatedCard({required this.order});
  final DiningOrder order;
  @override
  Widget build(BuildContext context) {
    final summary = order.items.take(3).map((i) => '${i.qty}x ${i.name}').join(', ');
    final total = order.items.fold<int>(0, (sum, item) => sum + item.total);
    return Padding(padding: const EdgeInsets.only(top: 10), child: SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Container(width: 44, height: 44, alignment: Alignment.center, decoration: const BoxDecoration(gradient: OxroDineoutTheme.heroGradient, borderRadius: BorderRadius.all(Radius.circular(10))), child: Text(order.tableId, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900))), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(order.guestName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: OxroDineoutTheme.navyMid, fontWeight: FontWeight.w900, fontSize: 13)), Text('${order.guests} Guests • ${order.source}', style: const TextStyle(color: OxroDineoutTheme.muted, fontSize: 10.5))])), Text(inr(total), style: const TextStyle(color: OxroDineoutTheme.navyMid, fontWeight: FontWeight.w900, fontSize: 14))]),
      const SizedBox(height: 9),
      Container(width: double.infinity, padding: const EdgeInsets.all(9), decoration: BoxDecoration(color: const Color(0xFFF7F9FD), borderRadius: BorderRadius.circular(9)), child: Row(children: [Expanded(child: Text(summary.isEmpty ? 'Scan Table QR to order via OXRO App' : summary, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5, color: OxroDineoutTheme.navyMid))), StatusPill(order.kitchenStage, kind: order.kitchenStage == 'Served' ? 'green' : 'blue')])),
      const SizedBox(height: 9),
      Row(children: [Expanded(child: OutlinedButton.icon(onPressed: () => pushScreen(context, TableOrderScreen(tableId: order.tableId)), icon: const Icon(Icons.restaurant_menu, size: 16), label: const Text('View Order'))), const SizedBox(width: 8), Expanded(child: FilledButton.icon(onPressed: () => pushScreen(context, DineOutBillScreen(tableId: order.tableId)), icon: const Icon(Icons.receipt_long, size: 16), label: const Text('View Bill')))]),
    ])));
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.title, required this.detail});
  final IconData icon; final String title; final String detail;
  @override
  Widget build(BuildContext context) => SectionCard(child: Column(children: [Icon(icon, color: OxroDineoutTheme.muted, size: 34), const SizedBox(height: 7), Text(title, style: const TextStyle(fontWeight: FontWeight.w800)), const SizedBox(height: 3), Text(detail, textAlign: TextAlign.center, style: const TextStyle(color: OxroDineoutTheme.muted, fontSize: 12))]));
}

class _WalkInResult {
  const _WalkInResult({required this.name, required this.guests, required this.tableId});
  final String name; final int guests; final String tableId;
}

class _WalkInSeatSheet extends StatefulWidget {
  const _WalkInSeatSheet({required this.maxParty, required this.tables});
  final int maxParty; final List<DiningTable> tables;
  @override
  State<_WalkInSeatSheet> createState() => _WalkInSeatSheetState();
}

class _WalkInSeatSheetState extends State<_WalkInSeatSheet> {
  final _nameController = TextEditingController();
  int _guests = 4;
  String? _selectedTable;
  @override
  void dispose() { _nameController.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final candidates = widget.tables.where((t) => t.active && t.status == 'free' && t.seats >= _guests).toList();
    _selectedTable ??= candidates.isEmpty ? null : candidates.first.id;
    if (_selectedTable != null && !candidates.any((t) => t.id == _selectedTable)) _selectedTable = candidates.isEmpty ? null : candidates.first.id;
    final guestOptions = [2, 4, 6, 8, 10, 12].where((v) => v <= widget.maxParty).toList();
    return Padding(padding: EdgeInsets.fromLTRB(20, 18, 20, MediaQuery.of(context).viewInsets.bottom + 22), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Center(child: Container(width: 42, height: 4, decoration: BoxDecoration(color: OxroDineoutTheme.border, borderRadius: BorderRadius.circular(8)))),
      const SizedBox(height: 18), const Text('Seat Walk-in Guest', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: OxroDineoutTheme.navyMid)), const SizedBox(height: 14),
      TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Guest name', hintText: 'e.g. Ramesh Kannan')),
      const SizedBox(height: 12),
      Row(children: [Expanded(child: DropdownButtonFormField<int>(initialValue: guestOptions.contains(_guests) ? _guests : guestOptions.first, decoration: const InputDecoration(labelText: 'Party size'), items: guestOptions.map((v) => DropdownMenuItem(value: v, child: Text('$v guests'))).toList(), onChanged: (v) => setState(() { _guests = v ?? 4; _selectedTable = null; }))), const SizedBox(width: 12), Expanded(child: DropdownButtonFormField<String>(initialValue: _selectedTable, decoration: const InputDecoration(labelText: 'Assign table'), hint: const Text('No free table'), items: candidates.map((t) => DropdownMenuItem(value: t.id, child: Text('${t.id} • ${t.seats} seats'))).toList(), onChanged: (v) => setState(() => _selectedTable = v)))]),
      const SizedBox(height: 16), PrimaryAction(label: 'Seat Guest Now', icon: Icons.event_seat, onPressed: _selectedTable == null ? null : () => Navigator.pop(context, _WalkInResult(name: _nameController.text.trim(), guests: _guests, tableId: _selectedTable!))),
    ]));
  }
}
