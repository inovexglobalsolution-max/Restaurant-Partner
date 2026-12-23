import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';
import '../../data/dineout_models.dart';
import '../../services/invoice_file_saver.dart';
import '../../services/invoice_pdf_service.dart';
import '../../theme/oxro_dineout_theme.dart';
import '../../widgets/dineout_widgets.dart';

class TaxInvoiceScreen extends StatefulWidget {
  const TaxInvoiceScreen({super.key, required this.data});
  final InvoiceData data;
  @override
  State<TaxInvoiceScreen> createState() => _TaxInvoiceScreenState();
}

class _TaxInvoiceScreenState extends State<TaxInvoiceScreen> {
  bool saving = false;
  bool sharing = false;
  bool printing = false;

  String _invoiceText() {
    final d = widget.data; final s = d.summary;
    return [
      'ROYAL KITCHENS \u2014 TAX INVOICE ${d.invoiceNo}',
      'Guest: ${d.guestName} | Table: ${d.tableId} (${d.guests} guests)',
      'Payment: ${d.paymentMode}',
      '--------------------------------',
      ...d.items.map((i) => '${i.qty}x ${i.name} - ${inr(i.total)}'),
      '--------------------------------',
      'Regular menu total: ${inr(s.regularTotal)}',
      'Menu savings: -${inr(s.menuSavings)}',
      'Offer discount: -${inr(s.offerDiscount)}',
      'Taxable value: ${inr(s.taxable)}',
      'CGST (2.5%): ${inr(s.cgst)}',
      'SGST (2.5%): ${inr(s.sgst)}',
      'OXRO platform fee: ${inr(s.platformFee)}',
      'GST on platform fee: ${inr(s.feeGst)}',
      'GRAND TOTAL: ${inr(s.grandTotal)}',
    ].join('\n');
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _invoiceText()));
    if (mounted) showAppMessage(context, 'Invoice details copied');
  }

  Future<Uint8List> _pdfBytes() => InvoicePdfService.build(widget.data);

  String get _fileName => 'OXRO_${widget.data.invoiceNo.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '')}.pdf';

  Future<void> _download() async {
    if (saving) return;
    setState(() => saving = true);
    try {
      final bytes = await _pdfBytes();
      final result = await InvoiceFileSaver.save(bytes: bytes, fileName: _fileName);
      if (!mounted) return;
      showAppMessage(context, switch (result.status) {
        InvoiceSaveStatus.saved => 'Bill PDF saved as $_fileName.',
        InvoiceSaveStatus.cancelled => 'Download cancelled.',
        InvoiceSaveStatus.failed => 'Could not save the PDF on this device.',
      });
    } catch (_) {
      if (mounted) showAppMessage(context, 'Could not generate the PDF on this device.');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> _share() async {
    if (sharing) return;
    setState(() => sharing = true);
    try {
      final bytes = await _pdfBytes();
      await Printing.sharePdf(bytes: bytes, filename: _fileName);
    } catch (_) {
      if (mounted) showAppMessage(context, 'Could not share the PDF on this device.');
    } finally {
      if (mounted) setState(() => sharing = false);
    }
  }

  Future<void> _print() async {
    if (printing) return;
    setState(() => printing = true);
    try {
      final bytes = await _pdfBytes();
      await Printing.layoutPdf(name: _fileName, onLayout: (_) async => bytes);
    } catch (e) {
      if (mounted) showAppMessage(context, 'Could not open print dialog: $e');
    } finally { if (mounted) setState(() => printing = false); }
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.data; final s = d.summary;
    return PartnerScaffold(
      title: 'Tax Invoice', subtitle: '${d.invoiceNo} \u2022 Table ${d.tableId}', selectedTab: 0,
      actions: [IconButton(onPressed: _copy, tooltip: 'Copy invoice text', icon: const Icon(Icons.content_copy, color: Colors.white))],
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 26), children: [
        SectionCard(padding: EdgeInsets.zero, child: Column(children: [
          Container(width: double.infinity, padding: const EdgeInsets.all(18), decoration: const BoxDecoration(gradient: LinearGradient(colors: [OxroDineoutTheme.navy, OxroDineoutTheme.navyMid, OxroDineoutTheme.blue]), borderRadius: BorderRadius.vertical(top: Radius.circular(15))), child: Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('OXRO', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900)), const Text('ROYAL KITCHENS', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)), const SizedBox(height: 4), Text('Restaurant Tax Invoice \u2022 ${d.dateLabel}', style: const TextStyle(color: Color(0xFFBFDBFE), fontSize: 10))])), const Icon(Icons.receipt_long, color: Colors.white, size: 38)])),
          Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Expanded(child: _InvoiceInfo('BILL TO', [d.guestName, 'Table ${d.tableId} \u2022 ${d.guests} Guests', d.paymentMode])), Expanded(child: _InvoiceInfo('RESTAURANT', ['Royal Kitchens', 'GSTIN: Not configured', 'Demo invoice']))]),
            const Divider(height: 26),
            const Text('ITEMIZED SUMMARY', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: OxroDineoutTheme.navyMid, letterSpacing: 1)), const SizedBox(height: 9),
            Container(padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 7), color: OxroDineoutTheme.paleBlue, child: const Row(children: [Expanded(flex: 5, child: Text('Item', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900))), Expanded(child: Text('Qty', textAlign: TextAlign.center, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900))), Expanded(flex: 2, child: Text('Rate', textAlign: TextAlign.right, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900))), Expanded(flex: 2, child: Text('Amount', textAlign: TextAlign.right, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900)))])),
            ...d.items.map((item) => Padding(padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 7), child: Row(children: [Expanded(flex: 5, child: Text(item.name, style: const TextStyle(fontSize: 10.5, color: OxroDineoutTheme.navyMid))), Expanded(child: Text('${item.qty}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 10.5))), Expanded(flex: 2, child: Text(inr(item.rate), textAlign: TextAlign.right, style: const TextStyle(fontSize: 10.5))), Expanded(flex: 2, child: Text(inr(item.total), textAlign: TextAlign.right, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800)))]))),
            const Divider(height: 24),
            _InvoiceRow('Regular menu total', inr(s.regularTotal)), _InvoiceRow('Total savings', '- ${inr(s.totalSavings)}', green: true), _InvoiceRow('Taxable value', inr(s.taxable)), _InvoiceRow('CGST (2.5%)', '+ ${inr(s.cgst)}'), _InvoiceRow('SGST (2.5%)', '+ ${inr(s.sgst)}'), _InvoiceRow('OXRO Platform Fee (5%)', '+ ${inr(s.platformFee)}'), _InvoiceRow('GST on Platform Fee (18%)', '+ ${inr(s.feeGst)}'),
            const SizedBox(height: 8), Container(width: double.infinity, padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: OxroDineoutTheme.navy, borderRadius: BorderRadius.circular(10)), child: Row(children: [const Expanded(child: Text('GRAND TOTAL', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12))), Text(inr(s.grandTotal), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20))])),
            const SizedBox(height: 10), const Text('Demo invoice. Confirm your GSTIN, tax treatment and statutory invoice fields before production use.', style: TextStyle(fontSize: 10, color: OxroDineoutTheme.muted)),
          ])),
        ])),
        const SizedBox(height: 14),
        PrimaryAction(label: saving ? 'Saving PDF\u2026' : 'Download Bill as PDF', icon: Icons.download, onPressed: (saving || sharing || printing) ? null : _download),
        const SizedBox(height: 9),
        OutlinedButton.icon(onPressed: (saving || sharing || printing) ? null : _share, icon: sharing ? const SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.share), label: Text(sharing ? 'Preparing PDF\u2026' : 'Share PDF')),
        const SizedBox(height: 9),
        OutlinedButton.icon(onPressed: (saving || sharing || printing) ? null : _print, icon: printing ? const SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.print), label: Text(printing ? 'Opening Print\u2026' : 'Print Bill')),
        const SizedBox(height: 8),
        const Text('Choose a folder (e.g. Downloads) to save the PDF, or use Share/Print.', textAlign: TextAlign.center, style: TextStyle(color: OxroDineoutTheme.muted, fontSize: 10.5)),
      ]),
    );
  }
}

class _InvoiceInfo extends StatelessWidget {
  const _InvoiceInfo(this.heading, this.lines); final String heading; final List<String> lines;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(heading, style: const TextStyle(fontSize: 9, color: OxroDineoutTheme.muted, fontWeight: FontWeight.w900, letterSpacing: .8)), const SizedBox(height: 6), ...lines.map((s) => Padding(padding: const EdgeInsets.only(bottom: 3), child: Text(s, style: const TextStyle(color: OxroDineoutTheme.navyMid, fontSize: 10.5, fontWeight: FontWeight.w600))))]);
}

class _InvoiceRow extends StatelessWidget {
  const _InvoiceRow(this.label, this.value, {this.green = false}); final String label, value; final bool green;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(children: [Expanded(child: Text(label, style: TextStyle(fontSize: 10.5, color: green ? OxroDineoutTheme.green : OxroDineoutTheme.muted))), Text(value, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: green ? OxroDineoutTheme.green : OxroDineoutTheme.navyMid))]));
}

