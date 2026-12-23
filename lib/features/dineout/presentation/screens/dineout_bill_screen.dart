import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/dineout_models.dart';
import '../../state/dineout_store.dart';
import '../../theme/oxro_dineout_theme.dart';
import '../../widgets/dineout_widgets.dart';
import 'package:restaurant_partner/app/router/oxro_page_route.dart';
import 'tax_invoice_screen.dart';

class DineOutBillScreen extends StatelessWidget {
  const DineOutBillScreen({super.key, required this.tableId});
  final String tableId;

  @override
  Widget build(BuildContext context) => Consumer<DineOutStore>(builder: (context, store, _) {
    final order = store.orderByTable(tableId);
    if (order == null) return PartnerScaffold(title: 'Bill & Settle', body: const Center(child: Text('No active bill found for this table.')));
    final summary = store.calculateBill(order);
    return PartnerScaffold(
      title: 'Table $tableId \u2022 Bill', subtitle: '${order.guestName} \u2022 ${order.guests} Guests', selectedTab: 0,
      actions: [IconButton(onPressed: () => pushScreen(context, TaxInvoiceScreen(data: store.invoiceForOrder(order, summary, _paymentLabel(order.paymentMode)))), icon: const Icon(Icons.receipt_long, color: Colors.white), tooltip: 'Tax Invoice')],
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Current payable amount', style: TextStyle(color: Color(0xFFBFDBFE), fontSize: 11, fontWeight: FontWeight.w700)),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [Expanded(child: Text(inr(summary.grandTotal), style: const TextStyle(color: OxroDineoutTheme.navyMid, fontSize: 29, fontWeight: FontWeight.w900))), StatusPill(order.offerApplied ? '15% Dine-Out Applied' : 'Standard Bill')]),
          const SizedBox(height: 5), Text('Bill for ${order.guestName} \u2022 Table $tableId', style: const TextStyle(color: OxroDineoutTheme.muted, fontSize: 11.5)),
        ])),
        const SizedBox(height: 12),
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SectionHeading('Itemized Summary'), const SizedBox(height: 8),
          ...order.items.map((item) => Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(item.name, style: const TextStyle(color: OxroDineoutTheme.navyMid, fontWeight: FontWeight.w700, fontSize: 12)), Text('${item.qty} x\u2014 ${inr(item.rate)}', style: const TextStyle(color: OxroDineoutTheme.muted, fontSize: 10.5))])), Text(inr(item.total), style: const TextStyle(fontWeight: FontWeight.w800, color: OxroDineoutTheme.navyMid))]))),
          const Divider(height: 19),
          _BillRow('Regular menu total', inr(summary.regularTotal), muted: true),
          _BillRow('Menu savings', '- ${inr(summary.menuSavings)}', green: true),
          _BillRow('Subtotal', inr(summary.subtotal), strong: true),
          const SizedBox(height: 8),
          Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: OxroDineoutTheme.paleBlue, borderRadius: BorderRadius.circular(12)), child: Row(children: [const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Dine-Out Offer', style: TextStyle(color: OxroDineoutTheme.navyMid, fontWeight: FontWeight.w800, fontSize: 12)), Text('15% discount on menu subtotal', style: TextStyle(color: OxroDineoutTheme.muted, fontSize: 10.5))])), TextButton(onPressed: () { store.toggleOfferApplied(order.tableId); }, child: Text(order.offerApplied ? 'Applied \u2713' : 'Apply'))])),
          const SizedBox(height: 8),
          if (order.offerApplied) _BillRow('Dine-Out discount', '- ${inr(summary.offerDiscount)}', green: true),
          _BillRow('Taxable value', inr(summary.taxable)),
          _BillRow('GST on food (5%)', '+ ${inr(summary.gst)}'),
          const SizedBox(height: 8),
          Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: const Color(0xFFF5F6FA), borderRadius: BorderRadius.circular(12), border: Border.all(color: OxroDineoutTheme.border)), child: Column(children: [
            _BillRow(order.paymentMode == 'cash' ? 'OXRO Platform Fee (Cash \u2022 0%)' : 'OXRO Platform Fee (5%)', order.paymentMode == 'cash' ? '\u20B90' : '+ ${inr(summary.platformFee)}'),
            _BillRow('GST on platform fee (18%)', order.paymentMode == 'cash' ? '\u20B90' : '+ ${inr(summary.feeGst)}'),
          ])),
          const Divider(height: 23),
          _BillRow('Grand Total', inr(summary.grandTotal), strong: true, large: true),
          _BillRow('Total savings', inr(summary.totalSavings), green: true),
        ])),
        const SizedBox(height: 12),
        SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SectionHeading('Select Payment Method'), const SizedBox(height: 10),
          Row(children: [
            _PayOption(label: 'OXRO App', icon: Icons.phone_android, value: 'oxro', current: order.paymentMode, onTap: (v) => store.setPaymentMode(order.tableId, v)),
            const SizedBox(width: 7), _PayOption(label: 'UPI', icon: Icons.qr_code_2, value: 'upi', current: order.paymentMode, onTap: (v) => store.setPaymentMode(order.tableId, v)),
            const SizedBox(width: 7), _PayOption(label: 'Card', icon: Icons.credit_card, value: 'card', current: order.paymentMode, onTap: (v) => store.setPaymentMode(order.tableId, v)),
            const SizedBox(width: 7), _PayOption(label: 'Cash', icon: Icons.payments_outlined, value: 'cash', current: order.paymentMode, onTap: (v) => store.setPaymentMode(order.tableId, v)),
          ]),
          const SizedBox(height: 10),
          if (order.paymentMode == 'upi') const _InfoNote(text: 'UPI QR needs a configured restaurant UPI ID/payment gateway. No fake QR is shown in this demo.'),
          if (order.paymentMode == 'oxro') const _InfoNote(text: 'Guest pays inside the OXRO Customer App. Confirm only after payment status is verified.'),
          if (order.paymentMode == 'card') const _InfoNote(text: 'Collect payment on your POS terminal, then confirm settlement.'),
          if (order.paymentMode == 'cash') const _InfoNote(text: 'Collect cash at the counter. OXRO platform fee is set to 0% for cash payment.'),
        ])),
        const SizedBox(height: 13),
        if (order.paymentRequested) SectionCard(child: Row(children: [const Icon(Icons.send, color: OxroDineoutTheme.blue), const SizedBox(width: 9), Expanded(child: Text('Payment request sent to ${order.guestName} for ${inr(summary.grandTotal)}', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: OxroDineoutTheme.navyMid))), TextButton(onPressed: () => showAppMessage(context, 'Payment request resent (demo)'), child: const Text('Resend'))]))
        else OutlinedButton.icon(onPressed: () { store.requestPayment(order.tableId); showAppMessage(context, 'Payment request marked as sent (demo)'); }, icon: const Icon(Icons.send), label: Text('Send Payment Request (${inr(summary.grandTotal)})')),
        const SizedBox(height: 8),
        PrimaryAction(label: order.paymentMode == 'oxro' ? 'Mark Paid via OXRO App' : 'Confirm ${_paymentLabel(order.paymentMode)}', icon: Icons.verified, onPressed: () => _settle(context, store, order, order.paymentMode)),
        const SizedBox(height: 8),
        OutlinedButton.icon(onPressed: () => _settle(context, store, order, order.paymentMode == 'oxro' ? 'cash' : order.paymentMode), icon: const Icon(Icons.table_restaurant), label: Text('Mark Paid & Vacate $tableId')),
      ]),
    );
  });

  Future<void> _settle(BuildContext context, DineOutStore store, DiningOrder order, String mode) async {
    final summary = store.calculateBill(order, paymentMode: mode);
    final confirmed = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Confirm bill settlement?'),
      content: Text('Record ${inr(summary.grandTotal)} as paid and free table ${order.tableId}? This demo will move the bill to Dining History.'),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Confirm Paid'))],
    ));
    if (confirmed != true || !context.mounted) return;
    try {
      final data = store.settleOrder(order.tableId, mode);
      if (!context.mounted) return;
      replaceScreen(context, TaxInvoiceScreen(data: data));
    } catch (e) {
      showAppMessage(context, e.toString());
    }
  }

  static String _paymentLabel(String mode) => switch (mode) {
    'upi' => 'Paid at Counter \u2022 UPI', 'card' => 'Paid at Counter \u2022 Card', 'cash' => 'Paid at Counter \u2022 Cash', _ => 'Paid via OXRO App',
  };
}

class _BillRow extends StatelessWidget {
  const _BillRow(this.label, this.value, {this.green = false, this.muted = false, this.strong = false, this.large = false});
  final String label, value; final bool green, muted, strong, large;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(children: [Expanded(child: Text(label, style: TextStyle(color: green ? OxroDineoutTheme.green : muted ? OxroDineoutTheme.muted : OxroDineoutTheme.navyMid, fontSize: large ? 14 : 11.5, fontWeight: strong ? FontWeight.w900 : FontWeight.w500))), Text(value, style: TextStyle(color: green ? OxroDineoutTheme.green : OxroDineoutTheme.navyMid, fontSize: large ? 18 : 11.5, fontWeight: strong ? FontWeight.w900 : FontWeight.w700))]));
}

class _PayOption extends StatelessWidget {
  const _PayOption({required this.label, required this.icon, required this.value, required this.current, required this.onTap});
  final String label, value, current; final IconData icon; final ValueChanged<String> onTap;
  @override
  Widget build(BuildContext context) { final active = value == current; return Expanded(child: InkWell(onTap: () => onTap(value), borderRadius: BorderRadius.circular(12), child: Container(padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 2), decoration: BoxDecoration(color: active ? OxroDineoutTheme.paleBlue : const Color(0xFFF6F7FA), borderRadius: BorderRadius.circular(12), border: Border.all(color: active ? OxroDineoutTheme.blue : OxroDineoutTheme.border)), child: Column(children: [Icon(icon, color: active ? OxroDineoutTheme.blue : OxroDineoutTheme.muted, size: 20), const SizedBox(height: 4), Text(label, style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: active ? OxroDineoutTheme.blue : OxroDineoutTheme.muted))])))); }
}

class _InfoNote extends StatelessWidget {
  const _InfoNote({required this.text}); final String text;
  @override
  Widget build(BuildContext context) => Container(width: double.infinity, padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: OxroDineoutTheme.paleBlue, borderRadius: BorderRadius.circular(10)), child: Text(text, style: const TextStyle(color: OxroDineoutTheme.navyMid, fontSize: 10.5)));
}

