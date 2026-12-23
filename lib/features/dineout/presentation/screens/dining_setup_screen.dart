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
  String activeTab = 'tables';

  @override
  Widget build(BuildContext context) => Consumer<DineOutStore>(builder: (context, store, _) => PartnerScaffold(
    title: 'Manage Dining Setup', subtitle: 'Tables \u2022 Slots \u2022 Offers', selectedTab: 2,
    actions: [IconButton(onPressed: () => _addTable(context, store), icon: const Icon(Icons.add_box_outlined, color: Colors.white), tooltip: 'Add table')],
    body: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 28), children: [
      SectionCard(child: Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Dine-Out Availability', style: TextStyle(fontWeight: FontWeight.w900, color: OxroDineoutTheme.navyMid)), const SizedBox(height: 3), Text(store.masterLive ? 'Bookings are live on the OXRO App' : 'Bookings are paused temporarily', style: const TextStyle(fontSize: 11, color: OxroDineoutTheme.muted))])), StatusPill(store.masterLive ? 'Live' : 'Paused', kind: store.masterLive ? 'green' : 'amber'), Switch.adaptive(value: store.masterLive, onChanged: (_) => store.toggleMasterLive(), activeThumbColor: OxroDineoutTheme.blue)])),
      const SizedBox(height: 13),
      Container(padding: const EdgeInsets.all(4), decoration: BoxDecoration(color: OxroDineoutTheme.navy, borderRadius: BorderRadius.circular(30)), child: Row(children: [
        _SetupTab(label: 'Floor & Tables', value: 'tables', selected: activeTab, onTap: (v) => setState(() => activeTab = v)),
        _SetupTab(label: 'Slots & Rules', value: 'slots', selected: activeTab, onTap: (v) => setState(() => activeTab = v)),
        _SetupTab(label: 'Offers & Pay', value: 'offers', selected: activeTab, onTap: (v) => setState(() => activeTab = v)),
      ])),
      const SizedBox(height: 13),
      if (activeTab == 'tables') _buildTables(context, store),
      if (activeTab == 'slots') _buildSlots(context, store),
      if (activeTab == 'offers') _buildOffers(context, store),
      const SizedBox(height: 18),
      PrimaryAction(label: 'Save & Sync to OXRO App', icon: Icons.check_circle, onPressed: () => showAppMessage(context, 'Dining setup saved in this demo. Backend sync is not connected.')),
    ]),
  ));

  Widget _buildTables(BuildContext context, DineOutStore store) {
    final zones = ['All', ...{...store.tables.map((t) => t.zone)}];
    final visible = store.zoneFilter == 'All' ? store.tables : store.tables.where((t) => t.zone == store.zoneFilter).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SectionHeading('Dining Tables', trailing: Text('${store.tables.length} tables \u2022 ${store.tables.fold<int>(0, (s, t) => s + t.seats)} seats', style: const TextStyle(color: OxroDineoutTheme.muted, fontSize: 10.5))),
      const SizedBox(height: 8),
      SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: zones.map((z) => Padding(padding: const EdgeInsets.only(right: 6), child: ChoiceChip(label: Text(z == 'Window Booth' ? 'Window' : z == 'Family Lounge' ? 'Family' : z), selected: store.zoneFilter == z, onSelected: (_) { store.zoneFilter = z;  }, selectedColor: OxroDineoutTheme.paleBlue, labelStyle: TextStyle(color: store.zoneFilter == z ? OxroDineoutTheme.blue : OxroDineoutTheme.navyMid, fontWeight: FontWeight.w700, fontSize: 10.5), side: BorderSide(color: store.zoneFilter == z ? OxroDineoutTheme.blue : OxroDineoutTheme.border)))).toList())),
      const SizedBox(height: 9),
      if (visible.isEmpty) const SectionCard(child: Text('No tables in this zone.', style: TextStyle(color: OxroDineoutTheme.muted))),
      ...visible.map((table) => Padding(padding: const EdgeInsets.only(bottom: 9), child: SectionCard(child: Column(children: [
        Row(children: [Container(width: 45, height: 42, alignment: Alignment.center, decoration: BoxDecoration(gradient: const LinearGradient(colors: [OxroDineoutTheme.navy, OxroDineoutTheme.blue]), borderRadius: BorderRadius.circular(11)), child: Text(table.id, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900))), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(table.zone, style: const TextStyle(color: OxroDineoutTheme.navyMid, fontWeight: FontWeight.w800, fontSize: 12)), Text('${table.seats} seats \u2022 ${table.active ? 'App bookable' : 'Currently on hold'}', style: const TextStyle(color: OxroDineoutTheme.muted, fontSize: 10.5))])), StatusPill(table.active ? 'Available' : 'Unavailable', kind: table.active ? 'green' : 'amber')]),
        const Divider(height: 18),
        Row(children: [Expanded(child: OutlinedButton.icon(onPressed: () => _addTable(context, store, table: table), icon: const Icon(Icons.edit, size: 15), label: const Text('Edit'))), const SizedBox(width: 8), Expanded(child: FilledButton.tonal(onPressed: () => store.toggleTableActive(table), child: Text(table.active ? 'Set Unavailable' : 'Set Available'))), IconButton(onPressed: (table.status == 'seated' || store.bookings.any((b) => b.tableId == table.id)) ? null : () async { final yes = await _confirm(context, 'Remove ${table.id}?'); if (yes) store.deleteTable(table); }, icon: const Icon(Icons.delete_outline, color: OxroDineoutTheme.red), tooltip: 'Remove table')]),
      ])))),
      const SizedBox(height: 8),
      OutlinedButton.icon(onPressed: () => _addTable(context, store), icon: const Icon(Icons.add), label: const Text('Add Dining Table')),
    ]);
  }

  Widget _buildSlots(BuildContext context, DineOutStore store) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const SectionHeading('Time Slots & Booking Rules'), const SizedBox(height: 9),
    SectionCard(child: Column(children: [
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Confirmation Mode', style: TextStyle(color: OxroDineoutTheme.navyMid, fontWeight: FontWeight.w800, fontSize: 12)),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: ChoiceChip(label: const Center(child: Text('Instant Confirm')), selected: store.confirmMode == 'instant', onSelected: (_) => store.setConfirmMode('instant'))),
          const SizedBox(width: 8),
          Expanded(child: ChoiceChip(label: const Center(child: Text('Manual Review')), selected: store.confirmMode == 'manual', onSelected: (_) => store.setConfirmMode('manual'))),
        ]),
      ]),
      const Divider(height: 22),
      _StepperRow(title: 'Booking Hold Time', value: '${store.holdTime}m', onMinus: () => store.adjustHoldTime(-5), onPlus: () => store.adjustHoldTime(5)),
      const SizedBox(height: 12), _StepperRow(title: 'Maximum Party Size', value: '${store.maxParty}P', onMinus: () => store.adjustMaxParty(-2), onPlus: () => store.adjustMaxParty(2)),
      const Divider(height: 22),
      SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Walk-in Table Buffer', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)), subtitle: const Text('Keep a few tables flexible for walk-in guests', style: TextStyle(fontSize: 10.5)), value: store.walkInBuffer, activeThumbColor: OxroDineoutTheme.blue, onChanged: (_) => store.toggleWalkInBuffer()),
      SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Pre-Order Enabled', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)), subtitle: const Text('Allow guests to select dishes before arrival', style: TextStyle(fontSize: 10.5)), value: store.preOrderEnabled, activeThumbColor: OxroDineoutTheme.blue, onChanged: (_) => store.togglePreOrder()),
    ])),
    const SizedBox(height: 13), SectionHeading('Dining Shifts', trailing: TextButton.icon(onPressed: () => _editShift(context, store), icon: const Icon(Icons.add, size: 16), label: const Text('Add Slot'))),
    const SizedBox(height: 8),
    ...store.shifts.asMap().entries.map((entry) { final index = entry.key; final shift = entry.value; return Padding(padding: const EdgeInsets.only(bottom: 9), child: SectionCard(child: Column(children: [Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(shift.name, style: const TextStyle(fontSize: 12.5, color: OxroDineoutTheme.navyMid, fontWeight: FontWeight.w800)), Text(shift.timeLabel, style: const TextStyle(fontSize: 10.5, color: OxroDineoutTheme.muted))])), Switch.adaptive(value: shift.open, onChanged: (_) => store.toggleShift(shift), activeThumbColor: OxroDineoutTheme.blue)]), const Divider(height: 16), Row(children: [Text(shift.open ? '${shift.tables} tables \u2022 ~${shift.tables * 4} covers' : 'Slot paused on OXRO App', style: const TextStyle(fontSize: 10.5, color: OxroDineoutTheme.muted)), const Spacer(), IconButton(visualDensity: VisualDensity.compact, onPressed: () => _adjustShift(context, store, shift, -1), icon: const Icon(Icons.remove_circle_outline, size: 19)), IconButton(visualDensity: VisualDensity.compact, onPressed: () => _adjustShift(context, store, shift, 1), icon: const Icon(Icons.add_circle_outline, size: 19)), TextButton(onPressed: () => _editShift(context, store, shift: shift, index: index), child: const Text('Edit')), IconButton(visualDensity: VisualDensity.compact, onPressed: () async { if (await _confirm(context, 'Delete ${shift.name}?')) store.deleteShift(shift); }, icon: const Icon(Icons.delete_outline, color: OxroDineoutTheme.red, size: 18))])]))); }),
  ]);

  Widget _buildOffers(BuildContext context, DineOutStore store) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const SectionHeading('Offers & Payment'), const SizedBox(height: 8),
    SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Active Offers', style: TextStyle(fontWeight: FontWeight.w800, color: OxroDineoutTheme.navyMid)), const SizedBox(height: 8),
      ...store.offers.asMap().entries.map((entry) {
        final index = entry.key;
        final offer = entry.value;
        return Column(children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(children: [
              Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(offer.title, style: const TextStyle(fontWeight: FontWeight.w800, color: OxroDineoutTheme.navyMid, fontSize: 12)),
                  Text('${offer.hours} \u2022 ${offer.minBill}', style: const TextStyle(color: OxroDineoutTheme.muted, fontSize: 10.5)),
                ])),
                Switch.adaptive(value: offer.active, onChanged: (_) => store.toggleOffer(offer), activeThumbColor: OxroDineoutTheme.blue),
              ]),
              Row(children: [
                Text(offer.active ? 'Live on OXRO App' : 'Paused', style: TextStyle(color: offer.active ? OxroDineoutTheme.green : OxroDineoutTheme.muted, fontSize: 10.5, fontWeight: FontWeight.w700)),
                const Spacer(),
                TextButton.icon(onPressed: () => _editOffer(context, store, offer: offer, index: index), icon: const Icon(Icons.edit, size: 14), label: const Text('Edit')),
              ]),
            ]),
          ),
          if (index != store.offers.length - 1) const Divider(height: 15),
        ]);
      }),
      const SizedBox(height: 8), OutlinedButton.icon(onPressed: () => _editOffer(context, store), icon: const Icon(Icons.add), label: const Text('Add Custom Offer')),
    ])),
    const SizedBox(height: 12),
    SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Customer App Preview', style: TextStyle(fontWeight: FontWeight.w800, color: OxroDineoutTheme.navyMid)), const SizedBox(height: 8), Text(store.offers.where((o) => o.active).firstOrNull?.title ?? 'Standard Table Booking \u2022 No Active Offer', style: const TextStyle(fontWeight: FontWeight.w800, color: OxroDineoutTheme.blue)), Text('${store.confirmMode == 'instant' ? 'Instant Confirm' : 'Partner Review'} \u2022 ${store.preOrderEnabled ? 'Pre-order enabled' : 'Order at table'}', style: const TextStyle(color: OxroDineoutTheme.muted, fontSize: 10.5))])),
  ]);

  Future<void> _addTable(BuildContext context, DineOutStore store, {DiningTable? table}) async {
    final result = await showDialog<_TableEditResult>(
      context: context,
      builder: (_) => _TableEditDialog(
        isNew: table == null,
        initialId: table?.id ?? 'T${store.tables.length + 1}',
        initialSeats: table?.seats ?? 4,
        initialZone: table?.zone ?? 'Main Hall',
      ),
    );
    if (result == null) return;
    final ok = store.addOrUpdateTable(index: table == null ? null : store.tables.indexOf(table), id: result.id, seats: result.seats, zone: result.zone);
    if (!ok && context.mounted) showAppMessage(context, 'Invalid table ID, seat count or duplicate ID.');
  }

  Future<void> _editShift(BuildContext context, DineOutStore store, {DiningShift? shift, int? index}) async {
    final result = await showDialog<_ShiftEditResult>(
      context: context,
      builder: (_) => _ShiftEditDialog(
        isNew: shift == null,
        initialName: shift?.name ?? 'New Dining Slot',
        initialStart: shift?.start ?? '18:00',
        initialEnd: shift?.end ?? '22:00',
      ),
    );
    if (result == null) return;
    if (_validTime(result.start) && _validTime(result.end) && result.start != result.end && result.name.trim().isNotEmpty) {
      store.addOrUpdateShift(index: index, name: result.name, start: result.start, end: result.end);
    } else if (context.mounted) {
      showAppMessage(context, 'Enter a slot name and valid, different start/end times.');
    }
  }

  Future<void> _editOffer(BuildContext context, DineOutStore store, {DiningOffer? offer, int? index}) async {
    final result = await showDialog<_OfferEditResult>(
      context: context,
      builder: (_) => _OfferEditDialog(
        isNew: offer == null,
        canDelete: offer != null && store.offers.length > 1,
        initialTitle: offer?.title ?? 'Flat 10% Off on Bill',
        initialMinBill: offer?.minBill ?? 'Min \u20B9500',
        initialHours: offer?.hours ?? 'All Dining Hours',
      ),
    );
    if (result == null) return;
    if (result.action == 'save') {
      if (result.title.trim().isNotEmpty) {
        store.addOrUpdateOffer(index: index, title: result.title, hours: result.hours, minBill: result.minBill);
      } else if (context.mounted) {
        showAppMessage(context, 'Enter an offer title.');
      }
    }
    if (result.action == 'delete' && offer != null) store.deleteOffer(offer);
  }

  void _adjustShift(BuildContext context, DineOutStore store, DiningShift shift, int delta) { store.adjustShiftTables(shift, delta); }
  bool _validTime(String v) => RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(v);
  Future<bool> _confirm(BuildContext context, String title) async => await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: Text(title), content: const Text('This cannot be undone.'), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete'))])) ?? false;
}

class _SetupTab extends StatelessWidget {
  const _SetupTab({required this.label, required this.value, required this.selected, required this.onTap});
  final String label, value, selected; final ValueChanged<String> onTap;
  @override
  Widget build(BuildContext context) { final active = value == selected; return Expanded(child: InkWell(onTap: () => onTap(value), borderRadius: BorderRadius.circular(25), child: Container(padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2), decoration: BoxDecoration(color: active ? Colors.white : Colors.transparent, borderRadius: BorderRadius.circular(25)), child: Text(label, textAlign: TextAlign.center, style: TextStyle(color: active ? OxroDineoutTheme.navy : const Color(0xFFE0F2FE), fontSize: 10.5, fontWeight: FontWeight.w800))))); }
}

class _StepperRow extends StatelessWidget {
  const _StepperRow({required this.title, required this.value, required this.onMinus, required this.onPlus});
  final String title, value; final VoidCallback onMinus, onPlus;
  @override
  Widget build(BuildContext context) => Row(children: [Expanded(child: Text(title, style: const TextStyle(fontSize: 12, color: OxroDineoutTheme.navyMid, fontWeight: FontWeight.w700))), IconButton(onPressed: onMinus, visualDensity: VisualDensity.compact, icon: const Icon(Icons.remove_circle_outline)), Text(value, style: const TextStyle(fontWeight: FontWeight.w900, color: OxroDineoutTheme.navyMid)), IconButton(onPressed: onPlus, visualDensity: VisualDensity.compact, icon: const Icon(Icons.add_circle, color: OxroDineoutTheme.blue))]);
}


class _TableEditResult {
  const _TableEditResult({required this.id, required this.seats, required this.zone});
  final String id;
  final int seats;
  final String zone;
}

class _TableEditDialog extends StatefulWidget {
  const _TableEditDialog({required this.isNew, required this.initialId, required this.initialSeats, required this.initialZone});
  final bool isNew;
  final String initialId;
  final int initialSeats;
  final String initialZone;

  @override
  State<_TableEditDialog> createState() => _TableEditDialogState();
}

class _TableEditDialogState extends State<_TableEditDialog> {
  late final TextEditingController _id;
  late final TextEditingController _seats;
  late String _zone;

  @override
  void initState() {
    super.initState();
    _id = TextEditingController(text: widget.initialId);
    _seats = TextEditingController(text: '${widget.initialSeats}');
    _zone = widget.initialZone;
  }

  @override
  void dispose() {
    _id.dispose();
    _seats.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.isNew ? 'Add Dining Table' : 'Edit ${widget.initialId}'),
    content: Column(mainAxisSize: MainAxisSize.min, children: [
      TextField(controller: _id, textCapitalization: TextCapitalization.characters, decoration: const InputDecoration(labelText: 'Table ID')),
      const SizedBox(height: 10),
      TextField(controller: _seats, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Seats')),
      const SizedBox(height: 10),
      DropdownButtonFormField<String>(initialValue: _zone, decoration: const InputDecoration(labelText: 'Zone'), items: ['Main Hall', 'Window Booth', 'Family Lounge', 'Outdoor'].map((z) => DropdownMenuItem(value: z, child: Text(z))).toList(), onChanged: (v) => setState(() => _zone = v ?? _zone)),
    ]),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      FilledButton(onPressed: () => Navigator.pop(context, _TableEditResult(id: _id.text, seats: int.tryParse(_seats.text) ?? 0, zone: _zone)), child: const Text('Save Table')),
    ],
  );
}

class _ShiftEditResult {
  const _ShiftEditResult({required this.name, required this.start, required this.end});
  final String name;
  final String start;
  final String end;
}

class _ShiftEditDialog extends StatefulWidget {
  const _ShiftEditDialog({required this.isNew, required this.initialName, required this.initialStart, required this.initialEnd});
  final bool isNew;
  final String initialName;
  final String initialStart;
  final String initialEnd;

  @override
  State<_ShiftEditDialog> createState() => _ShiftEditDialogState();
}

class _ShiftEditDialogState extends State<_ShiftEditDialog> {
  late final TextEditingController _name;
  late final TextEditingController _start;
  late final TextEditingController _end;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initialName);
    _start = TextEditingController(text: widget.initialStart);
    _end = TextEditingController(text: widget.initialEnd);
  }

  @override
  void dispose() {
    _name.dispose();
    _start.dispose();
    _end.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.isNew ? 'Add Dining Slot' : 'Edit Dining Slot'),
    content: Column(mainAxisSize: MainAxisSize.min, children: [
      TextField(controller: _name, decoration: const InputDecoration(labelText: 'Slot name')),
      const SizedBox(height: 9),
      TextField(controller: _start, decoration: const InputDecoration(labelText: 'Start time (HH:mm)')),
      const SizedBox(height: 9),
      TextField(controller: _end, decoration: const InputDecoration(labelText: 'End time (HH:mm)')),
    ]),
    actions: [
      if (!widget.isNew) TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      FilledButton(onPressed: () => Navigator.pop(context, _ShiftEditResult(name: _name.text, start: _start.text, end: _end.text)), child: const Text('Save')),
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
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.initialTitle);
    _minBill = TextEditingController(text: widget.initialMinBill);
    _hours = widget.initialHours;
  }

  @override
  void dispose() {
    _title.dispose();
    _minBill.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.isNew ? 'Add Custom Offer' : 'Edit Custom Offer'),
    content: Column(mainAxisSize: MainAxisSize.min, children: [
      TextField(controller: _title, decoration: const InputDecoration(labelText: 'Offer title')),
      const SizedBox(height: 10),
      DropdownButtonFormField<String>(initialValue: _hours, decoration: const InputDecoration(labelText: 'Applicable hours'), items: ['All Dining Hours', 'Off-Peak (3\u20137 PM)', 'Lunch Only', 'Dinner Peak'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), onChanged: (v) => setState(() => _hours = v ?? _hours)),
      const SizedBox(height: 10),
      TextField(controller: _minBill, decoration: const InputDecoration(labelText: 'Minimum bill')),
    ]),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      if (widget.canDelete) TextButton(onPressed: () => Navigator.pop(context, _OfferEditResult(action: 'delete', title: _title.text, hours: _hours, minBill: _minBill.text)), child: const Text('Delete', style: TextStyle(color: OxroDineoutTheme.red))),
      FilledButton(onPressed: () => Navigator.pop(context, _OfferEditResult(action: 'save', title: _title.text, hours: _hours, minBill: _minBill.text)), child: const Text('Save Offer')),
    ],
  );
}
