import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/dineout_models.dart';
import '../../state/dineout_store.dart';
import '../../theme/oxro_dineout_theme.dart';
import '../../widgets/dineout_widgets.dart';
import 'package:restaurant_partner/app/router/oxro_page_route.dart';
import 'booking_details_screen.dart';
import 'table_order_screen.dart';
import 'dineout_bill_screen.dart';
import 'dining_history_screen.dart';
import 'dining_setup_screen.dart';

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
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => _WalkInSeatSheet(maxParty: store.maxParty, tables: List<DiningTable>.from(store.tables)),
    );
    if (!mounted || result == null) return;
    final ok = store.seatWalkIn(name: result.name, guests: result.guests, tableId: result.tableId);
    showAppMessage(context, ok ? 'Guest seated at ${result.tableId}' : 'Unable to assign this table');
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DineOutStore>(builder: (context, store, _) {
      final bookings = store.bookings;
      final seated = store.activeOrders;
      return PartnerScaffold(
        title: 'Dine-Out', subtitle: 'Royal Kitchens \u2022 Table Hub', selectedTab: 0,
        actions: [
          IconButton(onPressed: () => _openWalkIn(store), tooltip: 'Walk-in guest', icon: const Icon(Icons.person_add_alt_1, color: Colors.white)),
          IconButton(onPressed: () => pushScreen(context, const DiningHistoryScreen()), tooltip: 'History', icon: const Icon(Icons.history, color: Colors.white)),
        IconButton(onPressed: () => pushScreen(context, const DiningSetupScreen()), tooltip: 'Setup', icon: const Icon(Icons.tune_rounded, color: Colors.white)),
        ],
        floatingActionButton: FloatingActionButton.extended(onPressed: () => _openWalkIn(store), backgroundColor: OxroDineoutTheme.blue, foregroundColor: Colors.white, icon: const Icon(Icons.add), label: const Text('Walk-in')),
        body: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 92), children: [
          SectionCard(padding: const EdgeInsets.all(14), child: Column(children: [
            Row(children: [
              const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Floor Capacity', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: OxroDineoutTheme.navyMid)), SizedBox(height: 3), Text('Live dining floor status', style: TextStyle(fontSize: 11, color: OxroDineoutTheme.muted))])),
              Switch.adaptive(value: store.accepting, onChanged: (_) => store.toggleAccepting(), activeThumbColor: OxroDineoutTheme.blue),
              Text(store.accepting ? 'Accepting' : 'Paused', style: TextStyle(color: store.accepting ? OxroDineoutTheme.green : OxroDineoutTheme.red, fontWeight: FontWeight.w800, fontSize: 11)),
            ]),
            const Divider(height: 20),
            Row(children: [
              StatTile(label: 'Today Covers', value: '${store.todayCovers}', note: '+14% wk'),
              const SizedBox(width: 8),
              const StatTile(label: 'Dine-Out Bill', value: '\u20B918.4k', note: 'Avg \u20B91,150'),
              const SizedBox(width: 8),
              const StatTile(label: 'Avg Stay', value: '52m', note: 'On-time'),
            ]),
          ])),
          const SizedBox(height: 16),
          Container(padding: const EdgeInsets.all(4), decoration: BoxDecoration(color: const Color(0xFFE8EAF3), borderRadius: BorderRadius.circular(30)), child: Row(children: [
            _tabButton('Bookings (${bookings.length})', 0), _tabButton('Dining (${seated.length})', 1), _tabButton('Tables (${store.tables.length})', 2),
          ])),
          const SizedBox(height: 14),
          if (selectedView == 0) ...[
            const SectionHeading('OXRO App Reservations'),
            const SizedBox(height: 8),
            if (bookings.isEmpty) const _EmptyState(icon: Icons.event_available, title: 'No upcoming bookings', detail: 'New table reservations will appear here.'),
            ...bookings.map((booking) => _BookingCard(booking: booking, onOpen: () => pushScreen(context, BookingDetailsScreen(bookingId: booking.id)))),
          ] else if (selectedView == 1) ...[
            const SectionHeading('Active Seated Tables'),
            const SizedBox(height: 8),
            if (seated.isEmpty) const _EmptyState(icon: Icons.table_restaurant, title: 'No active diners', detail: 'Accepted bookings and walk-in guests appear here.'),
            ...seated.map((order) => _SeatedCard(order: order)),
          ] else ...[
            Row(children: [const Expanded(child: SectionHeading('Floor Map')), StatusPill('Free', kind: 'grey'), const SizedBox(width: 5), const StatusPill('Reserved'), const SizedBox(width: 5), const StatusPill('Seated', kind: 'green')]),
            const SizedBox(height: 8),
            GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: store.tables.length, gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 9, mainAxisSpacing: 9, childAspectRatio: 1.18), itemBuilder: (context, index) {
              final table = store.tables[index];
              final color = table.status == 'seated' ? OxroDineoutTheme.navy : table.status == 'reserved' ? OxroDineoutTheme.paleBlue : Colors.white;
              final foreground = table.status == 'seated' ? Colors.white : table.status == 'reserved' ? OxroDineoutTheme.blue : OxroDineoutTheme.navyMid;
              return InkWell(
                borderRadius: BorderRadius.circular(15),
                onTap: () => showDialog<void>(context: context, builder: (dialogContext) => AlertDialog(
                  title: Text('Table ${table.id}'), content: Text('${table.seats} seats \u2022 ${table.zone}\nCurrent status: ${table.status.toUpperCase()}'),
                  actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Close')), FilledButton(onPressed: () { store.cycleFloorTable(table.id); Navigator.pop(dialogContext); }, child: const Text('Change Status'))],
                )),
                child: Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: table.active ? color : const Color(0xFFE7E7ED), borderRadius: BorderRadius.circular(15), border: Border.all(color: table.status == 'reserved' ? const Color(0xFF93C5FD) : OxroDineoutTheme.border)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(table.id, style: TextStyle(color: foreground, fontWeight: FontWeight.w900, fontSize: 16)), Text('${table.seats}P', style: TextStyle(color: foreground, fontSize: 10, fontWeight: FontWeight.w700))]),
                  Text(table.active ? table.status.toUpperCase() : 'OFFLINE', style: TextStyle(color: foreground, fontSize: 10, fontWeight: FontWeight.w800)),
                ])),
              );
            }),
          ],
        ]),
      );
    });
  }

  Widget _tabButton(String label, int index) => Expanded(child: InkWell(onTap: () => setState(() => selectedView = index), borderRadius: BorderRadius.circular(25), child: AnimatedContainer(duration: const Duration(milliseconds: 160), padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2), decoration: BoxDecoration(color: selectedView == index ? OxroDineoutTheme.blue : Colors.transparent, borderRadius: BorderRadius.circular(25)), child: Text(label, textAlign: TextAlign.center, style: TextStyle(color: selectedView == index ? Colors.white : OxroDineoutTheme.muted, fontSize: 11, fontWeight: FontWeight.w800)))));
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking, required this.onOpen});
  final Booking booking; final VoidCallback onOpen;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(top: 10), child: SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [CircleAvatar(radius: 22, backgroundColor: OxroDineoutTheme.paleBlue, child: Text(booking.guestName.split(' ').take(2).map((e) => e[0]).join(), style: const TextStyle(color: OxroDineoutTheme.blue, fontWeight: FontWeight.w900))), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(booking.guestName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, color: OxroDineoutTheme.navyMid)), const SizedBox(height: 3), Text('${booking.guests} Guests \u2022 ${booking.time} \u2022 Table ${booking.tableId}', style: const TextStyle(fontSize: 11, color: OxroDineoutTheme.muted))])), StatusPill(booking.status, kind: booking.status == 'New Request' ? 'amber' : 'green')]),
    const SizedBox(height: 10), Container(width: double.infinity, padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: OxroDineoutTheme.paleBlue, borderRadius: BorderRadius.circular(10)), child: Text(booking.dishes.isEmpty ? 'Table QR menu on arrival' : booking.dishes.map((d) => '${d.qty}x ${d.name}').join(' \u2022 '), style: const TextStyle(fontSize: 11, color: OxroDineoutTheme.navyMid, fontWeight: FontWeight.w600))),
    const SizedBox(height: 10), Row(children: [TextButton(onPressed: onOpen, child: const Text('Details')), const Spacer(), TextButton(onPressed: () async { final yes = await _confirm(context, 'Decline booking?', 'This reservation will be removed.'); if (yes && context.mounted) { context.read<DineOutStore>().declineBooking(booking.id); showAppMessage(context, 'Booking declined'); } }, style: TextButton.styleFrom(foregroundColor: OxroDineoutTheme.red), child: const Text('Decline')), const SizedBox(width: 5), FilledButton(onPressed: () {
      final store = context.read<DineOutStore>();
      if (booking.status == 'New Request') { store.acceptBooking(booking.id); showAppMessage(context, 'Booking confirmed for ${booking.guestName}'); }
      else { final ok = store.checkInBooking(booking.id); showAppMessage(context, ok ? '${booking.guestName} checked in at ${booking.tableId}' : 'Table is unavailable'); }
    }, child: Text(booking.status == 'New Request' ? 'Accept' : 'Guest Arrived'))]),
  ])));
}

class _SeatedCard extends StatelessWidget {
  const _SeatedCard({required this.order});
  final DiningOrder order;

  String get _itemsLabel {
    if (order.items.isEmpty) return 'Scan Table QR to order via OXRO App';
    final visible = order.items.take(2).map((i) => '${i.qty}x ${i.name}').join(' \u2022 ');
    final extra = order.items.length - 2;
    return extra > 0 ? '$visible  +$extra more' : visible;
  }

  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(top: 10), child: SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [Container(width: 46, height: 46, decoration: BoxDecoration(gradient: const LinearGradient(colors: [OxroDineoutTheme.navy, OxroDineoutTheme.blue]), borderRadius: BorderRadius.circular(12)), child: Center(child: Text(order.tableId, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)))), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(order.guestName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, color: OxroDineoutTheme.navyMid)), Text('${order.guests} Guests \u2022 ${order.source}', style: const TextStyle(fontSize: 11, color: OxroDineoutTheme.muted))])), Text(inr(order.items.fold<int>(0, (s, i) => s + i.total)), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: OxroDineoutTheme.navyMid))]),
    const SizedBox(height: 10), Text(_itemsLabel, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, color: OxroDineoutTheme.muted)),
    const SizedBox(height: 9), Row(children: [Flexible(child: StatusPill(order.kitchenStage, kind: order.kitchenStage == 'Served' ? 'green' : 'blue')), const SizedBox(width: 8), OutlinedButton.icon(onPressed: () => pushScreen(context, TableOrderScreen(tableId: order.tableId)), style: OutlinedButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap, visualDensity: VisualDensity.compact, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8)), icon: const Icon(Icons.restaurant_menu, size: 16), label: const Text('View Order')), const SizedBox(width: 6), FilledButton.icon(onPressed: () => pushScreen(context, DineOutBillScreen(tableId: order.tableId)), style: FilledButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap, visualDensity: VisualDensity.compact, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)), icon: const Icon(Icons.receipt_long, size: 16), label: const Text('Bill'))]),
  ])));
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.title, required this.detail});
  final IconData icon; final String title; final String detail;
  @override
  Widget build(BuildContext context) => SectionCard(child: Column(children: [Icon(icon, color: OxroDineoutTheme.muted, size: 34), const SizedBox(height: 7), Text(title, style: const TextStyle(fontWeight: FontWeight.w800)), const SizedBox(height: 3), Text(detail, textAlign: TextAlign.center, style: const TextStyle(color: OxroDineoutTheme.muted, fontSize: 12))]));
}

Future<bool> _confirm(BuildContext context, String title, String detail) async => await showDialog<bool>(context: context, builder: (context) => AlertDialog(title: Text(title), content: Text(detail), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Confirm'))])) ?? false;

class _WalkInResult {
  const _WalkInResult({required this.name, required this.guests, required this.tableId});
  final String name;
  final int guests;
  final String tableId;
}

class _WalkInSeatSheet extends StatefulWidget {
  const _WalkInSeatSheet({required this.maxParty, required this.tables});
  final int maxParty;
  final List<DiningTable> tables;

  @override
  State<_WalkInSeatSheet> createState() => _WalkInSeatSheetState();
}

class _WalkInSeatSheetState extends State<_WalkInSeatSheet> {
  final _nameController = TextEditingController();
  int _guests = 4;
  String? _selectedTable;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final candidates = widget.tables.where((t) => t.active && t.status == 'free' && t.seats >= _guests).toList();
    _selectedTable ??= candidates.isEmpty ? null : candidates.first.id;
    if (_selectedTable != null && !candidates.any((t) => t.id == _selectedTable)) _selectedTable = candidates.isEmpty ? null : candidates.first.id;
    return Padding(
      padding: EdgeInsets.only(left: 20, right: 20, top: 18, bottom: MediaQuery.of(context).viewInsets.bottom + 22),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Center(child: Container(width: 42, height: 4, decoration: BoxDecoration(color: OxroDineoutTheme.border, borderRadius: BorderRadius.circular(8)))),
        const SizedBox(height: 18),
        const Text('Seat Walk-in Guest', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: OxroDineoutTheme.navyMid)),
        const SizedBox(height: 14),
        TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Guest name', hintText: 'e.g. Ramesh Kannan')),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: DropdownButtonFormField<int>(initialValue: _guests, decoration: const InputDecoration(labelText: 'Party size'), items: [2, 4, 6, 8, 10, 12].where((v) => v <= widget.maxParty).map((v) => DropdownMenuItem(value: v, child: Text('$v guests'))).toList(), onChanged: (v) => setState(() { _guests = v ?? 4; _selectedTable = null; }))),
          const SizedBox(width: 12),
          Expanded(child: DropdownButtonFormField<String>(initialValue: _selectedTable, decoration: const InputDecoration(labelText: 'Assign table'), hint: const Text('No free table'), items: candidates.map((t) => DropdownMenuItem(value: t.id, child: Text('${t.id} \u2022 ${t.seats} seats'))).toList(), onChanged: (v) => setState(() => _selectedTable = v))),
        ]),
        const SizedBox(height: 16),
        PrimaryAction(label: 'Seat Guest Now', icon: Icons.event_seat, onPressed: _selectedTable == null ? null : () {
          Navigator.pop(context, _WalkInResult(name: _nameController.text, guests: _guests, tableId: _selectedTable!));
        }),
      ]),
    );
  }
}

