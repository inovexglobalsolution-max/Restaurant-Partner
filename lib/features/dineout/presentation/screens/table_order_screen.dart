import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/dineout_models.dart';
import '../../state/dineout_store.dart';
import '../../theme/oxro_dineout_theme.dart';
import '../../widgets/dineout_widgets.dart';
import 'package:restaurant_partner/app/router/oxro_page_route.dart';
import 'dineout_bill_screen.dart';

class TableOrderScreen extends StatefulWidget {
  const TableOrderScreen({super.key, required this.tableId});
  final String tableId;
  @override
  State<TableOrderScreen> createState() => _TableOrderScreenState();
}

class _TableOrderScreenState extends State<TableOrderScreen> {
  bool showAddons = false;
  String category = 'all';
  String search = '';

  @override
  Widget build(BuildContext context) => Consumer<DineOutStore>(builder: (context, store, _) {
    final order = store.orderByTable(widget.tableId);
    if (order == null) return PartnerScaffold(title: 'Table Order', selectedTab: 3, body: const Center(child: Text('No active order for this table.')));
    final quantity = order.items.fold<int>(0, (s, i) => s + i.qty);
    final subtotal = order.items.fold<int>(0, (s, i) => s + i.total);
    final pendingKotCount = order.items.fold<int>(0, (s, i) => s + i.pendingAddonQty);
    final catalog = DineOutStore.catalog.where((d) => (category == 'all' || d.category == category) && d.name.toLowerCase().contains(search.toLowerCase())).toList();
    return PartnerScaffold(
      title: 'Table ${order.tableId} \u2022 Order', subtitle: '${order.guestName} \u2022 ${order.guests} Guests', selectedTab: 3,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SafeArea(top: false, bottom: false, child: Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: OxroDineoutTheme.border))),
            child: Row(children: [
              Expanded(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [Text('$quantity items • Table ${order.tableId}', style: const TextStyle(color: OxroDineoutTheme.muted, fontSize: 10.5, fontWeight: FontWeight.w600)), Text(inr(subtotal), style: const TextStyle(color: OxroDineoutTheme.navyMid, fontSize: 17, fontWeight: FontWeight.w900))])),
              if (pendingKotCount > 0) ...[
                OutlinedButton.icon(onPressed: () { store.sendExtraKot(widget.tableId); showAppMessage(context, 'Extra KOT sent to kitchen'); }, icon: const Icon(Icons.send, size: 16), label: Text('KOT $pendingKotCount')),
                const SizedBox(width: 8),
              ],
              FilledButton.icon(onPressed: () => pushScreen(context, DineOutBillScreen(tableId: widget.tableId)), icon: const Icon(Icons.receipt_long, size: 17), label: const Text('Proceed to Bill')),
            ]),
          )),
          const DineOutBottomNavigationBar(),
        ],
      ),
      actions: [TextButton(onPressed: () => pushScreen(context, DineOutBillScreen(tableId: widget.tableId)), child: const Text('Bill', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)))],
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 110), children: [
        SectionCard(child: Row(children: [const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Customer App \u2022 Table QR', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: OxroDineoutTheme.navyMid)), SizedBox(height: 3), Text('KOT #104 • Selected by guest on OXRO App', style: TextStyle(fontSize: 11, color: OxroDineoutTheme.muted))])), StatusPill(order.kitchenStage, kind: order.kitchenStage == 'Served' ? 'green' : order.kitchenStage == 'New from App' ? 'amber' : 'blue')])) ,
        const SizedBox(height: 14),
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SectionHeading('Guest Selected Dishes'), const SizedBox(height: 10),
          if (order.items.isEmpty) const Text('No items added yet. Add items from the menu below.', style: TextStyle(fontSize: 12, color: OxroDineoutTheme.muted)),
          ...order.items.map((item) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: _itemAsset(item) == null
                      ? Container(
                          color: OxroDineoutTheme.paleBlue,
                          child: Icon(
                            item.veg ? Icons.eco : Icons.restaurant,
                            color: item.veg ? OxroDineoutTheme.green : OxroDineoutTheme.red,
                          ),
                        )
                      : Image.asset(
                          _itemAsset(item)!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: OxroDineoutTheme.paleBlue,
                            child: const Icon(Icons.restaurant),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 9),
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  border: Border.all(color: item.veg ? OxroDineoutTheme.green : OxroDineoutTheme.red),
                  color: (item.veg ? OxroDineoutTheme.green : OxroDineoutTheme.red).withValues(alpha: .16),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${item.qty}x ${item.name}', style: const TextStyle(color: OxroDineoutTheme.navyMid, fontWeight: FontWeight.w700, fontSize: 12.5)),
                  Text('${inr(item.rate)} each • ${item.id.endsWith('-addon') ? 'Extra KOT' : 'OXRO App'}', style: const TextStyle(color: OxroDineoutTheme.muted, fontSize: 10.5)),
                ]),
              ),
              const SizedBox(width: 6),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(inr(item.total), style: const TextStyle(fontWeight: FontWeight.w800, color: OxroDineoutTheme.navyMid)),
                const SizedBox(height: 3),
                StatusPill(item.status, kind: item.status == 'Served' ? 'green' : item.status == 'Preparing' ? 'blue' : 'amber'),
              ]),
            ]),
          )),
          const Divider(height: 22),
          Row(children: [Expanded(child: Text('$quantity items', style: const TextStyle(color: OxroDineoutTheme.muted, fontSize: 11.5))), Text(inr(subtotal), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: OxroDineoutTheme.navyMid))]),
          const SizedBox(height: 10),
          PrimaryAction(label: order.kitchenStage == 'New from App' ? 'Accept & Start Cooking' : order.kitchenStage == 'Preparing' ? 'Mark All Dishes Served' : 'All Dishes Served', icon: Icons.soup_kitchen, onPressed: order.kitchenStage == 'Served' ? null : () { final previousStage = order.kitchenStage; store.advanceKitchen(widget.tableId); showAppMessage(context, previousStage == 'New from App' ? 'Order accepted by kitchen' : 'Kitchen marked all dishes served'); }),
        ])),
        const SizedBox(height: 12),
        OutlinedButton.icon(onPressed: () => setState(() => showAddons = !showAddons), icon: Icon(showAddons ? Icons.expand_less : Icons.add_circle_outline), label: Text(showAddons ? 'Hide Extra Items' : 'Add Extra Item (Table Request)')),
        if (showAddons) ...[
          const SizedBox(height: 10),
          SectionCard(child: Column(children: [
            TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search extra dishes'), onChanged: (v) => setState(() => search = v)),
            const SizedBox(height: 8), SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [for (final cat in ['all', 'biryani', 'starters', 'breads', 'drinks']) Padding(padding: const EdgeInsets.only(right: 6), child: ChoiceChip(label: Text(cat == 'all' ? 'All' : cat[0].toUpperCase() + cat.substring(1)), selected: category == cat, onSelected: (_) => setState(() => category = cat), selectedColor: OxroDineoutTheme.paleBlue, labelStyle: TextStyle(color: category == cat ? OxroDineoutTheme.blue : OxroDineoutTheme.muted, fontWeight: FontWeight.w700, fontSize: 11)))])),
            const Divider(height: 20),
            if (catalog.isEmpty) const Text('No dishes match your search.', style: TextStyle(color: OxroDineoutTheme.muted, fontSize: 12)),
            ...catalog.map((dish) {
              final current = order.items.where((i) => i.id == '${dish.id}-addon').firstOrNull;
              final qty = current?.qty ?? 0;
              return Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: Row(children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: _dishAsset(dish.id) == null
                        ? Container(color: OxroDineoutTheme.paleBlue, child: Icon(dish.veg ? Icons.eco : Icons.restaurant, color: dish.veg ? OxroDineoutTheme.green : OxroDineoutTheme.red))
                        : Image.asset(_dishAsset(dish.id)!, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(width: 9), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(dish.name, style: const TextStyle(fontSize: 12, color: OxroDineoutTheme.navyMid, fontWeight: FontWeight.w800)), Text(inr(dish.rate), style: const TextStyle(fontSize: 11, color: OxroDineoutTheme.blue, fontWeight: FontWeight.w800))])),
                _QtyButton(icon: Icons.remove, onTap: () => store.addOrderQuantity(widget.tableId, dish.id, -1)), SizedBox(width: 27, child: Text('$qty', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w900))), _QtyButton(icon: Icons.add, onTap: () => store.addOrderQuantity(widget.tableId, dish.id, 1), primary: true),
              ]));
            }),
            const Divider(height: 20),
            PrimaryAction(label: 'Add KOT (${order.items.fold<int>(0, (s, i) => s + i.pendingAddonQty)} items)', icon: Icons.send, onPressed: order.items.any((i) => i.pendingAddonQty > 0) ? () { store.sendExtraKot(widget.tableId); showAppMessage(context, 'Extra KOT sent to kitchen'); } : null),
          ])),
        ],
      ]),
    );
  });

  String? _itemAsset(OrderLine item) {
    final name = item.name.toLowerCase();
    if (name.contains('biryani')) return 'assets/images/dineout/oxro_biryani.png';
    if (name.contains('naan')) return 'assets/images/dineout/oxro_butter_naan.jpg';
    if (name.contains('paneer')) return 'assets/images/dineout/oxro_paneer_tikka.jpg';
    if (name.contains('soda') || name.contains('lime')) return 'assets/images/dineout/drink.png';
    if (name.contains('chicken')) return 'assets/images/dineout/chicken.png';
    return _dishAsset(item.id);
  }

  String? _dishAsset(String id) => switch (id) {
    'D1' => 'assets/images/dineout/oxro_biryani.png',
    'D2' => 'assets/images/dineout/chicken.png',
    'D3' => 'assets/images/dineout/oxro_paneer_tikka.jpg',
    'D4' => 'assets/images/dineout/oxro_butter_naan.jpg',
    'D5' => 'assets/images/dineout/drink.png',
    _ => null,
  };
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({required this.icon, required this.onTap, this.primary = false});
  final IconData icon; final VoidCallback onTap; final bool primary;
  @override
  Widget build(BuildContext context) => InkWell(onTap: onTap, borderRadius: BorderRadius.circular(30), child: Container(width: 29, height: 29, decoration: BoxDecoration(color: primary ? OxroDineoutTheme.blue : const Color(0xFFE9EAF0), shape: BoxShape.circle), child: Icon(icon, color: primary ? Colors.white : OxroDineoutTheme.navyMid, size: 17)));
}

