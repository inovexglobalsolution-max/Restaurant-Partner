import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';

import '../../../analytics/services/export_file_saver.dart';
import '../../data/dineout_models.dart';
import '../../services/invoice_pdf_service.dart';
import '../../theme/oxro_dineout_theme.dart';
import '../../widgets/dineout_widgets.dart';

/// Dine-Out invoice preview based on the supplied Stitch GST/80mm invoice.
/// A new bill remains UNPAID / DRAFT until payment is confirmed elsewhere.
class TaxInvoiceScreen extends StatefulWidget {
  const TaxInvoiceScreen({super.key, required this.data});

  final InvoiceData data;

  @override
  State<TaxInvoiceScreen> createState() => _TaxInvoiceScreenState();
}

class _TaxInvoiceScreenState extends State<TaxInvoiceScreen> {
  // The supplied HTML opens on the 80mm thermal slip.
  bool _thermal = true;
  bool _saving = false;
  bool _printing = false;

  bool get _busy => _saving || _printing;

  String get _fileName {
    final safeInvoice = widget.data.invoiceNo.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '');
    return 'OXRO_${safeInvoice}_${_thermal ? '80mm_Thermal_Slip' : 'GST_Tax_Invoice'}';
  }

  String _paymentStamp(InvoiceData data) {
    if (data.isPaid) return data.paymentMode.toUpperCase();
    if (data.paymentMode.toLowerCase().contains('sent')) {
      return 'PAYMENT REQUEST SENT • PENDING';
    }
    return 'UNPAID • AWAITING PAYMENT REQUEST';
  }

  String _invoiceText() {
    final data = widget.data;
    final summary = data.summary;
    return <String>[
      'ROYAL KITCHENS — TAX INVOICE ${data.invoiceNo}',
      '42 Anna Salai, Teynampet, Chennai - 600018',
      'GSTIN: 33AABCR4821K1Z9 | SAC: 996331',
      'FSSAI: 12423002001482 | State: Tamil Nadu (33)',
      'Guest: ${data.guestName} | Table: ${data.tableId} (${data.guests} guests)',
      'Date: ${data.dateLabel}',
      'Payment: ${data.paymentMode}',
      'Payment status: ${data.isPaid ? 'PAID' : 'UNPAID / DRAFT'}',
      '----------------------------------------',
      if (data.items.isNotEmpty)
        ...data.items.map((item) => '${item.qty} x ${item.name} | Rate ${inr(item.rate)} | ${inr(item.total)}')
      else if ((data.itemsSummary ?? '').isNotEmpty)
        data.itemsSummary!
      else
        'Item details unavailable',
      '----------------------------------------',
      'Regular Menu Total: ${inr(summary.regularTotal)}',
      'Menu & Dine-Out Savings: -${inr(summary.totalSavings)}',
      'Taxable Food Value: ${inr(summary.taxable)}',
      'CGST @ 2.5%: ${inr(summary.cgst)}',
      'SGST @ 2.5%: ${inr(summary.sgst)}',
      '${_platformFeeLabel(summary.platformFee)}: ${inr(summary.platformFee)}',
      'GST on Platform Fee @ 18%: ${inr(summary.feeGst)}',
      'GRAND TOTAL: ${inr(summary.grandTotal)}',
      'Amount in words: Rupees ${_numberWords(summary.grandTotal)} Only',
      'Status: ${_paymentStamp(data)}',
      'Computer-generated invoice. Verify legal and tax identity details before production use.',
    ].join('\n');
  }

  Future<void> _copy() async {
    try {
      await Clipboard.setData(ClipboardData(text: _invoiceText()));
      if (mounted) showAppMessage(context, 'Invoice details copied');
    } catch (_) {
      if (mounted) showAppMessage(context, 'Could not copy invoice details');
    }
  }

  Future<Uint8List> _pdfBytes() => InvoicePdfService.build(
        widget.data,
        thermal: _thermal,
      );

  Future<void> _download() async {
    if (_busy) return;
    setState(() => _saving = true);
    try {
      final bytes = await _pdfBytes();
      if (bytes.isEmpty) throw StateError('Generated invoice PDF is empty.');

      // Uses the same tested cross-platform exporter as Payouts. On Chrome /
      // Edge it triggers a real browser download; native targets use Save As.
      final savedName = await saveExportFile(
        name: _fileName,
        bytes: bytes,
        extension: 'pdf',
        mimeType: 'application/pdf',
      );

      if (!mounted) return;
      if (savedName == null || savedName.trim().isEmpty) {
        showAppMessage(context, 'Download cancelled');
      } else {
        showAppMessage(context, 'PDF download started: ${_fileName}.pdf');
      }
    } catch (error) {
      if (mounted) showAppMessage(context, 'Unable to download invoice PDF: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _print() async {
    if (_busy) return;
    setState(() => _printing = true);
    try {
      final bytes = await _pdfBytes();
      if (bytes.isEmpty) throw StateError('Generated invoice PDF is empty.');
      await Printing.layoutPdf(
        name: '${_fileName}.pdf',
        onLayout: (_) async => bytes,
      );
    } catch (error) {
      if (mounted) showAppMessage(context, 'Unable to open print preview: $error');
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    return PartnerScaffold(
      title: 'Tax Invoice',
      subtitle: '${data.invoiceNo} • Table ${data.tableId}',
      selectedTab: 3,
      headerBottomHeight: 48,
      headerBottom: _formatSelector(),
      actions: [
        IconButton(
          onPressed: _copy,
          tooltip: 'Copy invoice text',
          icon: const Icon(Icons.content_copy, color: Colors.white, size: 19),
        ),
      ],
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              children: [
                if (_thermal) _thermalInvoice(data) else _gstInvoice(data),
                const SizedBox(height: 13),
                const Text(
                  'GST Tax Invoice and 80mm thermal slip are available as PDF.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: OxroDineoutTheme.muted, fontSize: 10.5),
                ),
              ],
            ),
          ),
          _actionBar(),
        ],
      ),
    );
  }

  Widget _formatSelector() => Container(
        height: 42,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: OxroDineoutTheme.navy.withValues(alpha: .72),
          border: Border.all(color: const Color(0xFF60A5FA).withValues(alpha: .3)),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          children: [
            Expanded(child: _formatButton('GST Tax Invoice', false)),
            Expanded(child: _formatButton('80mm Thermal Slip', true)),
          ],
        ),
      );

  Widget _formatButton(String label, bool thermal) {
    final selected = _thermal == thermal;
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: _busy ? null : () => setState(() => _thermal = thermal),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
        decoration: BoxDecoration(
          gradient: selected ? OxroDineoutTheme.ctaGradient : null,
          borderRadius: BorderRadius.circular(24),
          boxShadow: selected
              ? const [BoxShadow(color: Color(0x22000000), blurRadius: 5, offset: Offset(0, 2))]
              : null,
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected ? Colors.white : const Color(0xFFBFDBFE),
            fontSize: 10.5,
            fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _gstInvoice(InvoiceData data) {
    final summary = data.summary;
    return SectionCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            decoration: const BoxDecoration(color: OxroDineoutTheme.navy),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 32,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(5)),
                  child: Image.asset('assets/images/oxro_app_logo.png', fit: BoxFit.contain),
                ),
                const SizedBox(width: 9),
                const Expanded(
                  child: Text('TAX INVOICE', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.1)),
                ),
                const Text('ORIGINAL FOR RECIPIENT', style: TextStyle(color: Color(0xFFBFDBFE), fontSize: 8.2, fontWeight: FontWeight.w800, letterSpacing: .3)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(15, 13, 15, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
                    Text('Royal Kitchens', style: TextStyle(color: OxroDineoutTheme.navyMid, fontSize: 16, fontWeight: FontWeight.w900)),
                    SizedBox(height: 3),
                    Text('42 Anna Salai, Teynampet, Chennai - 600018', style: TextStyle(color: OxroDineoutTheme.muted, fontSize: 9.5)),
                    SizedBox(height: 3),
                    Text('GSTIN: 33AABCR4821K1Z9 • SAC: 996331', style: TextStyle(color: OxroDineoutTheme.navyMid, fontSize: 9, fontWeight: FontWeight.w700)),
                    SizedBox(height: 2),
                    Text('FSSAI: 12423002001482 • State: TN (33)', style: TextStyle(color: OxroDineoutTheme.muted, fontSize: 9)),
                  ]),
                ),
                const SizedBox(width: 8),
                _paymentStatusPill(data),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
            child: Column(
              children: [
                Row(children: [
                  Expanded(child: _metaCell('INVOICE NO.', data.invoiceNo)),
                  Expanded(child: _metaCell('DATE & TIME', data.dateLabel, alignEnd: true)),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: _metaCell('BILLED TO', data.guestName)),
                  Expanded(child: _metaCell('TABLE & PAYMENT', 'Table ${data.tableId} • ${data.paymentMode}', alignEnd: true)),
                ]),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('${data.guests} Guests • State: Tamil Nadu (33)', style: const TextStyle(fontSize: 9.5, color: OxroDineoutTheme.muted)),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(13, 12, 13, 12),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                  decoration: const BoxDecoration(color: OxroDineoutTheme.paleBlue),
                  child: const Row(children: [
                    Expanded(flex: 6, child: Text('PARTICULARS', style: TextStyle(color: OxroDineoutTheme.navyMid, fontSize: 8.5, fontWeight: FontWeight.w900))),
                    Expanded(child: Text('QTY', textAlign: TextAlign.center, style: TextStyle(color: OxroDineoutTheme.navyMid, fontSize: 8.5, fontWeight: FontWeight.w900))),
                    Expanded(flex: 2, child: Text('RATE', textAlign: TextAlign.right, style: TextStyle(color: OxroDineoutTheme.navyMid, fontSize: 8.5, fontWeight: FontWeight.w900))),
                    Expanded(flex: 2, child: Text('AMT', textAlign: TextAlign.right, style: TextStyle(color: OxroDineoutTheme.navyMid, fontSize: 8.5, fontWeight: FontWeight.w900))),
                  ]),
                ),
                if (data.items.isNotEmpty)
                  ...data.items.map(_gstItemRow)
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(data.itemsSummary ?? 'Item details unavailable', style: const TextStyle(color: OxroDineoutTheme.muted, fontSize: 10.5)),
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(15, 12, 15, 12),
            decoration: const BoxDecoration(color: Color(0xFFF7F9FD), border: Border(top: BorderSide(color: OxroDineoutTheme.border, style: BorderStyle.solid))),
            child: Column(children: [
              _InvoiceRow('Regular Menu Total', inr(summary.regularTotal), muted: true),
              _InvoiceRow('Menu & Dine-Out Discount (15%)', '−${inr(summary.totalSavings)}', green: true),
              _InvoiceRow('Taxable Food Value', inr(summary.taxable), strong: true),
              _InvoiceRow('CGST @ 2.5%', '+${inr(summary.cgst)}', muted: true),
              _InvoiceRow('SGST @ 2.5%', '+${inr(summary.sgst)}', muted: true),
              _InvoiceRow(_platformFeeLabel(summary.platformFee), summary.platformFee == 0 ? '₹0' : '+${inr(summary.platformFee)}', muted: true),
              _InvoiceRow('GST on Platform Fee @ 18%', summary.feeGst == 0 ? '₹0' : '+${inr(summary.feeGst)}', muted: true),
              const Divider(height: 17, thickness: 1.3, color: OxroDineoutTheme.navyMid),
              Row(children: [
                const Expanded(child: Text('GRAND TOTAL (INR)', style: TextStyle(color: OxroDineoutTheme.navyMid, fontSize: 12, fontWeight: FontWeight.w900))),
                Text(inr(summary.grandTotal), style: const TextStyle(color: OxroDineoutTheme.navyMid, fontSize: 19, fontWeight: FontWeight.w900)),
              ]),
              const SizedBox(height: 7),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Amount in words: Rupees ${_numberWords(summary.grandTotal)} Only', style: const TextStyle(color: OxroDineoutTheme.muted, fontSize: 9.5, fontStyle: FontStyle.italic)),
              ),
            ]),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(15, 11, 15, 13),
            child: Text('Computer-generated GST Tax Invoice • No signature required. Restaurant legal and tax identity details must be verified before production use.', style: TextStyle(color: OxroDineoutTheme.muted, fontSize: 9, height: 1.35)),
          ),
        ],
      ),
    );
  }

  Widget _thermalInvoice(InvoiceData data) {
    final summary = data.summary;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: SectionCard(
          padding: const EdgeInsets.fromLTRB(15, 14, 15, 15),
          child: DefaultTextStyle(
            style: const TextStyle(fontFamily: 'monospace', color: Color(0xFF111111), fontSize: 10.5),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/oxro_app_logo_mono.png',
                      width: 40,
                      height: 40,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const SizedBox(width: 40, height: 40, child: Center(child: Text('OXRO', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w900)))),
                    ),
                    const SizedBox(width: 9),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ROYAL KITCHENS', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: .25)),
                          SizedBox(height: 3),
                          Text('42 Anna Salai, Teynampet, Chennai - 600018', textAlign: TextAlign.left, style: TextStyle(fontSize: 8.1, color: Color(0xFF555555))),
                          Text('GSTIN: 33AABCR4821K1Z9', style: TextStyle(fontSize: 8.1, color: Color(0xFF555555))),
                          Text('FSSAI: 12423002001482 • SAC: 996331', style: TextStyle(fontSize: 7.8, color: Color(0xFF555555))),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                const _DashedDivider(),
                const SizedBox(height: 8),
                _thermalMeta('INVOICE', data.invoiceNo),
                _thermalMeta('TABLE', 'Table ${data.tableId} (${data.guests} Guests)'),
                _thermalMeta('DATE', data.dateLabel),
                _thermalMeta('GUEST', data.guestName),
                const SizedBox(height: 8),
                const _DashedDivider(),
                const SizedBox(height: 8),
                const Row(children: [
                  Expanded(child: Text('ITEM x QTY', style: TextStyle(fontSize: 9, color: const Color(0xFF555555), fontWeight: FontWeight.w900))),
                  Text('AMOUNT', style: TextStyle(fontSize: 9, color: const Color(0xFF555555), fontWeight: FontWeight.w900)),
                ]),
                const SizedBox(height: 5),
                if (data.items.isNotEmpty)
                  ...data.items.map(_thermalItemRow)
                else
                  Align(alignment: Alignment.centerLeft, child: Text(data.itemsSummary ?? 'Item details unavailable', style: const TextStyle(fontSize: 9.5))),
                const SizedBox(height: 8),
                const _DashedDivider(),
                const SizedBox(height: 8),
                _thermalTotal('REGULAR MENU TOTAL', inr(summary.regularTotal)),
                _thermalTotal('SAVINGS', '−${inr(summary.totalSavings)}'),
                _thermalTotal('TAXABLE VALUE', inr(summary.taxable)),
                _thermalTotal('CGST @ 2.5%', inr(summary.cgst)),
                _thermalTotal('SGST @ 2.5%', inr(summary.sgst)),
                _thermalTotal('OXRO PLATFORM FEE', inr(summary.platformFee)),
                _thermalTotal('FEE GST @ 18%', inr(summary.feeGst)),
                const SizedBox(height: 7),
                const _DashedDivider(),
                const SizedBox(height: 7),
                Row(children: [
                  const Expanded(child: Text('GRAND TOTAL', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900))),
                  Text(inr(summary.grandTotal), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
                ]),
                const SizedBox(height: 7),
                Align(alignment: Alignment.centerLeft, child: Text('Rupees ${_numberWords(summary.grandTotal)} Only', style: const TextStyle(fontSize: 8.7, color: const Color(0xFF555555), fontStyle: FontStyle.italic))),
                const SizedBox(height: 9),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(border: Border.all(color: const Color(0xFF111111)), borderRadius: BorderRadius.circular(5)),
                  child: Text(_paymentStamp(data), textAlign: TextAlign.center, style: TextStyle(fontSize: 8.8, fontWeight: FontWeight.w900, color: const Color(0xFF111111))),
                ),
                const SizedBox(height: 8),
                const Text('*** TABLE COPY • THANK YOU ***', style: TextStyle(fontSize: 8.5, color: const Color(0xFF555555), fontWeight: FontWeight.w800)),
                const SizedBox(height: 3),
                const Text('Thank you for dining at Royal Kitchens!', textAlign: TextAlign.center, style: TextStyle(fontSize: 8.5, color: const Color(0xFF555555))),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _gstItemRow(OrderLine item) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        child: Row(children: [
          Expanded(flex: 6, child: Text(item.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: OxroDineoutTheme.navyMid, fontSize: 9.5, fontWeight: FontWeight.w600))),
          Expanded(child: Text('${item.qty}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 9.5))),
          Expanded(flex: 2, child: Text(inr(item.rate), textAlign: TextAlign.right, style: const TextStyle(fontSize: 9.2))),
          Expanded(flex: 2, child: Text(inr(item.total), textAlign: TextAlign.right, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w900))),
        ]),
      );

  Widget _thermalItemRow(OrderLine item) => Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Text('${item.qty}x ${item.name}', maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 9.5))),
          const SizedBox(width: 5),
          Text(inr(item.total), style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w900)),
        ]),
      );

  Widget _metaCell(String label, String value, {bool alignEnd = false}) => Column(
        crossAxisAlignment: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(label, textAlign: alignEnd ? TextAlign.right : TextAlign.left, style: const TextStyle(color: OxroDineoutTheme.muted, fontSize: 8, fontWeight: FontWeight.w800, letterSpacing: .5)),
          const SizedBox(height: 3),
          Text(value, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: alignEnd ? TextAlign.right : TextAlign.left, style: const TextStyle(color: OxroDineoutTheme.navyMid, fontSize: 9.5, fontWeight: FontWeight.w800)),
        ],
      );

  Widget _paymentStatusPill(InvoiceData data) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: (data.isPaid ? OxroDineoutTheme.green : const Color(0xFF9A6700)).withValues(alpha: .08),
          border: Border.all(color: (data.isPaid ? OxroDineoutTheme.green : const Color(0xFF9A6700)).withValues(alpha: .45)),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Text(data.isPaid ? 'PAID' : 'UNPAID', style: TextStyle(color: data.isPaid ? OxroDineoutTheme.green : const Color(0xFF946200), fontSize: 8.5, fontWeight: FontWeight.w900)),
      );

  Widget _thermalMeta(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 3),
        child: Row(children: [
          SizedBox(width: 55, child: Text('$label:', style: const TextStyle(fontSize: 8.8, color: Color(0xFF555555)))),
          Expanded(child: Text(value, textAlign: TextAlign.right, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800))),
        ]),
      );

  Widget _thermalTotal(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 8.8, color: Color(0xFF555555)))),
          Text(value, style: TextStyle(fontSize: 9.2, fontWeight: FontWeight.w800, color: const Color(0xFF111111))),
        ]),
      );

  Widget _actionBar() => Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: OxroDineoutTheme.border))),
        child: SafeArea(
          top: false,
          child: Row(children: [
            Expanded(
              child: SizedBox(
                height: 46,
                child: FilledButton.icon(
                  onPressed: _busy ? null : _print,
                  icon: _printing ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.print_outlined, size: 17),
                  label: Text(_printing ? 'Preparing…' : 'Print Bill', maxLines: 1, overflow: TextOverflow.ellipsis),
                  style: FilledButton.styleFrom(backgroundColor: OxroDineoutTheme.navyMid, foregroundColor: Colors.white, textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SizedBox(
                height: 46,
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : _download,
                  icon: _saving ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.download_outlined, size: 17),
                  label: Text(_saving ? 'Downloading…' : 'Download Bill', maxLines: 1, overflow: TextOverflow.ellipsis),
                  style: OutlinedButton.styleFrom(foregroundColor: OxroDineoutTheme.blue, side: const BorderSide(color: OxroDineoutTheme.blue), textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                ),
              ),
            ),
          ]),
        ),
      );
}

class _InvoiceRow extends StatelessWidget {
  const _InvoiceRow(this.label, this.value, {this.green = false, this.strong = false, this.muted = false});

  final String label;
  final String value;
  final bool green;
  final bool strong;
  final bool muted;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Expanded(child: Text(label, style: TextStyle(fontSize: 9.8, color: green ? OxroDineoutTheme.green : (muted ? OxroDineoutTheme.muted : OxroDineoutTheme.navyMid), fontWeight: strong ? FontWeight.w900 : FontWeight.w600))),
          const SizedBox(width: 8),
          Text(value, style: TextStyle(fontSize: 9.8, color: green ? OxroDineoutTheme.green : OxroDineoutTheme.navyMid, fontWeight: strong || green ? FontWeight.w900 : FontWeight.w700)),
        ]),
      );
}

class _DashedDivider extends StatelessWidget {
  const _DashedDivider();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final count = (constraints.maxWidth / 6).floor();
          return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: List.generate(count, (_) => Container(width: 3, height: 1, color: OxroDineoutTheme.border)));
        },
      );
}

String _platformFeeLabel(int fee) {
  if (fee == 0) return 'OXRO Platform Fee (Not Charged)';
  if (fee == 5) return 'OXRO Platform Fee (Flat ₹5)';
  return 'OXRO Platform Fee (Historical Record)';
}

String _numberWords(int value) {
  const ones = ['', 'One', 'Two', 'Three', 'Four', 'Five', 'Six', 'Seven', 'Eight', 'Nine', 'Ten', 'Eleven', 'Twelve', 'Thirteen', 'Fourteen', 'Fifteen', 'Sixteen', 'Seventeen', 'Eighteen', 'Nineteen'];
  const tens = ['', '', 'Twenty', 'Thirty', 'Forty', 'Fifty', 'Sixty', 'Seventy', 'Eighty', 'Ninety'];
  String two(int number) => number < 20 ? ones[number] : '${tens[number ~/ 10]}${number % 10 == 0 ? '' : ' ${ones[number % 10]}'}';
  String underThousand(int number) {
    final parts = <String>[];
    if (number >= 100) {
      parts.add('${ones[number ~/ 100]} Hundred');
      number %= 100;
    }
    if (number > 0) parts.add(two(number));
    return parts.join(' ');
  }

  if (value <= 0) return 'Zero';
  var remaining = value;
  final parts = <String>[];
  if (remaining >= 100000) {
    parts.add('${underThousand(remaining ~/ 100000)} Lakh');
    remaining %= 100000;
  }
  if (remaining >= 1000) {
    parts.add('${underThousand(remaining ~/ 1000)} Thousand');
    remaining %= 1000;
  }
  if (remaining > 0) parts.add(underThousand(remaining));
  return parts.join(' ');
}
