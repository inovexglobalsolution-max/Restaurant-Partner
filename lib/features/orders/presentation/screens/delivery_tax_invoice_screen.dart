import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';

import '../../../analytics/services/export_file_saver.dart';
import '../../../../partner_port/navigation.dart';
import '../../../../partner_port/theme.dart' as partner_theme;
import '../../data/delivery_order_store.dart';
import '../../services/delivery_order_invoice_pdf_service.dart';
import '../widgets/delivery_order_widgets.dart';

class DeliveryTaxInvoiceScreen extends StatefulWidget {
  const DeliveryTaxInvoiceScreen({super.key, required this.orderId});

  final String orderId;

  @override
  State<DeliveryTaxInvoiceScreen> createState() => _DeliveryTaxInvoiceScreenState();
}

class _DeliveryTaxInvoiceScreenState extends State<DeliveryTaxInvoiceScreen> {
  bool _thermal = false;
  bool _working = false;

  String _amountInWords(int value) {
    const ones = [
      'Zero', 'One', 'Two', 'Three', 'Four', 'Five', 'Six', 'Seven',
      'Eight', 'Nine', 'Ten', 'Eleven', 'Twelve', 'Thirteen', 'Fourteen',
      'Fifteen', 'Sixteen', 'Seventeen', 'Eighteen', 'Nineteen',
    ];
    const tens = [
      '', '', 'Twenty', 'Thirty', 'Forty', 'Fifty', 'Sixty',
      'Seventy', 'Eighty', 'Ninety',
    ];
    String twoDigits(int number) => number < 20
        ? ones[number]
        : '${tens[number ~/ 10]}${number % 10 == 0 ? '' : ' ${ones[number % 10]}'}';
    String underThousand(int number) {
      final parts = <String>[];
      if (number >= 100) {
        parts.add('${ones[number ~/ 100]} Hundred');
        number %= 100;
      }
      if (number > 0) parts.add(twoDigits(number));
      return parts.join(' ');
    }
    if (value >= 100000) {
      final lakh = value ~/ 100000;
      final remainder = value % 100000;
      final thousands = remainder ~/ 1000;
      final units = remainder % 1000;
      return [
        '${underThousand(lakh)} Lakh',
        if (thousands > 0) '${underThousand(thousands)} Thousand',
        if (units > 0) underThousand(units),
      ].join(' ');
    }
    if (value >= 1000) {
      return '${underThousand(value ~/ 1000)} Thousand${value % 1000 == 0 ? '' : ' ${underThousand(value % 1000)}'}';
    }
    return underThousand(value);
  }

  Future<void> _copyInvoice(DeliveryOrderRecord order) async {
    final lines = <String>[
      'ROYAL KITCHENS — TAX INVOICE',
      'Invoice: ${order.invoiceNumber}',
      'Order: ${order.id}',
      'Date: ${order.invoiceDate}',
      'Customer: ${order.customerName}',
      ...order.items.map((item) => '${item.quantity} x ${item.name} — ${item.lineTotal == null ? 'Rate unavailable' : orderMoney(item.lineTotal!)}'),
      'Grand Total: ${orderMoney(order.invoiceTotal ?? order.displayAmount)}',
    ];
    await Clipboard.setData(ClipboardData(text: lines.join('\n')));
    if (mounted) showDeliveryOrderMessage(context, 'Invoice details copied');
  }

  Future<void> _printInvoice(DeliveryOrderRecord order) async {
    if (_working) return;
    setState(() => _working = true);
    try {
      final isThermal = _thermal;
      final bytes = await DeliveryOrderInvoicePdfService.build(order, thermal: isThermal);
      await Printing.layoutPdf(
        name: isThermal
            ? '${order.invoiceNumber}_80mm_Thermal_Bill.pdf'
            : '${order.invoiceNumber}_Tax_Invoice.pdf',
        onLayout: (_) async => bytes,
      );
    } catch (error) {
      if (mounted) showDeliveryOrderMessage(context, 'Unable to open print preview: $error');
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _downloadInvoice(DeliveryOrderRecord order) async {
    if (_working) return;
    setState(() => _working = true);
    try {
      final isThermal = _thermal;
      final bytes = await DeliveryOrderInvoicePdfService.build(order, thermal: isThermal);
      final fileName = isThermal
          ? '${order.invoiceNumber}_80mm_Thermal_Bill'
          : '${order.invoiceNumber}_Tax_Invoice';
      final path = await saveExportFile(
        name: fileName,
        bytes: bytes,
        extension: 'pdf',
        mimeType: 'application/pdf',
      );
      if (mounted) {
        showDeliveryOrderMessage(
          context,
          path == null
              ? 'Save cancelled'
              : (isThermal ? '80mm thermal bill download started' : 'Tax invoice PDF download started'),
        );
      }
    } catch (error) {
      if (mounted) showDeliveryOrderMessage(context, 'Unable to save invoice: $error');
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<DeliveryOrdersStore>();
    final order = store.orderById(widget.orderId);
    if (order == null) {
      return Scaffold(
        backgroundColor: DeliveryOrderColors.background,
        appBar: AppBar(title: const Text('Tax Invoice')),
        body: const Center(child: Text('Order record was not found')),
      );
    }

    return Scaffold(
      backgroundColor: DeliveryOrderColors.background,
      body: Column(
        children: [
          DeliveryOrderPageHeader(
            title: 'Tax Invoice',
            subtitle: '${order.invoiceNumber}  •  ${order.id}',
            trailing: IconButton(
              tooltip: 'Copy invoice details',
              onPressed: () => _copyInvoice(order),
              icon: const Icon(Icons.copy_rounded, color: Colors.white, size: 19),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
              children: [
                _formatSelector(),
                const SizedBox(height: 14),
                if (_thermal) _thermalInvoice(order) else _gstInvoice(order),
                const SizedBox(height: 12),
                if (!order.invoiceDetailsAvailable || order.itemSubtotal == null)
                  const DeliveryOrderCard(
                    margin: EdgeInsets.zero,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline_rounded, color: DeliveryOrderColors.amber),
                        SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            'This sample record does not contain item rates and a complete tax breakup. The recorded order amount is shown without inventing missing values.',
                            style: TextStyle(fontSize: 11, height: 1.4, color: DeliveryOrderColors.muted),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          _actionBar(order),
        ],
      ),
      bottomNavigationBar: partner_theme.OxroBottomNav(
        current: 'orders',
        onTap: (destination) => goPartnerDestination(context, destination),
      ),
    );
  }

  Widget _formatSelector() => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: DeliveryOrderColors.surfaceContainer,
      borderRadius: BorderRadius.circular(14),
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
      borderRadius: BorderRadius.circular(11),
      onTap: () => setState(() => _thermal = thermal),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 5),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
          boxShadow: selected ? const [BoxShadow(color: Color(0x100A2463), blurRadius: 6)] : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: orderHeadline(size: 10.5, color: selected ? DeliveryOrderColors.navy : DeliveryOrderColors.muted),
        ),
      ),
    );
  }

  Widget _gstInvoice(DeliveryOrderRecord order) => DeliveryOrderCard(
    margin: EdgeInsets.zero,
    padding: const EdgeInsets.all(17),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset('assets/images/oxro_app_logo.png', width: 42, height: 42, fit: BoxFit.contain),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ROYAL KITCHENS', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: DeliveryOrderColors.navy)),
                  SizedBox(height: 3),
                  Text('TAX INVOICE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.1, color: DeliveryOrderColors.blue)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 13),
        const Divider(height: 1),
        const SizedBox(height: 10),
        _invoiceMeta('Invoice No.', order.invoiceNumber),
        _invoiceMeta('Order ID', order.id),
        _invoiceMeta('Invoice Date', order.invoiceDate),
        _invoiceMeta('Billed To', order.customerName),
        if (order.customerPhone.isNotEmpty) _invoiceMeta('Phone', order.customerPhone),
        const SizedBox(height: 8),
        const Text('RESTAURANT DETAILS', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: DeliveryOrderColors.blue, letterSpacing: .7)),
        const SizedBox(height: 4),
        Text('42 Anna Salai, Teynampet, Chennai - 600018\nGSTIN: 33AABCR4821K1Z9\nFSSAI: 12423002001482  •  SAC: 996331', style: orderBody(size: 10, color: DeliveryOrderColors.muted)),
        const SizedBox(height: 13),
        const Divider(height: 1),
        const SizedBox(height: 10),
        const Text('ITEMIZED SUMMARY', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: DeliveryOrderColors.navy)),
        const SizedBox(height: 8),
        _itemTable(order),
        const SizedBox(height: 12),
        const Divider(height: 1),
        const SizedBox(height: 8),
        if (order.invoiceDetailsAvailable && order.itemSubtotal != null) ...[
          deliveryOrderMoneyRow('Item Subtotal', orderMoney(order.itemSubtotal!)),
          deliveryOrderMoneyRow('Packaging Charges', orderMoney(order.packagingCharges)),
          deliveryOrderMoneyRow('Taxable Value', orderMoney(order.taxableValue!)),
          deliveryOrderMoneyRow('GST (5%)', orderMoney(order.gstTotal!)),
          deliveryOrderMoneyRow('  CGST (2.5%)', orderMoney(order.cgst!)),
          deliveryOrderMoneyRow('  SGST (2.5%)', orderMoney(order.sgst!)),
          deliveryOrderMoneyRow('OXRO Platform Fee (15%)', orderMoney(order.platformFee!)),
          deliveryOrderMoneyRow('Platform Fee GST (18%)', orderMoney(order.platformFeeGst!)),
        ] else ...[
          deliveryOrderMoneyRow('Recorded Order Amount', orderMoney(order.displayAmount)),
        ],
        const SizedBox(height: 7),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: const Color(0xFFEAF2FF), borderRadius: BorderRadius.circular(11)),
          child: deliveryOrderMoneyRow(
            'GRAND TOTAL',
            orderMoney(order.invoiceTotal ?? order.displayAmount),
            strong: true,
            valueColor: DeliveryOrderColors.blue,
          ),
        ),
        const SizedBox(height: 10),
        _invoiceMeta('Payment Method', order.paymentLabel),
        const SizedBox(height: 10),
        Center(child: Text('Amount in words: Rupees ${_amountInWords(order.invoiceTotal ?? order.displayAmount)} Only', textAlign: TextAlign.center, style: const TextStyle(fontSize: 8.5, color: DeliveryOrderColors.muted))),
        const SizedBox(height: 5),
        const Center(child: Text('For Royal Kitchens • Authorized Signatory', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: DeliveryOrderColors.muted))),
        const SizedBox(height: 5),
        const Center(child: Text('Thank you for choosing Royal Kitchens', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: DeliveryOrderColors.muted))),
      ],
    ),
  );

  Widget _itemTable(DeliveryOrderRecord order) => Column(
    children: [
      Container(
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 6),
        decoration: BoxDecoration(color: DeliveryOrderColors.surfaceLow, borderRadius: BorderRadius.circular(7)),
        child: const Row(children: [
          Expanded(flex: 5, child: Text('PARTICULARS', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w900))),
          Expanded(flex: 1, child: Text('QTY', textAlign: TextAlign.center, style: TextStyle(fontSize: 8, fontWeight: FontWeight.w900))),
          Expanded(flex: 2, child: Text('RATE', textAlign: TextAlign.end, style: TextStyle(fontSize: 8, fontWeight: FontWeight.w900))),
          Expanded(flex: 2, child: Text('AMOUNT', textAlign: TextAlign.end, style: TextStyle(fontSize: 8, fontWeight: FontWeight.w900))),
        ]),
      ),
      for (final item in order.items)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
          child: Row(children: [
            Expanded(flex: 5, child: Text(item.name, style: orderBody(size: 10, color: DeliveryOrderColors.ink))),
            Expanded(flex: 1, child: Text('${item.quantity}', textAlign: TextAlign.center, style: orderBody(size: 10))),
            Expanded(flex: 2, child: Text(item.rate == null ? '—' : orderMoney(item.rate!), textAlign: TextAlign.end, style: orderBody(size: 9))),
            Expanded(flex: 2, child: Text(item.lineTotal == null ? '—' : orderMoney(item.lineTotal!), textAlign: TextAlign.end, style: orderHeadline(size: 9))),
          ]),
        ),
    ],
  );

  Widget _thermalInvoice(DeliveryOrderRecord order) => Center(
    child: Container(
      width: 300,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(color: Colors.white, border: Border.all(color: const Color(0xFFBDBDBD)), boxShadow: const [BoxShadow(color: Color(0x10000000), blurRadius: 9)]),
      child: DefaultTextStyle(
        style: const TextStyle(fontFamily: 'monospace', color: Colors.black),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset('assets/images/oxro_app_logo_mono.png', width: 38, height: 38, fit: BoxFit.contain),
              const SizedBox(width: 9),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ROYAL KITCHENS', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Colors.black)),
                    Text('TAX INVOICE • CUSTOMER COPY', style: TextStyle(fontSize: 7.5, fontWeight: FontWeight.w800, color: Colors.black)),
                    SizedBox(height: 2),
                    Text('42 Anna Salai, Teynampet, Chennai - 600018', style: TextStyle(fontSize: 6.4, color: Color(0xFF555555))),
                    Text('GSTIN: 33AABCR4821K1Z9 • FSSAI: 12423002001482', style: TextStyle(fontSize: 5.9, color: Color(0xFF555555))),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Divider(height: 1, color: Color(0xFF777777)),
          const SizedBox(height: 7),
          Text('${order.invoiceNumber}  |  ${order.invoiceDate}', style: const TextStyle(fontSize: 7.5, color: Colors.black)),
          Text('Order: ${order.id}', style: const TextStyle(fontSize: 7.5, color: Colors.black)),
          Text('Customer: ${order.customerName}', style: const TextStyle(fontSize: 7.5, color: Colors.black)),
          Text('Rider: ${order.riderName}', style: const TextStyle(fontSize: 7.5, color: Colors.black)),
          const SizedBox(height: 8),
          const Divider(height: 1, color: DeliveryOrderColors.mutedLight),
          for (final item in order.items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(children: [
                Expanded(child: Text('${item.quantity} x ${item.name}', style: const TextStyle(fontFamily: 'monospace', fontSize: 8, color: Colors.black))),
                Text(item.lineTotal == null ? '—' : orderMoney(item.lineTotal!), style: const TextStyle(fontFamily: 'monospace', fontSize: 8, fontWeight: FontWeight.w800, color: Colors.black)),
              ]),
            ),
          const Divider(height: 1, color: Color(0xFF777777)),
          const SizedBox(height: 7),
          if (order.itemSubtotal != null) ...[
            _thermalMoneyRow('Item Subtotal', orderMoney(order.itemSubtotal!)),
            _thermalMoneyRow('Packaging', orderMoney(order.packagingCharges)),
            _thermalMoneyRow('GST 5%', orderMoney(order.gstTotal!)),
            _thermalMoneyRow('Platform Fee', orderMoney(order.platformFee!)),
            _thermalMoneyRow('Fee GST 18%', orderMoney(order.platformFeeGst!)),
          ] else _thermalMoneyRow('Recorded Amount', orderMoney(order.displayAmount)),
          const Divider(height: 1, color: Color(0xFF777777)),
          const SizedBox(height: 7),
          _thermalMoneyRow('TOTAL', orderMoney(order.invoiceTotal ?? order.displayAmount), strong: true),
          const SizedBox(height: 10),
          Text('Payment: ${order.paymentLabel}', style: const TextStyle(fontSize: 7.5, color: Colors.black)),
          const SizedBox(height: 9),
          const Text('THANK YOU!', textAlign: TextAlign.center, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.black)),
        ],
      ),
      ),
    ),
  );

  Widget _thermalMoneyRow(String label, String value, {bool strong = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Expanded(child: Text(label, style: TextStyle(fontFamily: 'monospace', fontSize: strong ? 8.5 : 7.5, color: Colors.black, fontWeight: strong ? FontWeight.w900 : FontWeight.w500))),
        Text(value, style: TextStyle(fontFamily: 'monospace', fontSize: strong ? 9.5 : 7.5, color: Colors.black, fontWeight: FontWeight.w900)),
      ],
    ),
  );

  Widget _invoiceMeta(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(children: [
      SizedBox(width: 105, child: Text(label, style: orderBody(size: 9))),
      const Text(':  ', style: TextStyle(fontSize: 9)),
      Expanded(child: Text(value, style: orderHeadline(size: 9.5, weight: FontWeight.w700))),
    ]),
  );

  Widget _actionBar(DeliveryOrderRecord order) => Container(
    padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
    decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: DeliveryOrderColors.border))),
    child: SafeArea(
      top: false,
      child: Row(children: [
        DeliveryOrderSecondaryButton(
          label: _thermal ? 'Print 80mm' : 'Print Bill',
          icon: Icons.print_outlined,
          expand: true,
          onPressed: _working ? null : () => _printInvoice(order),
        ),
        const SizedBox(width: 9),
        DeliveryOrderPrimaryButton(
          label: _working
              ? 'Preparing…'
              : (_thermal ? 'Download 80mm PDF' : 'Download PDF'),
          icon: Icons.download_rounded,
          expand: true,
          onPressed: _working ? null : () => _downloadInvoice(order),
        ),
      ]),
    ),
  );
}
