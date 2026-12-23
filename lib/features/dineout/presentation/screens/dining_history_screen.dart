import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/dineout_models.dart';
import '../../state/dineout_store.dart';
import '../../theme/oxro_dineout_theme.dart';
import '../../widgets/dineout_widgets.dart';
import 'package:restaurant_partner/app/router/oxro_page_route.dart';
import 'tax_invoice_screen.dart';

class DiningHistoryScreen extends StatefulWidget {
  const DiningHistoryScreen({super.key});
  @override
  State<DiningHistoryScreen> createState() => _DiningHistoryScreenState();
}

class _DiningHistoryScreenState extends State<DiningHistoryScreen> {
  String status = 'all';
  String date = 'all';
  String query = '';

  @override
  Widget build(BuildContext context) => Consumer<DineOutStore>(builder: (context, store, _) {
    final filtered = store.history.where((entry) {
      final matchStatus = status == 'all' || (status == 'completed' ? entry.completed : !entry.completed);
      final matchDate = date == 'all' || (date == 'week' ? const {'today', 'yesterday', 'week'}.contains(entry.dateGroup) : entry.dateGroup == date);
      final text = '${entry.guestName} ${entry.tableId} ${entry.id} ${entry.paymentMode}'.toLowerCase();
      return matchStatus && matchDate && text.contains(query.toLowerCase());
    }).toList();
    final settledTotal = store.history.where((e) => e.completed).fold<int>(0, (s, e) => s + e.summary.grandTotal);
    return PartnerScaffold(
      title: 'Dining History', subtitle: 'Completed and cancelled table visits', selectedTab: 1,
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
        SectionCard(child: Row(children: [Expanded(child: _HistoryMetric('Settled bills', inr(settledTotal))), const SizedBox(width: 12), Expanded(child: _HistoryMetric('Guests served', '${store.history.where((e) => e.completed).fold<int>(0, (s, e) => s + e.guests)}')), const SizedBox(width: 12), Expanded(child: _HistoryMetric('Records', '${store.history.length}'))])),
        const SizedBox(height: 14),
        Row(children: [
          _StatusFilter(label: 'All (${store.history.length})', value: 'all', selected: status, onTap: (v) => setState(() => status = v)),
          const SizedBox(width: 7), _StatusFilter(label: 'Settled (${store.history.where((e) => e.completed).length})', value: 'completed', selected: status, onTap: (v) => setState(() => status = v)),
          const SizedBox(width: 7), _StatusFilter(label: 'Cancelled (${store.history.where((e) => !e.completed).length})', value: 'cancelled', selected: status, onTap: (v) => setState(() => status = v)),
        ]),
        const SizedBox(height: 10),
        TextField(decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: 'Search guest, table or bill ID', suffixIcon: query.isEmpty ? null : IconButton(onPressed: () => setState(() => query = ''), icon: const Icon(Icons.close))), onChanged: (v) => setState(() => query = v)),
        const SizedBox(height: 10),
        SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [
          _DateFilter(label: 'All Dates', value: 'all', selected: date, onTap: (v) => setState(() => date = v)),
          const SizedBox(width: 7), _DateFilter(label: 'Today', value: 'today', selected: date, onTap: (v) => setState(() => date = v)),
          const SizedBox(width: 7), _DateFilter(label: 'Yesterday', value: 'yesterday', selected: date, onTap: (v) => setState(() => date = v)),
          const SizedBox(width: 7), _DateFilter(label: 'This Week', value: 'week', selected: date, onTap: (v) => setState(() => date = v)),
        ])),
        const SizedBox(height: 12),
        if (filtered.isEmpty) const SectionCard(child: Column(children: [Icon(Icons.search_off, size: 34, color: OxroDineoutTheme.muted), SizedBox(height: 7), Text('No dining records found', style: TextStyle(fontWeight: FontWeight.w800)), Text('Try changing your search or filters.', style: TextStyle(color: OxroDineoutTheme.muted, fontSize: 12))])),
        ...filtered.map((entry) => _HistoryCard(entry: entry, onReceipt: () => _showReceipt(context, store, entry))),
      ]),
    );
  });

  void _showReceipt(BuildContext context, DineOutStore store, HistoryEntry entry) {
    showModalBottomSheet<void>(context: context, isScrollControlled: true, backgroundColor: Colors.white, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))), builder: (sheetContext) => SafeArea(child: Padding(padding: const EdgeInsets.all(20), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(entry.id, style: const TextStyle(color: OxroDineoutTheme.blue, fontSize: 11, fontWeight: FontWeight.w800)), Text(entry.guestName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: OxroDineoutTheme.navyMid)), Text('Table ${entry.tableId} \u2022 ${entry.guests} guests \u2022 ${entry.dateLabel}', style: const TextStyle(fontSize: 11, color: OxroDineoutTheme.muted))])), IconButton(onPressed: () => Navigator.pop(sheetContext), icon: const Icon(Icons.close))]),
      const Divider(height: 22),
      if (entry.items.isNotEmpty) ...entry.items.map((i) => Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Row(children: [Expanded(child: Text('${i.qty}x ${i.name}', style: const TextStyle(fontSize: 12))), Text(inr(i.total), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12))]))),
      const Divider(), _SummaryLine('Payment mode', entry.paymentMode), _SummaryLine('Grand total', inr(entry.summary.grandTotal), bold: true),
      const SizedBox(height: 15),
      if (entry.completed) PrimaryAction(label: 'Open Tax Invoice', icon: Icons.receipt_long, onPressed: () { Navigator.pop(sheetContext); pushScreen(context, TaxInvoiceScreen(data: store.invoiceForHistory(entry))); })
      else const StatusPill('Cancelled \u2022 No invoice available', kind: 'red'),
      const SizedBox(height: 8),
    ]))));
  }
}

class _HistoryMetric extends StatelessWidget {
  const _HistoryMetric(this.title, this.value);
  final String title; final String value;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: OxroDineoutTheme.muted, fontSize: 10.5, fontWeight: FontWeight.w700)), const SizedBox(height: 6), FittedBox(child: Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: OxroDineoutTheme.navyMid)))]);
}

class _StatusFilter extends StatelessWidget {
  const _StatusFilter({required this.label, required this.value, required this.selected, required this.onTap});
  final String label, value, selected; final ValueChanged<String> onTap;
  @override
  Widget build(BuildContext context) { final active = value == selected; return Expanded(child: InkWell(onTap: () => onTap(value), borderRadius: BorderRadius.circular(24), child: Container(padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 2), decoration: BoxDecoration(color: active ? OxroDineoutTheme.blue : Colors.white, border: Border.all(color: active ? OxroDineoutTheme.blue : OxroDineoutTheme.border), borderRadius: BorderRadius.circular(24)), child: Text(label, textAlign: TextAlign.center, style: TextStyle(color: active ? Colors.white : OxroDineoutTheme.muted, fontSize: 10.5, fontWeight: FontWeight.w800))))); }
}

class _DateFilter extends StatelessWidget {
  const _DateFilter({required this.label, required this.value, required this.selected, required this.onTap});
  final String label, value, selected; final ValueChanged<String> onTap;
  @override
  Widget build(BuildContext context) { final active = value == selected; return ChoiceChip(label: Text(label), selected: active, onSelected: (_) => onTap(value), selectedColor: OxroDineoutTheme.paleBlue, labelStyle: TextStyle(color: active ? OxroDineoutTheme.blue : OxroDineoutTheme.navyMid, fontWeight: FontWeight.w700, fontSize: 11), side: BorderSide(color: active ? OxroDineoutTheme.blue : OxroDineoutTheme.border)); }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.entry, required this.onReceipt});
  final HistoryEntry entry; final VoidCallback onReceipt;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 10), child: SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [Container(width: 42, height: 42, alignment: Alignment.center, decoration: BoxDecoration(color: OxroDineoutTheme.paleBlue, borderRadius: BorderRadius.circular(12)), child: Text(entry.tableId, style: const TextStyle(color: OxroDineoutTheme.blue, fontWeight: FontWeight.w900))), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(entry.guestName, style: const TextStyle(color: OxroDineoutTheme.navyMid, fontWeight: FontWeight.w800)), Text('Table ${entry.tableId} \u2022 ${entry.guests} Guests', style: const TextStyle(color: OxroDineoutTheme.muted, fontSize: 11)), Text(entry.dateLabel, style: const TextStyle(color: OxroDineoutTheme.muted, fontSize: 10.5))])), Text(inr(entry.summary.grandTotal), style: const TextStyle(color: OxroDineoutTheme.navyMid, fontWeight: FontWeight.w900, fontSize: 15))]),
    const SizedBox(height: 10), Row(children: [StatusPill(entry.completed ? 'Settled' : 'Cancelled', kind: entry.completed ? 'green' : 'red'), const SizedBox(width: 7), Expanded(child: Text(entry.paymentMode, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: OxroDineoutTheme.muted, fontSize: 10.5))), if (entry.completed) TextButton.icon(onPressed: onReceipt, icon: const Icon(Icons.receipt_long, size: 16), label: const Text('View Receipt'))]),
  ])));
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine(this.label, this.value, {this.bold = false});
  final String label, value; final bool bold;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(children: [Expanded(child: Text(label, style: TextStyle(color: bold ? OxroDineoutTheme.navyMid : OxroDineoutTheme.muted, fontWeight: bold ? FontWeight.w900 : FontWeight.w500))), Text(value, style: TextStyle(color: OxroDineoutTheme.navyMid, fontWeight: bold ? FontWeight.w900 : FontWeight.w700))]));
}

