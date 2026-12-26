import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/dineout_models.dart';
import '../../state/dineout_store.dart';
import '../../theme/oxro_dineout_theme.dart';
import '../../widgets/dineout_widgets.dart';
import 'package:restaurant_partner/app/router/oxro_page_route.dart';
import 'tax_invoice_screen.dart';

/// Dine-Out billing is a bill-preview + payment-request flow only.
/// The restaurant sends the bill to the guest; this screen does not collect,
/// verify, or mark a payment as received.
class DineOutBillScreen extends StatelessWidget {
  const DineOutBillScreen({super.key, required this.tableId});

  final String tableId;

  @override
  Widget build(BuildContext context) => Consumer<DineOutStore>(
        builder: (context, store, _) {
          final order = store.orderByTable(tableId);
          if (order == null) {
            return PartnerScaffold(
              title: 'Bill Request',
              subtitle: 'Table $tableId',
              selectedTab: 3,
              body: const Center(child: Text('No active bill found for this table.')),
            );
          }

          final summary = store.calculateBill(order);
          final invoice = store.invoiceForOrder(
            order,
            summary,
            order.paymentRequested ? 'Payment Request Sent' : 'Payment Request',
          );

          return PartnerScaffold(
            title: 'Table $tableId • Bill',
            subtitle: '${order.guestName} • ${order.guests} Guests',
            selectedTab: 3,
            headerBottomHeight: 58,
            headerBottom: _BillHeaderSummary(
              total: summary.grandTotal,
              offerApplied: order.offerApplied,
            ),
            actions: [
              TextButton.icon(
                onPressed: () => pushScreen(context, TaxInvoiceScreen(data: invoice)),
                icon: const Icon(Icons.receipt_long, size: 17, color: Colors.white),
                label: const Text(
                  'Invoice',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                ),
              ),
            ],
            body: ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
              children: [
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(child: SectionHeading('Itemized Summary')),
                          Text(
                            '${order.source} • ${order.items.length} items',
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: OxroDineoutTheme.blue,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 11),
                      if (order.items.isEmpty)
                        const Text(
                          'No dishes have been added to this table yet.',
                          style: TextStyle(color: OxroDineoutTheme.muted, fontSize: 12),
                        )
                      else
                        ...order.items.map((item) => _BillDishRow(item: item)),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
                        decoration: BoxDecoration(
                          color: OxroDineoutTheme.paleBlue,
                          border: Border.all(color: const Color(0xFFBFDBFE)),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.local_offer_outlined,
                              color: OxroDineoutTheme.blue,
                              size: 19,
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'OXRO Dine-Out 15% Off',
                                    style: TextStyle(
                                      color: OxroDineoutTheme.blue,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12,
                                    ),
                                  ),
                                  Text(
                                    'Offer applied to the discounted food subtotal',
                                    style: TextStyle(
                                      color: OxroDineoutTheme.muted,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: () => store.toggleOfferApplied(order.tableId),
                              child: Text(order.offerApplied ? 'Applied ✓' : 'Apply'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      _BillRow('Regular Menu Total', inr(summary.regularTotal), muted: true, struck: true),
                      _BillRow('Menu Discount Savings', '−${inr(summary.menuSavings)}', green: true),
                      _BillRow('Food Subtotal', inr(summary.subtotal), strong: true),
                      if (order.offerApplied)
                        _BillRow('Dine-Out Offer (15%)', '−${inr(summary.offerDiscount)}', green: true),
                      const Divider(height: 19),
                      _BillRow('Taxable Food Value', inr(summary.taxable), strong: true),
                      _BillRow('Restaurant GST (5%)', '+${inr(summary.gst)}'),
                      _BillRow('  CGST (2.5%)', '+${inr(summary.cgst)}', muted: true),
                      _BillRow('  SGST (2.5%)', '+${inr(summary.sgst)}', muted: true),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          border: Border.all(color: OxroDineoutTheme.border),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            _BillRow(
                              'OXRO Platform Fee (Flat ₹5)',
                              '+${inr(summary.platformFee)}',
                            ),
                            _BillRow(
                              'GST on Platform Fee (18%)',
                              '+${inr(summary.feeGst)}',
                              muted: true,
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 22),
                      _BillRow(
                        'Grand Total (Customer Bill)',
                        inr(summary.grandTotal),
                        strong: true,
                        large: true,
                      ),
                      _BillRow(
                        'Total Customer Savings',
                        '${inr(summary.totalSavings)} saved',
                        green: true,
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: () => pushScreen(context, TaxInvoiceScreen(data: invoice)),
                        icon: const Icon(Icons.print_outlined),
                        label: const Text('Print / Download Bill'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 13),
                if (order.paymentRequested) ...[
                  SectionCard(
                    child: Row(
                      children: [
                        const Icon(Icons.send_rounded, color: OxroDineoutTheme.blue),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Payment request sent',
                                style: TextStyle(
                                  color: OxroDineoutTheme.navyMid,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                'Waiting for ${order.guestName} to pay ${inr(summary.grandTotal)}.',
                                style: const TextStyle(
                                  color: OxroDineoutTheme.muted,
                                  fontSize: 10.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const StatusPill('Pending', kind: 'amber'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: order.items.isEmpty || order.paymentRequested
                        ? null
                        : () {
                            store.requestPayment(order.tableId);
                            showAppMessage(
                              context,
                              'Payment request sent to ${order.guestName}',
                            );
                          },
                    icon: Icon(
                      order.paymentRequested ? Icons.check_circle_outline : Icons.send_rounded,
                      size: 17,
                    ),
                    label: Text(
                      order.items.isEmpty
                          ? 'Add Dishes Before Sending Request'
                          : order.paymentRequested
                              ? 'Payment Request Sent'
                              : 'Send Payment Request (${inr(summary.grandTotal)})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: OxroDineoutTheme.navyMid,
                      side: const BorderSide(color: OxroDineoutTheme.navyMid, width: 1.2),
                      minimumSize: const Size(0, 48),
                      textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'The request is sent to the guest. Payment confirmation is handled separately.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: OxroDineoutTheme.muted, fontSize: 10.5),
                ),
              ],
            ),
          );
        },
      );
}

class _BillHeaderSummary extends StatelessWidget {
  const _BillHeaderSummary({required this.total, required this.offerApplied});

  final int total;
  final bool offerApplied;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: OxroDineoutTheme.navy.withValues(alpha: .56),
          border: Border.all(color: const Color(0xFF60A5FA).withValues(alpha: .28)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PAYABLE TOTAL',
                    style: TextStyle(
                      color: Color(0xFF93C5FD),
                      fontSize: 9.5,
                      letterSpacing: .9,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 2),
                ],
              ),
            ),
            Text(
              inr(total),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 23,
                height: 1.1,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(width: 9),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .10),
                border: Border.all(color: Colors.white24),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Text(
                offerApplied ? '15% Off' : 'Standard',
                style: const TextStyle(
                  color: Color(0xFFE0F2FE),
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      );
}

class _BillDishRow extends StatelessWidget {
  const _BillDishRow({required this.item});

  final OrderLine item;

  @override
  Widget build(BuildContext context) {
    final oldTotal = item.regularTotal;
    final asset = _dishAsset(item);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 52,
              height: 52,
              child: asset == null
                  ? Container(
                      color: OxroDineoutTheme.paleBlue,
                      child: Icon(
                        item.veg ? Icons.eco : Icons.restaurant,
                        color: item.veg ? OxroDineoutTheme.green : OxroDineoutTheme.red,
                      ),
                    )
                  : Image.asset(
                      asset,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: OxroDineoutTheme.paleBlue,
                        child: const Icon(Icons.restaurant),
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.circle, size: 8, color: item.veg ? OxroDineoutTheme.green : OxroDineoutTheme.red),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        '${item.qty}x ${item.name}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: OxroDineoutTheme.navyMid,
                          fontWeight: FontWeight.w800,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${inr(item.regularRate)}  ${inr(item.rate)} × ${item.qty}',
                  style: const TextStyle(color: OxroDineoutTheme.muted, fontSize: 10.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                inr(item.total),
                style: const TextStyle(
                  color: OxroDineoutTheme.navyMid,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                ),
              ),
              if (oldTotal > item.total)
                Text(
                  inr(oldTotal),
                  style: const TextStyle(
                    color: OxroDineoutTheme.muted,
                    fontSize: 9.5,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String? _dishAsset(OrderLine item) {
    final name = item.name.toLowerCase();
    if (name.contains('biryani')) return 'assets/images/dineout/oxro_biryani.png';
    if (name.contains('naan')) return 'assets/images/dineout/oxro_butter_naan.jpg';
    if (name.contains('paneer')) return 'assets/images/dineout/oxro_paneer_tikka.jpg';
    if (name.contains('soda') || name.contains('lime')) return 'assets/images/dineout/drink.png';
    if (name.contains('chicken')) return 'assets/images/dineout/chicken.png';
    return null;
  }
}

class _BillRow extends StatelessWidget {
  const _BillRow(
    this.label,
    this.value, {
    this.green = false,
    this.muted = false,
    this.strong = false,
    this.large = false,
    this.struck = false,
  });

  final String label;
  final String value;
  final bool green;
  final bool muted;
  final bool strong;
  final bool large;
  final bool struck;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: green
                      ? OxroDineoutTheme.green
                      : muted
                          ? OxroDineoutTheme.muted
                          : OxroDineoutTheme.navyMid,
                  fontSize: large ? 14 : 11.5,
                  fontWeight: strong ? FontWeight.w900 : FontWeight.w500,
                  decoration: struck ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
            Text(
              value,
              style: TextStyle(
                color: green ? OxroDineoutTheme.green : OxroDineoutTheme.navyMid,
                fontSize: large ? 19 : 11.5,
                fontWeight: strong ? FontWeight.w900 : FontWeight.w700,
              ),
            ),
          ],
        ),
      );
}
