import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/settlement.dart';
import '../../services/export_service.dart';
import '../widgets/oxro_widgets.dart';
import '../widgets/partner_bottom_nav.dart';

class PayoutsScreen extends StatefulWidget {
  const PayoutsScreen({super.key});

  @override
  State<PayoutsScreen> createState() => _PayoutsScreenState();
}

class _PayoutsScreenState extends State<PayoutsScreen> {
  String _statusFilter = 'all';
  String _monthFilter = 'all';
  DateTime? _dateFrom;
  DateTime? _dateTo;
  String _query = '';
  final TextEditingController _searchController = TextEditingController();

  List<Settlement> get _filtered => filterSettlements(
        source: settlements,
        status: _statusFilter,
        month: _monthFilter,
        query: _query,
        from: _dateFrom,
        to: _dateTo,
      );

  bool get _hasFilters => _statusFilter != 'all' || _monthFilter != 'all' || _dateFrom != null || _query.isNotEmpty;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _exportPdf({String? month, DateTime? from, DateTime? to}) async {
    final selected = settlements.where((payout) {
      if (from != null && to != null) {
        final date = DateTime.parse(payout.isoDate);
        return !date.isBefore(DateTime(from.year, from.month, from.day)) && !date.isAfter(DateTime(to.year, to.month, to.day));
      }
      return month == null || month == 'All Months' || payout.month == month;
    }).toList();
    final range = from != null && to != null ? '${_shortDate(from)} – ${_shortDate(to)}' : (month ?? 'All Months');
    try {
      final savedPath = await ExportService.savePayoutPdf(rangeLabel: range, payouts: selected);
      if (mounted) showOxroMessage(context, savedPath == null ? 'Save cancelled.' : 'PDF payout statement downloaded successfully.');
    } catch (error) {
      if (mounted) showOxroMessage(context, 'Unable to export statement: $error');
    }
  }

  Future<void> _downloadReceipt(Settlement payout) async {
    try {
      final savedPath = await ExportService.saveReceiptPdf(payout);
      if (mounted) showOxroMessage(context, savedPath == null ? 'Save cancelled.' : 'Receipt ${payout.id} saved successfully.');
    } catch (error) {
      if (mounted) showOxroMessage(context, 'Unable to create receipt: $error');
    }
  }

  Future<void> _printReceipt(Settlement payout) async {
    try {
      await ExportService.printPayoutReceipt(payout);
    } catch (error) {
      if (mounted) showOxroMessage(context, 'Unable to open print preview: $error');
    }
  }

  Future<DateTime?> _pickDate(DateTime initial) => showDatePicker(
        context: context,
        initialDate: initial,
        firstDate: DateTime(2020),
        lastDate: DateTime(2035),
        builder: (context, child) => Theme(data: Theme.of(context).copyWith(colorScheme: const ColorScheme.light(primary: OxroColors.blue)), child: child!),
      );

  Future<void> _openDateFilter() async {
    var mode = _dateFrom == null ? 'month' : 'dates';
    var month = _monthFilter;
    var from = _dateFrom ?? DateTime(2026, 12, 1);
    var to = _dateTo ?? DateTime(2026, 12, 22);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(builder: (context, setSheetState) {
        final valid = !from.isAfter(to);
        return _PayoutSheetFrame(
          title: 'Filter by Dates & Month',
          subtitle: 'Pick a month or custom date range',
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _segmented(['By Month', 'Custom Dates'], mode == 'month' ? 'By Month' : 'Custom Dates', (value) => setSheetState(() => mode = value == 'By Month' ? 'month' : 'dates')),
            if (mode == 'month') ...[
              const SizedBox(height: 14),
              const Text('SELECT MONTH', style: _eyebrow),
              const SizedBox(height: 9),
              Wrap(spacing: 8, runSpacing: 8, children: ['all', 'Dec 2026', 'Nov 2026', 'Oct 2026'].map((value) => _pill(value == 'all' ? 'All Months' : value, month == value, () => setSheetState(() => month = value))).toList()),
            ] else ...[
              const SizedBox(height: 14),
              Row(children: [
                Expanded(child: _dateField('From Date', from, () async { final picked = await _pickDate(from); if (picked != null) setSheetState(() => from = picked); })),
                const SizedBox(width: 10),
                Expanded(child: _dateField('To Date', to, () async { final picked = await _pickDate(to); if (picked != null) setSheetState(() => to = picked); })),
              ]),
              const SizedBox(height: 9),
              Wrap(spacing: 7, children: [
                _pill('7D', false, () => setSheetState(() { from = DateTime(2026, 12, 15); to = DateTime(2026, 12, 22); })),
                _pill('Dec', false, () => setSheetState(() { from = DateTime(2026, 12, 1); to = DateTime(2026, 12, 22); })),
                _pill('Nov', false, () => setSheetState(() { from = DateTime(2026, 11, 1); to = DateTime(2026, 11, 30); })),
              ]),
              if (!valid) const Padding(padding: EdgeInsets.only(top: 7), child: Text('From Date must be on or before To Date.', style: TextStyle(color: OxroColors.red, fontSize: 11, fontWeight: FontWeight.w700))),
            ],
            const SizedBox(height: 15),
            Row(children: [
              Expanded(child: OutlinedButton(onPressed: () { setState(() { _monthFilter = 'all'; _dateFrom = null; _dateTo = null; }); Navigator.pop(sheetContext); }, style: _outlineStyle, child: const Text('Clear'))),
              const SizedBox(width: 10),
              Expanded(child: GradientButton(label: mode == 'month' ? 'Apply Month' : 'Apply Dates', onPressed: valid ? () { setState(() { if (mode == 'month') { _monthFilter = month; _dateFrom = null; _dateTo = null; } else { _monthFilter = 'all'; _dateFrom = from; _dateTo = to; } }); Navigator.pop(sheetContext); } : null)),
            ]),
          ]),
        );
      }),
    );
  }

  Future<void> _openExportSheet() async {
    var mode = 'month';
    var month = 'Dec 2026';
    DateTime from = DateTime(2026, 12, 1);
    DateTime to = DateTime(2026, 12, 18);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(builder: (context, setSheetState) {
        final valid = mode == 'month' || !from.isAfter(to);
        final range = mode == 'month' ? month : '${_shortDate(from)} – ${_shortDate(to)}';
        return _PayoutSheetFrame(
          title: 'Export Payout Statement',
          subtitle: 'Pick a month or custom date range',
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _segmented(['By Month', 'Custom Dates'], mode == 'month' ? 'By Month' : 'Custom Dates', (value) => setSheetState(() => mode = value == 'By Month' ? 'month' : 'dates')),
            if (mode == 'month') ...[
              const SizedBox(height: 14),
              const Text('SELECT MONTH', style: _eyebrow),
              const SizedBox(height: 9),
              Wrap(spacing: 8, runSpacing: 8, children: ['Dec 2026', 'Nov 2026', 'Oct 2026', 'Sep 2026', 'Aug 2026', 'Jul 2026'].map((value) => _pill(value, month == value, () => setSheetState(() => month = value))).toList()),
            ] else ...[
              const SizedBox(height: 14),
              Row(children: [
                Expanded(child: _dateField('From Date', from, () async { final picked = await _pickDate(from); if (picked != null) setSheetState(() => from = picked); })),
                const SizedBox(width: 10),
                Expanded(child: _dateField('To Date', to, () async { final picked = await _pickDate(to); if (picked != null) setSheetState(() => to = picked); })),
              ]),
              const SizedBox(height: 9),
              Wrap(spacing: 7, children: [
                _pill('7D', false, () => setSheetState(() { from = DateTime(2026, 12, 12); to = DateTime(2026, 12, 18); })),
                _pill('MTD', false, () => setSheetState(() { from = DateTime(2026, 12, 1); to = DateTime(2026, 12, 18); })),
                _pill('Nov', false, () => setSheetState(() { from = DateTime(2026, 11, 1); to = DateTime(2026, 11, 30); })),
              ]),
            ],
            const SizedBox(height: 15),
            _rangeSummary(range, valid),
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              child: GradientButton(
                label: 'Download PDF Statement',
                icon: Icons.picture_as_pdf_rounded,
                onPressed: valid ? () {
                  Navigator.pop(sheetContext);
                  _exportPdf(
                    month: mode == 'month' ? month : null,
                    from: mode == 'dates' ? from : null,
                    to: mode == 'dates' ? to : null,
                  );
                } : null,
              ),
            ),
          ]),
        );
      }),
    );
  }

  void _showDetails(Settlement payout) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _PayoutDetailsSheet(
        payout: payout,
        onCopyUtr: payout.isPaid ? () async {
          await Clipboard.setData(ClipboardData(text: payout.utr));
          if (mounted) showOxroMessage(context, 'Copied ${payout.utr} (${payout.net})');
        } : null,
        onDownload: () => _downloadReceipt(payout),
        onPrint: () => _printReceipt(payout),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    final grouped = <String, List<Settlement>>{};
    for (final payout in filtered) {
      grouped.putIfAbsent(payout.monthTitle, () => []).add(payout);
    }
    return Scaffold(
      body: ListView(padding: EdgeInsets.zero, children: [
        OxroHeroHeader(
          title: 'Payouts',
          subtitle: 'Royal Kitchens • HDFC •••• 2740',
          leading: IconButton(onPressed: () => Navigator.maybePop(context), icon: const Icon(Icons.arrow_back_rounded, color: Colors.white)),
          trailing: _exportHeaderAction(),
          bottom: Row(children: [
            Expanded(child: _summaryTile('Upcoming Payout', '₹14,620', 'Arrives Mon, 21 Dec', highlight: true)),
            const SizedBox(width: 9),
            Expanded(child: _summaryTile('Total Paid Out', '₹98,645', '5 bank transfers')),
          ]),
        ),
        Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [
              _statusPill('All', 'all'),
              _statusPill('Paid', 'settled'),
              _statusPill('Pending', 'pending'),
            ]))),
            const SizedBox(width: 7),
            OutlinedButton.icon(onPressed: _openDateFilter, icon: const Icon(Icons.calendar_month_rounded, size: 15), label: Text(_dateFilterLabel, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800)), style: OutlinedButton.styleFrom(foregroundColor: OxroColors.navy, side: const BorderSide(color: OxroColors.border), padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 9), shape: const StadiumBorder())),
          ]),
          const SizedBox(height: 12),
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value.trim().toLowerCase()),
            decoration: InputDecoration(
              hintText: 'Search by UTR, payout date, or amount...',
              hintStyle: const TextStyle(fontSize: 11.5, color: OxroColors.muted),
              prefixIcon: const Icon(Icons.search_rounded, color: OxroColors.muted, size: 19),
              suffixIcon: _query.isEmpty ? null : IconButton(onPressed: () { _searchController.clear(); setState(() => _query = ''); }, icon: const Icon(Icons.close_rounded, size: 17)),
              filled: true, fillColor: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          Row(children: [Expanded(child: Text('Showing ${filtered.length} payout${filtered.length == 1 ? '' : 's'}', style: const TextStyle(color: OxroColors.muted, fontSize: 11, fontWeight: FontWeight.w700))), if (_hasFilters) TextButton.icon(onPressed: _resetFilters, icon: const Icon(Icons.restart_alt_rounded, size: 15), label: const Text('Reset filters', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800)), style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 4))) ]),
          if (filtered.isEmpty)
            OxroCard(child: Padding(padding: const EdgeInsets.symmetric(vertical: 20), child: Column(children: [const Icon(Icons.account_balance_rounded, size: 34, color: OxroColors.muted), const SizedBox(height: 8), const Text('No payouts found', style: TextStyle(color: OxroColors.navy, fontWeight: FontWeight.w900)), const SizedBox(height: 4), const Text('Try clearing your search or switching filters.', textAlign: TextAlign.center, style: TextStyle(color: OxroColors.muted, fontSize: 11)), const SizedBox(height: 10), GradientButton(label: 'Reset Filters', onPressed: _resetFilters, compact: true)]))),
          ...grouped.entries.map((entry) => Padding(padding: const EdgeInsets.only(bottom: 15), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(padding: const EdgeInsets.fromLTRB(2, 3, 2, 8), child: Row(children: [Expanded(child: Text(entry.key, style: const TextStyle(color: OxroColors.navy, fontWeight: FontWeight.w900, fontSize: 12.5))), Text('${entry.value.length} payout${entry.value.length == 1 ? '' : 's'} • ${_formatInr(entry.value.fold<int>(0, (sum, p) => sum + p.netNumber))}', style: const TextStyle(color: OxroColors.muted, fontWeight: FontWeight.w700, fontSize: 10.5))])),
            ...entry.value.map((payout) => Padding(padding: const EdgeInsets.only(bottom: 8), child: _payoutCard(payout))),
          ]))),
        ])),
      ]),
      bottomNavigationBar: const PartnerBottomNav(),
    );
  }

  String get _dateFilterLabel {
    if (_dateFrom != null && _dateTo != null) return '${_shortDate(_dateFrom!)} – ${_shortDate(_dateTo!)}';
    if (_monthFilter != 'all') return _monthFilter;
    return 'Dates / Month';
  }


  Widget _exportHeaderAction() => Material(
    color: Colors.white.withValues(alpha: .10),
    borderRadius: BorderRadius.circular(20),
    child: InkWell(
      onTap: _openExportSheet,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        constraints: const BoxConstraints(minHeight: 32, minWidth: 70),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF93C5FD).withValues(alpha: .55)),
        ),
        child: const FittedBox(fit: BoxFit.scaleDown, child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.download_rounded, size: 13, color: Color(0xFFBAE6FD)),
            SizedBox(width: 4),
            Text(
              'Export',
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                color: Color(0xFFBAE6FD),
                fontWeight: FontWeight.w900,
                fontSize: 10,
              ),
            ),
          ],
        )),
      ),
    ),
  );

  Widget _summaryTile(String title, String value, String note, {bool highlight = false}) => Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: OxroColors.navyDark.withValues(alpha: .62), borderRadius: BorderRadius.circular(14), border: Border.all(color: OxroColors.sky.withValues(alpha: .22))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: Color(0xFFBAE6FD), fontSize: 10.5, fontWeight: FontWeight.w700)), const SizedBox(height: 4), Text(value, style: TextStyle(color: highlight ? OxroColors.amber : Colors.white, fontSize: 19, fontWeight: FontWeight.w900)), const SizedBox(height: 2), Text(note, style: const TextStyle(color: Color(0xFFBFDBFE), fontSize: 9.5))]));

  Widget _statusPill(String label, String value) {
    final active = _statusFilter == value;
    return Padding(padding: const EdgeInsets.only(right: 3), child: InkWell(onTap: () => setState(() => _statusFilter = value), borderRadius: BorderRadius.circular(24), child: Container(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8), decoration: BoxDecoration(gradient: active ? oxroGradient : null, color: active ? null : Colors.white, borderRadius: BorderRadius.circular(24), border: Border.all(color: active ? Colors.transparent : OxroColors.border.withValues(alpha: .7))), child: Text(label, style: TextStyle(color: active ? Colors.white : OxroColors.navy, fontSize: 11, fontWeight: FontWeight.w900)))));
  }

  Widget _payoutCard(Settlement payout) {
    final paid = payout.isPaid;
    final accent = paid ? OxroColors.green : const Color(0xFFB7791F);
    return Material(color: Colors.white, borderRadius: BorderRadius.circular(15), child: InkWell(onTap: () => _showDetails(payout), borderRadius: BorderRadius.circular(15), child: Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(borderRadius: BorderRadius.circular(15), border: Border.all(color: OxroColors.border.withValues(alpha: .6))), child: Row(children: [
      Container(width: 40, height: 40, decoration: BoxDecoration(color: accent.withValues(alpha: .09), shape: BoxShape.circle, border: Border.all(color: accent.withValues(alpha: .24))), child: Icon(paid ? Icons.check_circle_rounded : Icons.schedule_rounded, color: accent, size: 21)),
      const SizedBox(width: 11),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Text(payout.net, style: const TextStyle(color: OxroColors.navy, fontSize: 16, fontWeight: FontWeight.w900)), const SizedBox(width: 7), Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: accent.withValues(alpha: .08), borderRadius: BorderRadius.circular(20), border: Border.all(color: accent.withValues(alpha: .3))), child: Text(paid ? 'Paid' : 'Pending', style: TextStyle(color: accent, fontWeight: FontWeight.w900, fontSize: 9.5)))]),
        const SizedBox(height: 4),
        Text('${payout.payoutDate} • HDFC •••• 2740', style: const TextStyle(color: OxroColors.navy, fontSize: 10.5, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 3),
        Text('${payout.dateRange} • ${payout.utr}', style: const TextStyle(color: OxroColors.muted, fontSize: 10), maxLines: 1, overflow: TextOverflow.ellipsis),
      ])),
      const SizedBox(width: 5),
      const Icon(Icons.chevron_right_rounded, color: OxroColors.muted, size: 21),
    ]))));
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() { _statusFilter = 'all'; _monthFilter = 'all'; _dateFrom = null; _dateTo = null; _query = ''; });
  }
}

class _PayoutDetailsSheet extends StatelessWidget {
  const _PayoutDetailsSheet({required this.payout, required this.onCopyUtr, required this.onDownload, required this.onPrint});
  final Settlement payout;
  final VoidCallback? onCopyUtr;
  final VoidCallback onDownload;
  final VoidCallback onPrint;

  @override
  Widget build(BuildContext context) => SafeArea(top: false, child: Container(margin: const EdgeInsets.only(top: 42), decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))), child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(padding: const EdgeInsets.fromLTRB(18, 15, 12, 15), decoration: const BoxDecoration(gradient: oxroGradient, borderRadius: BorderRadius.vertical(top: Radius.circular(24))), child: Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${payout.net} Payout', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17)), const SizedBox(height: 3), Text('${payout.dateRange} • ${payout.orderCount} orders', style: const TextStyle(color: OxroColors.sky, fontSize: 10.5))])), IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded, color: Colors.white))])),
        Flexible(child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(16, 15, 16, 22), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            _statusBadge(payout.isPaid ? 'Paid to Bank' : 'Scheduled', payout.isPaid),
            const Spacer(),
            TextButton.icon(onPressed: onCopyUtr, icon: Icon(Icons.copy_rounded, size: 13, color: onCopyUtr == null ? OxroColors.muted : OxroColors.blue), label: Text(payout.utr, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: onCopyUtr == null ? OxroColors.muted : OxroColors.blue)), style: TextButton.styleFrom(padding: EdgeInsets.zero)),
          ]),
          const SizedBox(height: 10),
          OxroCard(padding: const EdgeInsets.all(13), child: Column(children: [
            _detailAmountRow('Total Order Sales', payout.gross),
            const SizedBox(height: 9),
            _detailAmountRow('OXRO Fee', payout.commission, negative: true),
            const SizedBox(height: 9),
            _detailAmountRow('GST & TDS', payout.gst, negative: true),
            const Padding(padding: EdgeInsets.symmetric(vertical: 9), child: Divider(height: 1)),
            _detailAmountRow('Net Payout', payout.net, emphasized: true),
          ])),
          const SizedBox(height: 15),
          const Text('ORDERS IN THIS PAYOUT', style: TextStyle(color: OxroColors.muted, fontSize: 10.5, fontWeight: FontWeight.w900, letterSpacing: .7)),
          const SizedBox(height: 8),
          Container(decoration: BoxDecoration(border: Border.all(color: OxroColors.border.withValues(alpha: .6)), borderRadius: BorderRadius.circular(13)), child: Column(children: payout.orders.asMap().entries.map((entry) {
            final order = entry.value;
            return Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(border: entry.key == payout.orders.length - 1 ? null : const Border(bottom: BorderSide(color: Color(0xFFE6E6F0)))), child: Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${order.id} • ${order.gross}', style: const TextStyle(color: OxroColors.navy, fontSize: 11.5, fontWeight: FontWeight.w900)), const SizedBox(height: 3), Text(order.items, style: const TextStyle(color: OxroColors.muted, fontSize: 10.5), maxLines: 2, overflow: TextOverflow.ellipsis), Text('${order.channel} • ${order.time}', style: const TextStyle(color: OxroColors.muted, fontSize: 9.5))])), const SizedBox(width: 10), Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Text(order.net, style: const TextStyle(color: OxroColors.green, fontSize: 11.5, fontWeight: FontWeight.w900)), Text('${order.fee} fee', style: const TextStyle(color: OxroColors.red, fontSize: 9.5))]) ]));
          }).toList())),
          const SizedBox(height: 14),
          GradientButton(label: 'Download Receipt (PDF)', icon: Icons.picture_as_pdf_rounded, onPressed: onDownload),
          const SizedBox(height: 8),
          OutlinedButton.icon(onPressed: onPrint, icon: const Icon(Icons.print_rounded, size: 17), label: const Text('Print Receipt'), style: _outlineStyle),
        ]))),
      ])));
}

Widget _statusBadge(String label, bool paid) { final color = paid ? OxroColors.green : const Color(0xFFB7791F); return Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: color.withValues(alpha: .08), borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withValues(alpha: .3))), child: Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w900))); }
Widget _detailAmountRow(String label, String value, {bool negative = false, bool emphasized = false}) => Row(children: [Expanded(child: Text(label, style: TextStyle(color: emphasized ? OxroColors.navy : OxroColors.muted, fontSize: emphasized ? 12.5 : 11.5, fontWeight: emphasized ? FontWeight.w900 : FontWeight.w600))), Text(value, style: TextStyle(color: emphasized ? OxroColors.green : negative ? OxroColors.red : OxroColors.navy, fontSize: emphasized ? 16 : 11.5, fontWeight: FontWeight.w900))]);
Widget _segmented(List<String> options, String selected, ValueChanged<String> onSelect) => Container(padding: const EdgeInsets.all(4), decoration: BoxDecoration(color: OxroColors.surfaceLow, borderRadius: BorderRadius.circular(25), border: Border.all(color: OxroColors.border.withValues(alpha: .6))), child: Row(children: options.map((option) => Expanded(child: InkWell(onTap: () => onSelect(option), borderRadius: BorderRadius.circular(22), child: Container(padding: const EdgeInsets.symmetric(vertical: 9), decoration: BoxDecoration(gradient: selected == option ? oxroGradient : null, borderRadius: BorderRadius.circular(22)), child: Text(option, textAlign: TextAlign.center, style: TextStyle(color: selected == option ? Colors.white : OxroColors.navy, fontSize: 11.5, fontWeight: FontWeight.w900)))))).toList()));
Widget _pill(String label, bool selected, VoidCallback onTap) => InkWell(onTap: onTap, borderRadius: BorderRadius.circular(24), child: Container(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9), decoration: BoxDecoration(gradient: selected ? oxroGradient : null, color: selected ? null : OxroColors.surfaceLow, borderRadius: BorderRadius.circular(24), border: Border.all(color: selected ? Colors.transparent : OxroColors.border)), child: Text(label, style: TextStyle(color: selected ? Colors.white : OxroColors.navy, fontSize: 10.5, fontWeight: FontWeight.w900))));
Widget _dateField(String label, DateTime value, VoidCallback onTap) => InkWell(onTap: onTap, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(color: OxroColors.muted, fontSize: 11, fontWeight: FontWeight.w700)), const SizedBox(height: 5), Container(width: double.infinity, padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: OxroColors.surfaceLow, borderRadius: BorderRadius.circular(12), border: Border.all(color: OxroColors.border)), child: Row(children: [const Icon(Icons.calendar_month_rounded, size: 15, color: OxroColors.blue), const SizedBox(width: 6), Expanded(child: Text(_shortDate(value), style: const TextStyle(color: OxroColors.navy, fontSize: 11, fontWeight: FontWeight.w900)))]))]));
Widget _rangeSummary(String range, bool valid) => Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: OxroColors.surfaceLow, borderRadius: BorderRadius.circular(13), border: Border.all(color: OxroColors.border.withValues(alpha: .6))), child: Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Payout & Bank Statement', style: TextStyle(color: OxroColors.navy, fontSize: 12, fontWeight: FontWeight.w900)), const SizedBox(height: 3), Text('Selected: $range • Bank Transfers & UTR', style: const TextStyle(color: OxroColors.muted, fontSize: 10))])), _statusBadge(valid ? 'Ready' : 'Invalid', valid)]));
class _PayoutSheetFrame extends StatelessWidget {
  const _PayoutSheetFrame({required this.title, required this.subtitle, required this.child});
  final String title; final String subtitle; final Widget child;
  @override
  Widget build(BuildContext context) => SafeArea(top: false, child: Container(margin: const EdgeInsets.only(top: 48), decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))), child: Column(mainAxisSize: MainAxisSize.min, children: [Container(padding: const EdgeInsets.fromLTRB(18, 15, 12, 15), decoration: const BoxDecoration(gradient: oxroGradient, borderRadius: BorderRadius.vertical(top: Radius.circular(24))), child: Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900)), const SizedBox(height: 3), Text(subtitle, style: const TextStyle(color: OxroColors.sky, fontSize: 11))])), IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded, color: Colors.white))])), Flexible(child: SingleChildScrollView(padding: EdgeInsets.fromLTRB(16, 16, 16, 20 + MediaQuery.viewInsetsOf(context).bottom), child: child))])));
}

const _eyebrow = TextStyle(color: OxroColors.muted, fontSize: 10.5, fontWeight: FontWeight.w900, letterSpacing: .8);
const _outlineStyle = ButtonStyle(padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12, vertical: 11)), foregroundColor: WidgetStatePropertyAll(OxroColors.navy), textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 12, fontWeight: FontWeight.w800)), side: WidgetStatePropertyAll(BorderSide(color: OxroColors.border)), shape: WidgetStatePropertyAll(StadiumBorder()));
String _shortDate(DateTime date) => '${date.day.toString().padLeft(2, '0')} ${_monthName(date.month)}';
String _monthName(int month) => const ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][month];
String _formatInr(int amount) => '₹${amount.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => ',')}';
