import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/dineout_models.dart';
import '../../state/dineout_store.dart';
import '../../theme/oxro_dineout_theme.dart';
import '../../widgets/dineout_widgets.dart';

class DiningSetupScreen extends StatefulWidget {
  const DiningSetupScreen({super.key});
  @override
  State<DiningSetupScreen> createState() => _DiningSetupScreenState();
}

class _DiningSetupScreenState extends State<DiningSetupScreen> {
  String _activeTab = 'tables';
  bool _saving = false;

  @override
  Widget build(BuildContext context) => Consumer<DineOutStore>(
        builder: (context, store, _) => PartnerScaffold(
          title: 'Dining Setup',
          subtitle: 'Royal Kitchens • OXRO Dine-Out',
          actions: [
            TextButton.icon(
              onPressed: () => _editTable(context, store),
              icon: const Icon(Icons.add, color: Colors.white, size: 17),
              label: const Text('Table', style: TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w800)),
            ),
          ],
          headerBottomHeight: 77,
          headerBottom: _SetupLiveStrip(store: store),
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(16, 9, 16, 9),
                decoration: const BoxDecoration(
                  color: Color(0xF7FFFFFF),
                  border: Border(top: BorderSide(color: OxroDineoutTheme.border)),
                  boxShadow: [BoxShadow(color: Color(0x12050D26), blurRadius: 10, offset: Offset(0, -3))],
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: (_saving || store.setupLoading) ? null : () => _save(context, store),
                    icon: _saving
                        ? const SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.check_circle_outline, size: 18),
                    label: Text(_saving ? 'Saving…' : store.setupDirty ? 'Save & Sync Changes' : 'Save & Sync to OXRO App'),
                    style: FilledButton.styleFrom(
                      backgroundColor: OxroDineoutTheme.navy,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(46),
                      shape: const StadiumBorder(),
                    ),
                  ),
                ),
              ),
              const DineOutBottomNavigationBar(),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 13, 16, 18),
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: OxroDineoutTheme.navy,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: const Color(0xFF60A5FA).withValues(alpha: .28)),
                ),
                child: Row(children: [
                  _SetupTab(label: 'Floor & Tables', value: 'tables', selected: _activeTab, onTap: (v) => setState(() => _activeTab = v)),
                  _SetupTab(label: 'Slots & Rules', value: 'slots', selected: _activeTab, onTap: (v) => setState(() => _activeTab = v)),
                  _SetupTab(label: 'Offers & Pay', value: 'offers', selected: _activeTab, onTap: (v) => setState(() => _activeTab = v)),
                ]),
              ),
              const SizedBox(height: 14),
              if (store.setupLoading)
                const Padding(padding: EdgeInsets.all(28), child: Center(child: CircularProgressIndicator()))
              else if (_activeTab == 'tables')
                _buildTables(context, store)
              else if (_activeTab == 'slots')
                _buildSlots(context, store)
              else
                _buildOffers(context, store),
            ],
          ),
        ),
      );

  Future<void> _save(BuildContext context, DineOutStore store) async {
    setState(() => _saving = true);
    final saved = await store.saveSetup();
    if (!mounted) return;
    setState(() => _saving = false);
    showAppMessage(
      context,
      saved
          ? 'Dining setup saved on this device. Backend sync is not connected yet.'
          : 'Could not save dining setup. Please try again.',
    );
  }

  Widget _buildTables(BuildContext context, DineOutStore store) {
    final zones = <String>['All', ...{...store.tables.map((table) => table.zone)}];
    final visible = store.zoneFilter == 'All' ? store.tables : store.tables.where((table) => table.zone == store.zoneFilter).toList();
    final activeTables = store.tables.where((table) => table.active).toList();
    final activeSeats = activeTables.fold<int>(0, (sum, table) => sum + table.seats);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Expanded(child: SectionHeading('Floor & Tables')),
        Text('${activeTables.length} active • $activeSeats seats', style: const TextStyle(color: OxroDineoutTheme.muted, fontSize: 10.5, fontWeight: FontWeight.w700)),
      ]),
      const SizedBox(height: 9),
      SizedBox(
        height: 34,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: zones.map((zone) {
            final selected = store.zoneFilter == zone;
            final label = zone == 'All' ? 'All (${store.tables.length})' : zone == 'Window Booth' ? 'Window' : zone == 'Family Lounge' ? 'Family' : zone;
            return Padding(
              padding: const EdgeInsets.only(right: 7),
              child: ChoiceChip(
                label: Text(label),
                selected: selected,
                onSelected: (_) => store.setZoneFilter(zone),
                selectedColor: OxroDineoutTheme.blue,
                labelStyle: TextStyle(color: selected ? Colors.white : OxroDineoutTheme.navyMid, fontSize: 11, fontWeight: FontWeight.w800),
                side: BorderSide(color: selected ? OxroDineoutTheme.blue : OxroDineoutTheme.border),
                showCheckmark: false,
              ),
            );
          }).toList(),
        ),
      ),
      const SizedBox(height: 10),
      if (visible.isEmpty)
        const SectionCard(child: Text('No tables in this zone.', style: TextStyle(color: OxroDineoutTheme.muted, fontSize: 12)))
      else
        GridView.builder(
          itemCount: visible.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.28,
          ),
          itemBuilder: (context, index) {
            final table = visible[index];
            final tableIndex = store.tables.indexOf(table);
            final active = table.active;
            return Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: active ? const Color(0xFFECFDF5) : const Color(0xFFF3F4F8),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: active ? const Color(0xFFA7F3D0) : OxroDineoutTheme.border),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: const BoxDecoration(gradient: OxroDineoutTheme.heroGradient, borderRadius: BorderRadius.all(Radius.circular(6))),
                    child: Text(table.id, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w900)),
                  ),
                  const Spacer(),
                  Text('${table.seats} Seats', style: const TextStyle(color: OxroDineoutTheme.navyMid, fontSize: 10.5, fontWeight: FontWeight.w800)),
                ]),
                const SizedBox(height: 7),
                Text(table.zone, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: OxroDineoutTheme.navyMid, fontSize: 11.5, fontWeight: FontWeight.w800)),
                Text(active ? 'App Bookable' : 'Currently On Hold', style: TextStyle(color: active ? OxroDineoutTheme.green : OxroDineoutTheme.muted, fontSize: 10, fontWeight: FontWeight.w600)),
                const Spacer(),
                Row(children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _editTable(context, store, table: table),
                      style: OutlinedButton.styleFrom(minimumSize: const Size(0, 30), padding: const EdgeInsets.symmetric(horizontal: 5), visualDensity: VisualDensity.compact),
                      child: const Text('Edit', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800)),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => store.toggleTableActive(table),
                      style: FilledButton.styleFrom(
                        backgroundColor: active ? OxroDineoutTheme.green : const Color(0xFFFFF3D6),
                        foregroundColor: active ? Colors.white : const Color(0xFF8A5A00),
                        minimumSize: const Size(0, 30),
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        visualDensity: VisualDensity.compact,
                      ),
                      child: Text(active ? 'Available' : 'Unavailable', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800)),
                    ),
                  ),
                ]),
              ]),
            );
          },
        ),
      const SizedBox(height: 13),
      OutlinedButton.icon(onPressed: () => _editTable(context, store), icon: const Icon(Icons.add, size: 18), label: const Text('Add Dining Table')),
      const SizedBox(height: 12),
      SectionCard(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        child: Row(children: [
          Container(width: 40, height: 40, decoration: BoxDecoration(color: OxroDineoutTheme.paleBlue, borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.event_seat, color: OxroDineoutTheme.blue)),
          const SizedBox(width: 10),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Walk-In Buffer', style: TextStyle(color: OxroDineoutTheme.navyMid, fontWeight: FontWeight.w800, fontSize: 12.5)),
            Text('Keep walk-in tables off the customer app', style: TextStyle(color: OxroDineoutTheme.muted, fontSize: 10.5)),
          ])),
          Switch.adaptive(value: store.walkInBuffer, onChanged: (_) => store.toggleWalkInBuffer(), activeThumbColor: OxroDineoutTheme.blue),
        ]),
      ),
    ]);
  }

  Widget _buildSlots(BuildContext context, DineOutStore store) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [const Expanded(child: SectionHeading('Reservation Policy')), const StatusPill('OXRO App Sync')]),
          const SizedBox(height: 13),
          const Text('Booking Confirmation', style: TextStyle(color: OxroDineoutTheme.navyMid, fontSize: 12, fontWeight: FontWeight.w800)),
          const SizedBox(height: 7),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(color: const Color(0xFFF3F5FA), borderRadius: BorderRadius.circular(11)),
            child: Row(children: [
              _PolicyModeButton(label: 'Instant Confirm', selected: store.confirmMode == 'instant', onTap: () => store.setConfirmMode('instant')),
              _PolicyModeButton(label: 'Manual Review', selected: store.confirmMode == 'manual', onTap: () => store.setConfirmMode('manual')),
            ]),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _NumberStepper(title: 'Table Hold Time', value: '${store.holdTime}m', onMinus: () => store.adjustHoldTime(-5), onPlus: () => store.adjustHoldTime(5))),
            const SizedBox(width: 9),
            Expanded(child: _NumberStepper(title: 'Max Party Size', value: '${store.maxParty}P', onMinus: () => store.adjustMaxParty(-2), onPlus: () => store.adjustMaxParty(2))),
          ]),
        ])),
        const SizedBox(height: 14),
        SectionHeading('Custom Time Slots', trailing: TextButton.icon(onPressed: () => _editShift(context, store), icon: const Icon(Icons.add, size: 16), label: const Text('Add Slot'))),
        const SizedBox(height: 8),
        ...store.shifts.asMap().entries.map((entry) {
          final index = entry.key;
          final shift = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: SectionCard(child: Column(children: [
              Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(shift.name, style: const TextStyle(color: OxroDineoutTheme.navyMid, fontWeight: FontWeight.w800, fontSize: 12.5)),
                  Text(shift.timeLabel, style: const TextStyle(color: OxroDineoutTheme.muted, fontSize: 10.5)),
                ])),
                Switch.adaptive(value: shift.open, onChanged: (_) => store.toggleShift(shift), activeThumbColor: OxroDineoutTheme.blue),
              ]),
              const Divider(height: 15),
              Row(children: [
                Expanded(child: Text(shift.open ? '${shift.tables} tables • ~${shift.tables * 4} covers' : 'Slot paused on OXRO App', style: const TextStyle(color: OxroDineoutTheme.navyMid, fontSize: 10.5, fontWeight: FontWeight.w600))),
                IconButton(visualDensity: VisualDensity.compact, tooltip: 'Edit slot', onPressed: () => _editShift(context, store, shift: shift, index: index), icon: const Icon(Icons.edit_outlined, size: 17, color: OxroDineoutTheme.blue)),
                IconButton(visualDensity: VisualDensity.compact, tooltip: 'Remove slot', onPressed: store.shifts.length <= 1 ? null : () => _confirmDelete(context, 'Delete ${shift.name}?', () => store.deleteShift(shift)), icon: const Icon(Icons.delete_outline, size: 17, color: OxroDineoutTheme.red)),
                IconButton(visualDensity: VisualDensity.compact, tooltip: 'Reduce tables', onPressed: () => store.adjustShiftTables(shift, -1), icon: const Icon(Icons.remove_circle_outline, size: 18)),
                Text('${shift.tables}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
                IconButton(visualDensity: VisualDensity.compact, tooltip: 'Add tables', onPressed: () => store.adjustShiftTables(shift, 1), icon: const Icon(Icons.add_circle, size: 18, color: OxroDineoutTheme.blue)),
              ]),
            ])),
          );
        }),
      ]);

  Widget _buildOffers(BuildContext context, DineOutStore store) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SectionHeading('Custom Dine-Out Offers', trailing: TextButton.icon(onPressed: () => _editOffer(context, store), icon: const Icon(Icons.add, size: 16), label: const Text('Add Offer'))),
          const SizedBox(height: 8),
          ...store.offers.asMap().entries.map((entry) {
            final index = entry.key;
            final offer = entry.value;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(color: const Color(0xFFF8FAFC), border: Border.all(color: OxroDineoutTheme.border), borderRadius: BorderRadius.circular(12)),
              child: Column(children: [
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(offer.title, style: const TextStyle(color: OxroDineoutTheme.navyMid, fontWeight: FontWeight.w800, fontSize: 12)),
                    const SizedBox(height: 3),
                    Text('${offer.hours} • ${offer.minBill}', style: const TextStyle(color: OxroDineoutTheme.muted, fontSize: 10.5)),
                  ])),
                  Switch.adaptive(value: offer.active, onChanged: (_) => store.toggleOffer(offer), activeThumbColor: OxroDineoutTheme.blue),
                ]),
                Row(children: [
                  const Spacer(),
                  TextButton.icon(onPressed: () => _editOffer(context, store, offer: offer, index: index), icon: const Icon(Icons.edit_outlined, size: 15), label: const Text('Edit')),
                  TextButton.icon(onPressed: store.offers.length <= 1 ? null : () => _confirmDelete(context, 'Delete ${offer.title}?', () => store.deleteOffer(offer)), icon: const Icon(Icons.delete_outline, size: 15, color: OxroDineoutTheme.red), label: const Text('Delete', style: TextStyle(color: OxroDineoutTheme.red))),
                ]),
              ]),
            );
          }),
          const Divider(height: 18),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Allow App Pre-Ordering', style: TextStyle(color: OxroDineoutTheme.navyMid, fontSize: 12.5, fontWeight: FontWeight.w800)),
            subtitle: const Text('Guests can pick dishes while booking', style: TextStyle(fontSize: 10.5, color: OxroDineoutTheme.muted)),
            value: store.preOrderEnabled,
            onChanged: (_) => store.togglePreOrder(),
            activeThumbColor: OxroDineoutTheme.blue,
          ),
        ])),
        const SizedBox(height: 13),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: OxroDineoutTheme.paleBlue, border: Border.all(color: const Color(0xFFBFDBFE)), borderRadius: BorderRadius.circular(15)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [const Expanded(child: Text('CUSTOMER APP PREVIEW', style: TextStyle(color: OxroDineoutTheme.blue, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: .7))), const StatusPill('Live Card')]),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: OxroDineoutTheme.border)),
              child: Row(children: [
                ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.asset('assets/images/dineout/dineout_ambience_banner.jpg', width: 58, height: 58, fit: BoxFit.cover)),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Royal Kitchens • Dine-Out', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: OxroDineoutTheme.navyMid, fontSize: 12.5, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 3),
                  Text(_activeOfferPreview(store), style: const TextStyle(color: OxroDineoutTheme.blue, fontSize: 10.5, fontWeight: FontWeight.w800)),
                  Text('${store.confirmMode == 'instant' ? 'Instant Confirm' : 'Manual Review'} • ${store.preOrderEnabled ? 'Pre-order enabled' : 'Pre-order disabled'}', style: const TextStyle(color: OxroDineoutTheme.muted, fontSize: 9.5)),
                ])),
              ]),
            ),
          ]),
        ),
      ]);

  String _activeOfferPreview(DineOutStore store) {
    final offer = store.offers.where((item) => item.active).firstOrNull;
    if (offer == null) return 'Standard dining • No active offer';
    return '${offer.title} • ${offer.minBill}';
  }

  String _nextTableId(DineOutStore store) {
    var index = 1;
    final used = store.tables.map((table) => table.id.toUpperCase()).toSet();
    while (used.contains('T$index')) { index++; }
    return 'T$index';
  }

  Future<void> _editTable(BuildContext context, DineOutStore store, {DiningTable? table}) async {
    final index = table == null ? null : store.tables.indexOf(table);
    final result = await showDialog<_TableEditResult>(
      context: context,
      builder: (_) => _TableEditDialog(
        isNew: table == null,
        initialId: table?.id ?? _nextTableId(store),
        initialSeats: table?.seats ?? 4,
        initialZone: table?.zone ?? 'Main Hall',
        zones: store.tables.map((item) => item.zone).toSet().toList(),
      ),
    );
    if (result == null || !context.mounted) return;
    final ok = store.addOrUpdateTable(index: index, id: result.id, seats: result.seats, zone: result.zone);
    showAppMessage(context, ok ? (table == null ? 'Dining table added' : 'Dining table updated') : 'Table ID already exists or table cannot be renamed while occupied.');
  }

  Future<void> _editShift(BuildContext context, DineOutStore store, {DiningShift? shift, int? index}) async {
    final result = await showDialog<_ShiftEditResult>(
      context: context,
      builder: (_) => _ShiftEditDialog(
        isNew: shift == null,
        canDelete: shift != null && store.shifts.length > 1,
        initialName: shift?.name ?? '',
        initialStart: shift?.start ?? '15:30',
        initialEnd: shift?.end ?? '18:00',
        initialTables: shift?.tables ?? 8,
      ),
    );
    if (result == null || !context.mounted) return;
    if (result.action == 'delete' && shift != null) {
      store.deleteShift(shift);
      showAppMessage(context, 'Dining slot removed');
      return;
    }
    if (result.name.trim().isEmpty || !_validTime(result.start) || !_validTime(result.end) || result.start == result.end) {
      showAppMessage(context, 'Enter a slot name and valid start/end times.');
      return;
    }
    store.addOrUpdateShift(index: index, name: result.name, start: result.start, end: result.end, tablesAllocated: result.tables);
    showAppMessage(context, shift == null ? 'Dining slot added' : 'Dining slot updated');
  }

  Future<void> _editOffer(BuildContext context, DineOutStore store, {DiningOffer? offer, int? index}) async {
    final result = await showDialog<_OfferEditResult>(
      context: context,
      builder: (_) => _OfferEditDialog(
        isNew: offer == null,
        canDelete: offer != null && store.offers.length > 1,
        initialTitle: offer?.title ?? 'Flat 10% Off on Bill',
        initialMinBill: offer?.minBill ?? 'Min ₹500',
        initialHours: offer?.hours ?? 'All Dining Hours',
      ),
    );
    if (result == null || !context.mounted) return;
    if (result.action == 'delete' && offer != null) {
      store.deleteOffer(offer);
      showAppMessage(context, 'Offer removed');
      return;
    }
    if (result.title.trim().isEmpty) {
      showAppMessage(context, 'Enter an offer title.');
      return;
    }
    store.addOrUpdateOffer(index: index, title: result.title, hours: result.hours, minBill: result.minBill);
    showAppMessage(context, offer == null ? 'Offer added' : 'Offer updated');
  }

  Future<void> _confirmDelete(BuildContext context, String title, VoidCallback onConfirm) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: const Text('This change will be included when you save the dining setup.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    ) ?? false;
    if (yes) onConfirm();
  }

  bool _validTime(String value) => RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(value);
}

class _SetupLiveStrip extends StatelessWidget {
  const _SetupLiveStrip({required this.store});
  final DineOutStore store;
  @override
  Widget build(BuildContext context) {
    final active = store.tables.where((table) => table.active).toList();
    final seats = active.fold<int>(0, (sum, table) => sum + table.seats);
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(color: OxroDineoutTheme.navy.withValues(alpha: .58), border: Border.all(color: const Color(0xFF60A5FA).withValues(alpha: .25)), borderRadius: BorderRadius.circular(13)),
      child: Row(children: [
        ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.asset('assets/images/dineout/dineout_ambience_banner.jpg', width: 48, height: 46, fit: BoxFit.cover)),
        const SizedBox(width: 9),
        Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Floor & Rules Live', style: TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w900)),
          Text('${active.length} tables • $seats seats • ${store.masterLive ? 'Bookings Live' : 'Bookings Paused'}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFFBFDBFE), fontSize: 9.7, fontWeight: FontWeight.w600)),
        ])),
        InkWell(
          onTap: store.toggleMasterLive,
          borderRadius: BorderRadius.circular(30),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: store.masterLive ? const Color(0x3334D399) : const Color(0x33F59E0B), border: Border.all(color: store.masterLive ? const Color(0xFF34D399) : const Color(0xFFFBBF24)), borderRadius: BorderRadius.circular(30)),
            child: Text(store.masterLive ? 'Live' : 'Paused', style: TextStyle(color: store.masterLive ? const Color(0xFFD1FAE5) : const Color(0xFFFEF3C7), fontSize: 10.5, fontWeight: FontWeight.w900)),
          ),
        ),
      ]),
    );
  }
}

class _SetupTab extends StatelessWidget {
  const _SetupTab({required this.label, required this.value, required this.selected, required this.onTap});
  final String label, value, selected;
  final ValueChanged<String> onTap;
  @override
  Widget build(BuildContext context) {
    final active = value == selected;
    return Expanded(child: InkWell(onTap: () => onTap(value), borderRadius: BorderRadius.circular(25), child: AnimatedContainer(duration: const Duration(milliseconds: 150), padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 2), decoration: BoxDecoration(color: active ? Colors.white : Colors.transparent, borderRadius: BorderRadius.circular(25)), child: Text(label, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: active ? OxroDineoutTheme.navy : const Color(0xFFE0F2FE), fontSize: 10.5, fontWeight: FontWeight.w900)))));
  }
}

class _PolicyModeButton extends StatelessWidget {
  const _PolicyModeButton({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Expanded(child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(8), child: AnimatedContainer(duration: const Duration(milliseconds: 140), padding: const EdgeInsets.symmetric(vertical: 9), decoration: BoxDecoration(gradient: selected ? OxroDineoutTheme.ctaGradient : null, color: selected ? null : Colors.transparent, borderRadius: BorderRadius.circular(8)), child: Text(label, textAlign: TextAlign.center, style: TextStyle(color: selected ? Colors.white : OxroDineoutTheme.navyMid, fontSize: 10.5, fontWeight: FontWeight.w800)))));
}

class _NumberStepper extends StatelessWidget {
  const _NumberStepper({required this.title, required this.value, required this.onMinus, required this.onPlus});
  final String title, value;
  final VoidCallback onMinus, onPlus;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(color: const Color(0xFFF6F8FC), border: Border.all(color: OxroDineoutTheme.border.withValues(alpha: .7)), borderRadius: BorderRadius.circular(10)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(color: OxroDineoutTheme.muted, fontSize: 10, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Row(children: [
            _RoundStepButton(icon: Icons.remove, onTap: onMinus),
            Expanded(child: Text(value, textAlign: TextAlign.center, style: const TextStyle(color: OxroDineoutTheme.navyMid, fontSize: 13, fontWeight: FontWeight.w900))),
            _RoundStepButton(icon: Icons.add, onTap: onPlus, primary: true),
          ]),
        ]),
      );
}

class _RoundStepButton extends StatelessWidget {
  const _RoundStepButton({required this.icon, required this.onTap, this.primary = false});
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;
  @override
  Widget build(BuildContext context) => InkWell(onTap: onTap, borderRadius: BorderRadius.circular(30), child: Container(width: 27, height: 27, decoration: BoxDecoration(color: primary ? OxroDineoutTheme.blue : Colors.white, shape: BoxShape.circle, border: Border.all(color: primary ? OxroDineoutTheme.blue : OxroDineoutTheme.border)), child: Icon(icon, color: primary ? Colors.white : OxroDineoutTheme.navyMid, size: 16)));
}

class _TableEditResult {
  const _TableEditResult({required this.id, required this.seats, required this.zone});
  final String id;
  final int seats;
  final String zone;
}

class _TableEditDialog extends StatefulWidget {
  const _TableEditDialog({required this.isNew, required this.initialId, required this.initialSeats, required this.initialZone, required this.zones});
  final bool isNew;
  final String initialId;
  final int initialSeats;
  final String initialZone;
  final List<String> zones;
  @override
  State<_TableEditDialog> createState() => _TableEditDialogState();
}

class _TableEditDialogState extends State<_TableEditDialog> {
  late final TextEditingController _id;
  late final TextEditingController _customZone;
  late int _seats;
  late String _zone;
  bool _useCustom = false;

  @override
  void initState() {
    super.initState();
    _id = TextEditingController(text: widget.initialId);
    _customZone = TextEditingController();
    _seats = widget.initialSeats;
    const standard = ['Main Hall', 'Window Booth', 'Family Lounge'];
    _useCustom = !standard.contains(widget.initialZone);
    _zone = _useCustom ? '__custom__' : widget.initialZone;
    if (_useCustom) _customZone.text = widget.initialZone;
  }

  @override
  void dispose() {
    _id.dispose();
    _customZone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final zones = <String>{'Main Hall', 'Window Booth', 'Family Lounge', ...widget.zones}.toList();
    if (!zones.contains(widget.initialZone) && widget.initialZone.isNotEmpty) zones.add(widget.initialZone);
    return AlertDialog(
      title: Text(widget.isNew ? 'Add Dining Table' : 'Edit ${widget.initialId}'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: _id, textCapitalization: TextCapitalization.characters, decoration: const InputDecoration(labelText: 'Table Code', hintText: 'e.g. T13')),
        const SizedBox(height: 10),
        DropdownButtonFormField<int>(initialValue: _seats, decoration: const InputDecoration(labelText: 'Seats'), items: const [2, 4, 6, 8].map((value) => DropdownMenuItem(value: value, child: Text('$value Seats'))).toList(), onChanged: (value) => setState(() => _seats = value ?? 4)),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          initialValue: _zone,
          decoration: const InputDecoration(labelText: 'Zone'),
          items: [
            ...zones.map((zone) => DropdownMenuItem(value: zone, child: Text(zone))),
            const DropdownMenuItem(value: '__custom__', child: Text('Custom…')),
          ],
          onChanged: (value) => setState(() => _zone = value ?? 'Main Hall'),
        ),
        if (_zone == '__custom__') ...[
          const SizedBox(height: 10),
          TextField(controller: _customZone, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Custom Zone Name', hintText: 'e.g. Rooftop, AC Cabin, Garden')),
        ],
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () {
          final zone = _zone == '__custom__' ? _customZone.text.trim() : _zone;
          if (_id.text.trim().isEmpty || zone.isEmpty) return;
          Navigator.pop(context, _TableEditResult(id: _id.text, seats: _seats, zone: zone));
        }, child: const Text('Save Table')),
      ],
    );
  }
}

class _ShiftEditResult {
  const _ShiftEditResult({required this.action, required this.name, required this.start, required this.end, required this.tables});
  final String action;
  final String name;
  final String start;
  final String end;
  final int tables;
}

class _ShiftEditDialog extends StatefulWidget {
  const _ShiftEditDialog({required this.isNew, required this.canDelete, required this.initialName, required this.initialStart, required this.initialEnd, required this.initialTables});
  final bool isNew;
  final bool canDelete;
  final String initialName;
  final String initialStart;
  final String initialEnd;
  final int initialTables;
  @override
  State<_ShiftEditDialog> createState() => _ShiftEditDialogState();
}

class _ShiftEditDialogState extends State<_ShiftEditDialog> {
  late final TextEditingController _name;
  late final TextEditingController _start;
  late final TextEditingController _end;
  late int _tables;
  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initialName);
    _start = TextEditingController(text: widget.initialStart);
    _end = TextEditingController(text: widget.initialEnd);
    _tables = widget.initialTables;
  }
  @override
  void dispose() { _name.dispose(); _start.dispose(); _end.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.isNew ? 'Add Custom Slot' : 'Edit Custom Slot'),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: _name, decoration: const InputDecoration(labelText: 'Slot Name', hintText: 'e.g. Weekend Brunch')),
          const SizedBox(height: 9),
          Row(children: [Expanded(child: TextField(controller: _start, keyboardType: TextInputType.datetime, decoration: const InputDecoration(labelText: 'Start (HH:mm)'))), const SizedBox(width: 9), Expanded(child: TextField(controller: _end, keyboardType: TextInputType.datetime, decoration: const InputDecoration(labelText: 'End (HH:mm)')))]),
          const SizedBox(height: 9),
          DropdownButtonFormField<int>(initialValue: _tables, decoration: const InputDecoration(labelText: 'Tables Allocated'), items: const [4, 6, 8, 10, 12].map((v) => DropdownMenuItem(value: v, child: Text('$v Tables (~${v * 4} covers)'))).toList(), onChanged: (v) => setState(() => _tables = v ?? 8)),
        ])),
        actions: [
          if (widget.canDelete) TextButton(onPressed: () => Navigator.pop(context, _ShiftEditResult(action: 'delete', name: _name.text, start: _start.text, end: _end.text, tables: _tables)), child: const Text('Delete', style: TextStyle(color: OxroDineoutTheme.red))),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, _ShiftEditResult(action: 'save', name: _name.text, start: _start.text, end: _end.text, tables: _tables)), child: Text(widget.isNew ? 'Add Slot' : 'Update Slot')),
        ],
      );
}

class _OfferEditResult {
  const _OfferEditResult({required this.action, required this.title, required this.hours, required this.minBill});
  final String action;
  final String title;
  final String hours;
  final String minBill;
}

class _OfferEditDialog extends StatefulWidget {
  const _OfferEditDialog({required this.isNew, required this.canDelete, required this.initialTitle, required this.initialMinBill, required this.initialHours});
  final bool isNew;
  final bool canDelete;
  final String initialTitle;
  final String initialMinBill;
  final String initialHours;
  @override
  State<_OfferEditDialog> createState() => _OfferEditDialogState();
}

class _OfferEditDialogState extends State<_OfferEditDialog> {
  late final TextEditingController _title;
  late final TextEditingController _minBill;
  late String _hours;
  @override
  void initState() { super.initState(); _title = TextEditingController(text: widget.initialTitle); _minBill = TextEditingController(text: widget.initialMinBill); _hours = widget.initialHours; }
  @override
  void dispose() { _title.dispose(); _minBill.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.isNew ? 'Add Custom Offer' : 'Edit Custom Offer'),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: _title, decoration: const InputDecoration(labelText: 'Offer Title', hintText: 'e.g. Flat 20% Off on Bill')),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(initialValue: _hours, decoration: const InputDecoration(labelText: 'Valid Hours'), items: const ['All Dining Hours', 'Off-Peak (3–7 PM)', 'Lunch Only', 'Dinner Peak'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), onChanged: (v) => setState(() => _hours = v ?? _hours)),
          const SizedBox(height: 10),
          TextField(controller: _minBill, decoration: const InputDecoration(labelText: 'Minimum Bill', hintText: 'e.g. Min ₹500')),
        ])),
        actions: [
          if (widget.canDelete) TextButton(onPressed: () => Navigator.pop(context, _OfferEditResult(action: 'delete', title: _title.text, hours: _hours, minBill: _minBill.text)), child: const Text('Delete', style: TextStyle(color: OxroDineoutTheme.red))),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, _OfferEditResult(action: 'save', title: _title.text, hours: _hours, minBill: _minBill.text)), child: Text(widget.isNew ? 'Add Offer' : 'Update Offer')),
        ],
      );
}
