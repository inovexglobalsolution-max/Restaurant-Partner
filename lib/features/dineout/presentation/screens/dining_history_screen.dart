import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_partner/app/router/oxro_page_route.dart';

import '../../data/dineout_models.dart';
import '../../state/dineout_store.dart';
import '../../theme/oxro_dineout_theme.dart';
import '../../widgets/dineout_widgets.dart';
import 'dining_setup_screen.dart';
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
    final settledEntries = store.history.where((e) => e.completed).toList();
    final settledTotal = settledEntries.fold<int>(0, (sum, e) => sum + e.summary.grandTotal);
    final netPayout = settledEntries.fold<int>(0, (sum, e) => sum + e.summary.grandTotal - e.summary.platformFee - e.summary.feeGst);
    return PartnerScaffold(
      title: 'Dining History',
      subtitle: 'Royal Kitchens • Past Bookings & Bills',
      selectedTab: 3,
      actions: [
        IconButton(onPressed: () => pushScreen(context, const DiningSetupScreen()), tooltip: 'Dining setup', icon: const Icon(Icons.tune, color: Colors.white, size: 20)),
      ],
      headerBottomHeight: 102,
      headerBottom: Column(children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(color: OxroDineoutTheme.navy.withValues(alpha: .55), border: Border.all(color: const Color(0xFF60A5FA).withValues(alpha: .25)), borderRadius: BorderRadius.circular(13)),
          child: Row(children: [
            Expanded(child: _HistoryMetric('Settled Total', inr(settledTotal), light: true)),
            const SizedBox(width: 7),
            Expanded(child: _HistoryMetric('Net Payout', inr(netPayout), light: true, green: true)),
            const SizedBox(width: 7),
            Expanded(child: _HistoryMetric('Total Covers', '22 guests', light: true)),
          ]),
        ),
        const SizedBox(height: 9),
        Row(children: [
          _StatusFilter(label: 'All (${store.history.length})', value: 'all', selected: status, onTap: (v) => setState(() => status = v)),
          const SizedBox(width: 6),
          _StatusFilter(label: 'Settled (${settledEntries.length})', value: 'completed', selected: status, onTap: (v) => setState(() => status = v)),
          const SizedBox(width: 6),
          _StatusFilter(label: 'Cancelled (${store.history.length - settledEntries.length})', value: 'cancelled', selected: status, onTap: (v) => setState(() => status = v)),
        ]),
      ]),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 24), children: [
        TextField(
          onChanged: (value) => setState(() => query = value),
          decoration: InputDecoration(
            hintText: 'Search guest, table (T3) or #DO ID...',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: query.isEmpty ? null : IconButton(onPressed: () => setState(() => query = ''), icon: const Icon(Icons.close)),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: OxroDineoutTheme.border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: OxroDineoutTheme.border)),
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [
          _DateFilter(label: 'All Dates', value: 'all', selected: date, onTap: (v) => setState(() => date = v)),
          const SizedBox(width: 7), _DateFilter(label: 'Today', value: 'today', selected: date, onTap: (v) => setState(() => date = v)),
          const SizedBox(width: 7), _DateFilter(label: 'Yesterday', value: 'yesterday', selected: date, onTap: (v) => setState(() => date = v)),
          const SizedBox(width: 7), _DateFilter(label: 'This Week', value: 'week', selected: date, onTap: (v) => setState(() => date = v)),
        ])),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          const SectionCard(child: Column(children: [Icon(Icons.search_off, size: 34, color: OxroDineoutTheme.muted), SizedBox(height: 7), Text('No dining records found', style: TextStyle(fontWeight: FontWeight.w800)), Text('Try changing your search or filters.', style: TextStyle(color: OxroDineoutTheme.muted, fontSize: 12))])),
        ...filtered.map((entry) => _HistoryCard(entry: entry, onReceipt: () => _showReceipt(context, store, entry))),
      ]),
    );
  });

  void _showReceipt(BuildContext context, DineOutStore store, HistoryEntry entry) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (sheetContext) => SafeArea(child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(entry.id, style: const TextStyle(color: OxroDineoutTheme.blue, fontSize: 11, fontWeight: FontWeight.w800)), Text(entry.guestName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: OxroDineoutTheme.navyMid)), Text('Table ${entry.tableId} • ${entry.guests} guests • ${entry.dateLabel}', style: const TextStyle(fontSize: 11, color: OxroDineoutTheme.muted))])), IconButton(onPressed: () => Navigator.pop(sheetContext), icon: const Icon(Icons.close))]),
          const Divider(height: 22),
          if ((entry.itemsSummary ?? '').isNotEmpty) Container(width: double.infinity, padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: OxroDineoutTheme.background, borderRadius: BorderRadius.circular(10)), child: Text(entry.itemsSummary!, style: const TextStyle(color: OxroDineoutTheme.navyMid, fontSize: 11.5, height: 1.45))),
          const Divider(),
          _SummaryLine('Regular menu total', inr(entry.summary.regularTotal)),
          _SummaryLine('Menu & Dine-Out savings', '−${inr(entry.summary.totalSavings)}'),
          _SummaryLine('GST (5%)', inr(entry.summary.gst)),
          _SummaryLine('OXRO platform fee', inr(entry.summary.platformFee)),
          _SummaryLine('GST on platform fee', inr(entry.summary.feeGst)),
          _SummaryLine('Payment mode', entry.paymentMode),
          _SummaryLine('Guest Paid', inr(entry.summary.grandTotal), bold: true),
          _SummaryLine('Net Partner Payout', inr(entry.summary.grandTotal - entry.summary.platformFee - entry.summary.feeGst), bold: true),
          const SizedBox(height: 15),
          if (entry.completed) PrimaryAction(label: 'Open Tax Invoice', icon: Icons.receipt_long, onPressed: () { Navigator.pop(sheetContext); pushScreen(context, TaxInvoiceScreen(data: store.invoiceForHistory(entry))); })
          else const StatusPill('Cancelled • No invoice available', kind: 'red'),
          const SizedBox(height: 8),
        ]),
      )),
    );
  }
}

class _HistoryMetric extends StatelessWidget {
  const _HistoryMetric(this.title, this.value, {this.light = false, this.green = false});
  final String title, value; final bool light, green;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: light ? const Color(0xFFBFDBFE) : OxroDineoutTheme.muted, fontSize: 9.5, fontWeight: FontWeight.w700)),
    const SizedBox(height: 5),
    FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(value, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900, color: green ? const Color(0xFF6EE7B7) : Colors.white))),
  ]);
}

class _StatusFilter extends StatelessWidget {
  const _StatusFilter({required this.label, required this.value, required this.selected, required this.onTap});
  final String label, value, selected; final ValueChanged<String> onTap;
  @override
  Widget build(BuildContext context) { final active = value == selected; return Expanded(child: InkWell(onTap: () => onTap(value), borderRadius: BorderRadius.circular(24), child: Container(padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 1), decoration: BoxDecoration(gradient: active ? OxroDineoutTheme.ctaGradient : null, color: active ? null : Colors.white.withValues(alpha: .08), border: Border.all(color: active ? OxroDineoutTheme.blue : Colors.white24), borderRadius: BorderRadius.circular(24)), child: Text(label, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white, fontSize: 9.8, fontWeight: FontWeight.w800))))); }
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
    Row(children: [
      Container(width: 44, height: 44, alignment: Alignment.center, decoration: BoxDecoration(gradient: OxroDineoutTheme.heroGradient, borderRadius: BorderRadius.circular(10)), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text(entry.tableId, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)), Text('${entry.guests}P', style: const TextStyle(color: Color(0xFFBFDBFE), fontSize: 9))])),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(entry.guestName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: OxroDineoutTheme.navyMid, fontWeight: FontWeight.w900)), Text('${entry.id} • ${entry.dateLabel}', maxLines: 2, style: const TextStyle(fontSize: 10.5, color: OxroDineoutTheme.muted))])),
      const SizedBox(width: 8),
      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Text(inr(entry.summary.grandTotal), style: const TextStyle(color: OxroDineoutTheme.navyMid, fontWeight: FontWeight.w900, fontSize: 15)), Text('Net ${inr(entry.summary.grandTotal - entry.summary.platformFee - entry.summary.feeGst)}', style: const TextStyle(color: OxroDineoutTheme.green, fontWeight: FontWeight.w700, fontSize: 10))]),
    ]),
    if ((entry.itemsSummary ?? '').isNotEmpty) ...[const SizedBox(height: 8), Container(width: double.infinity, padding: const EdgeInsets.all(9), decoration: BoxDecoration(color: const Color(0xFFF7F9FD), borderRadius: BorderRadius.circular(9)), child: Text(entry.itemsSummary!, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: OxroDineoutTheme.navyMid, fontSize: 10.5)))],
    const SizedBox(height: 9),
    Row(children: [StatusPill(entry.completed ? 'Settled' : 'Cancelled', kind: entry.completed ? 'green' : 'red'), const SizedBox(width: 7), Expanded(child: Text(entry.paymentMode, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: OxroDineoutTheme.muted, fontSize: 10.5))), if (entry.completed) TextButton.icon(onPressed: onReceipt, icon: const Icon(Icons.receipt_long, size: 15), label: const Text('View Receipt'))]),
  ])));
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine(this.label, this.value, {this.bold = false});
  final String label, value; final bool bold;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(children: [Expanded(child: Text(label, style: TextStyle(color: bold ? OxroDineoutTheme.navyMid : OxroDineoutTheme.muted, fontWeight: bold ? FontWeight.w900 : FontWeight.w500))), Text(value, style: TextStyle(color: OxroDineoutTheme.navyMid, fontWeight: bold ? FontWeight.w900 : FontWeight.w700))]));
}
