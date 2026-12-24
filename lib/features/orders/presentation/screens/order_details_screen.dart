import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/router/oxro_page_route.dart';
import '../../data/delivery_order_store.dart';
import '../widgets/delivery_order_widgets.dart';
import 'delivery_tax_invoice_screen.dart';
import '../../../../partner_port/navigation.dart';
import '../../../../partner_port/theme.dart' as partner_theme;

class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({super.key, required this.orderId});

  final String orderId;

  void _openInvoice(BuildContext context) {
    pushScreen(context, DeliveryTaxInvoiceScreen(orderId: orderId));
  }

  Future<void> _callCustomer(
    BuildContext context,
    DeliveryOrderRecord order,
  ) async {
    if (order.customerPhone.trim().isEmpty) {
      showDeliveryOrderMessage(context, 'Customer phone is not available in this sample order');
      return;
    }
    final uri = Uri.parse('tel:${order.customerPhone.replaceAll(' ', '')}');
    try {
      final opened = await launchUrl(uri);
      if (!opened && context.mounted) {
        showDeliveryOrderMessage(context, 'Unable to open the phone dialer');
      }
    } catch (_) {
      if (context.mounted) {
        showDeliveryOrderMessage(context, 'Unable to open the phone dialer');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<DeliveryOrdersStore>();
    final order = store.orderById(orderId);

    if (order == null) {
      return Scaffold(
        backgroundColor: DeliveryOrderColors.background,
        appBar: AppBar(title: const Text('Order Details')),
        body: Center(child: Text('Order $orderId was not found')),
      );
    }

    final statusText = switch (order.status) {
      DeliveryOrderStatus.newOrder => ('New Order • Awaiting Accept', order.statusSubtitle.isEmpty ? 'Confirm within 2 mins • ${order.prepMinutes} mins prep' : order.statusSubtitle),
      DeliveryOrderStatus.preparing => ('Preparing in Kitchen', order.statusSubtitle.isEmpty ? (order.riderEta.isEmpty ? 'Kitchen preparation in progress' : order.riderEta) : order.statusSubtitle),
      DeliveryOrderStatus.ready => ('Ready for Rider Handover', order.statusSubtitle.isEmpty ? (order.riderEta.isEmpty ? 'Waiting for rider pickup' : order.riderEta) : order.statusSubtitle),
      DeliveryOrderStatus.delivered => ('Order Delivered', order.statusSubtitle.isEmpty ? 'Order handover completed' : order.statusSubtitle),
      DeliveryOrderStatus.cancelled => ('Order Cancelled', order.statusSubtitle.isEmpty ? 'This order was declined or cancelled' : order.statusSubtitle),
    };
    final actionLabel = switch (order.status) {
      DeliveryOrderStatus.newOrder => 'Accept Order',
      DeliveryOrderStatus.preparing => 'Mark Order Ready',
      DeliveryOrderStatus.ready => 'Confirm Rider Handover',
      DeliveryOrderStatus.delivered => 'View Tax Invoice',
      DeliveryOrderStatus.cancelled => 'View Order Bill',
    };
    final actionIcon = switch (order.status) {
      DeliveryOrderStatus.newOrder => Icons.check_circle_outline,
      DeliveryOrderStatus.preparing => Icons.task_alt_rounded,
      DeliveryOrderStatus.ready => Icons.two_wheeler_rounded,
      DeliveryOrderStatus.delivered => Icons.receipt_long_rounded,
      DeliveryOrderStatus.cancelled => Icons.receipt_long_rounded,
    };

    return Scaffold(
      backgroundColor: DeliveryOrderColors.background,
      body: Column(
        children: [
          _header(context, order, statusText.$1, statusText.$2),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              children: [
                _customerCard(context, order),
                const SizedBox(height: 12),
                _dishesCard(order),
                const SizedBox(height: 12),
                _billSummary(order),
                const SizedBox(height: 12),
                _riderCard(order),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: DeliveryOrderColors.border)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  DeliveryOrderSecondaryButton(
                    label: 'Bill & Print',
                    icon: Icons.receipt_long_outlined,
                    expand: true,
                    onPressed: () => _openInvoice(context),
                    height: 46,
                  ),
                  const SizedBox(width: 9),
                  DeliveryOrderPrimaryButton(
                    label: actionLabel,
                    icon: actionIcon,
                    expand: true,
                    height: 46,
                    onPressed: () {
                      if (order.status == DeliveryOrderStatus.delivered ||
                          order.status == DeliveryOrderStatus.cancelled) {
                        _openInvoice(context);
                        return;
                      }
                      context.read<DeliveryOrdersStore>().advanceStatus(order.id);
                      final nextMessage = switch (order.status) {
                        DeliveryOrderStatus.newOrder => 'Order accepted — start preparing',
                        DeliveryOrderStatus.preparing => 'Marked ready for rider pickup',
                        DeliveryOrderStatus.ready => 'Order handed over to rider',
                        DeliveryOrderStatus.delivered => 'Order already delivered',
                        DeliveryOrderStatus.cancelled => 'Order is cancelled',
                      };
                      showDeliveryOrderMessage(context, nextMessage);
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: partner_theme.OxroBottomNav(
        current: 'orders',
        onTap: (destination) => goPartnerDestination(context, destination),
      ),
    );
  }

  Widget _header(
    BuildContext context,
    DeliveryOrderRecord order,
    String statusTitle,
    String statusSubtitle,
  ) => Container(
    padding: const EdgeInsets.fromLTRB(12, 6, 14, 14),
    decoration: const BoxDecoration(
      gradient: deliveryOrderHeaderGradient,
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      boxShadow: [
        BoxShadow(
          color: Color(0x260A2463),
          blurRadius: 12,
          offset: Offset(0, 4),
        ),
      ],
    ),
    child: SafeArea(
      bottom: false,
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Back to Orders',
                onPressed: () => Navigator.maybePop(context),
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'Order #${order.id}',
                      style: orderHeadline(size: 17, color: Colors.white),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${order.invoiceDate} • Delivery',
                      style: orderBody(size: 9.8, color: const Color(0xFFBFDBFE)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              InkWell(
                onTap: () => _openInvoice(context),
                borderRadius: BorderRadius.circular(22),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                  decoration: BoxDecoration(
                    color: const Color(0xFF071A43),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: const Color(0xFF3675BB)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.receipt_long, size: 14, color: Colors.white),
                      const SizedBox(width: 4),
                      Text('Bill', style: orderHeadline(size: 10, color: Colors.white)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              color: const Color(0xFF071A43),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF24579F)),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 17,
                  backgroundColor: Color(0xFF123D72),
                  child: Icon(Icons.notifications_active_outlined, size: 17, color: Color(0xFFBFDBFE)),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(statusTitle, style: orderHeadline(size: 11.5, color: Colors.white)),
                      Text(statusSubtitle, style: orderBody(size: 9.4, color: const Color(0xFFBFDBFE))),
                    ],
                  ),
                ),
                DeliveryOrderStatusBadge(
                  label: switch (order.status) {
                    DeliveryOrderStatus.newOrder => 'NEW',
                    DeliveryOrderStatus.preparing => 'PREP',
                    DeliveryOrderStatus.ready => 'READY',
                    DeliveryOrderStatus.delivered => 'DONE',
                    DeliveryOrderStatus.cancelled => 'CANCELLED',
                  },
                  kind: statusKindFor(order.status),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  String statusKindFor(DeliveryOrderStatus status) => switch (status) {
    DeliveryOrderStatus.newOrder => 'neutral',
    DeliveryOrderStatus.preparing => 'warning',
    DeliveryOrderStatus.ready => 'success',
    DeliveryOrderStatus.delivered => 'success',
    DeliveryOrderStatus.cancelled => 'danger',
  };

  Widget _customerCard(BuildContext context, DeliveryOrderRecord order) =>
      DeliveryOrderCard(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.all(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 19,
                  backgroundColor: DeliveryOrderColors.surfaceLow,
                  child: Icon(Icons.person_outline, color: DeliveryOrderColors.navyText, size: 20),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(order.customerName, style: orderHeadline(size: 12.5)),
                      Text(
                        order.customerPhone.isEmpty
                            ? 'Customer details from order'
                            : '${order.customerPhone} • Verified Customer',
                        style: orderBody(size: 9.8),
                      ),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => _callCustomer(context, order),
                  icon: const Icon(Icons.call_outlined, size: 14),
                  label: const Text('Call'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: DeliveryOrderColors.navyText,
                    side: const BorderSide(color: DeliveryOrderColors.border),
                    backgroundColor: DeliveryOrderColors.surfaceLow,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    minimumSize: const Size(0, 34),
                    shape: const StadiumBorder(),
                    textStyle: orderHeadline(size: 10, weight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: DeliveryOrderColors.surfaceLow,
                border: Border.all(color: DeliveryOrderColors.border),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.location_on_outlined, color: DeliveryOrderColors.blueBright, size: 17),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text('DELIVERY ADDRESS', style: orderHeadline(size: 8.7, color: DeliveryOrderColors.muted)),
                            if (order.distanceLabel.isNotEmpty) ...[
                              const SizedBox(width: 7),
                              Text(order.distanceLabel, style: orderHeadline(size: 9.2, color: DeliveryOrderColors.blueBright)),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          order.deliveryAddress.isEmpty
                              ? 'Delivery address is not included in this sample order.'
                              : order.deliveryAddress,
                          style: orderBody(size: 10.2, color: DeliveryOrderColors.ink, weight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (order.deliveryNote.isNotEmpty) ...[
              const SizedBox(height: 9),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E8),
                  border: Border.all(color: const Color(0xFFF3D48F)),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.sticky_note_2_outlined, color: Color(0xFF9A5B00), size: 16),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('COOKING & DELIVERY NOTE', style: orderHeadline(size: 8.5, color: const Color(0xFF9A5B00))),
                          const SizedBox(height: 3),
                          Text(order.deliveryNote, style: orderBody(size: 10, color: const Color(0xFF673B00), weight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      );

  Widget _dishesCard(DeliveryOrderRecord order) => DeliveryOrderCard(
    margin: EdgeInsets.zero,
    padding: EdgeInsets.zero,
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(13, 12, 13, 10),
          child: Row(
            children: [
              const Icon(Icons.restaurant_menu_rounded, size: 18, color: DeliveryOrderColors.navyText),
              const SizedBox(width: 7),
              Expanded(child: Text('Ordered Dishes', style: orderHeadline(size: 13))),
              DeliveryOrderStatusBadge(label: '${order.itemCount} Items'),
            ],
          ),
        ),
        const Divider(height: 1, color: DeliveryOrderColors.border),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 3, 12, 8),
          child: Column(
            children: order.items.map((item) => _dishRow(item)).toList(),
          ),
        ),
      ],
    ),
  );

  Widget _dishRow(DeliveryOrderItem item) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        deliveryOrderImage(item.imageAsset, size: 44, borderRadius: BorderRadius.circular(7)),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    item.isVegetarian ? Icons.crop_square : Icons.circle,
                    size: 11,
                    color: item.isVegetarian ? DeliveryOrderColors.green : DeliveryOrderColors.red,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${item.quantity}x ${item.name}',
                      style: orderHeadline(size: 11.2),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              if (item.description.isNotEmpty)
                Text(item.description, style: orderBody(size: 9.2), maxLines: 2, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              item.lineTotal == null ? '—' : orderMoney(item.lineTotal!),
              style: orderHeadline(size: 11.5),
            ),
            Text(
              item.rate == null ? 'rate unavailable' : '${orderMoney(item.rate!)} each',
              style: orderBody(size: 8.8),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _billSummary(DeliveryOrderRecord order) => DeliveryOrderCard(
    margin: EdgeInsets.zero,
    padding: EdgeInsets.zero,
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(13, 12, 13, 10),
          child: Row(
            children: [
              const Icon(Icons.payments_outlined, size: 18, color: DeliveryOrderColors.navyText),
              const SizedBox(width: 7),
              Expanded(child: Text('Payment & Bill Summary', style: orderHeadline(size: 13))),
              DeliveryOrderStatusBadge(
                label: order.paymentLabel,
                kind: order.paymentType == 'cod' ? 'warning' : 'success',
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: DeliveryOrderColors.border),
        Padding(
          padding: const EdgeInsets.fromLTRB(13, 9, 13, 12),
          child: Column(
            children: [
              if (order.itemSubtotal == null) ...[
                Text(
                  'The supplied history sample does not include item rates or a tax breakdown for this order.',
                  style: orderBody(size: 10.5),
                ),
                const SizedBox(height: 7),
                deliveryOrderMoneyRow('Recorded order amount', orderMoney(order.displayAmount), strong: true),
              ] else ...[
                deliveryOrderMoneyRow('Item Subtotal', orderMoney(order.itemSubtotal!)),
                deliveryOrderMoneyRow('Packaging Charges', '+${orderMoney(order.packagingCharges)}'),
                deliveryOrderMoneyRow('CGST (2.5%) + SGST (2.5%)', '+${orderMoney(order.gstTotal!)}'),
                deliveryOrderMoneyRow('OXRO Platform Fee (15%)', '+${orderMoney(order.platformFee!)}'),
                deliveryOrderMoneyRow('GST on Platform Fee (18%)', '+${orderMoney(order.platformFeeGst!)}'),
                const Divider(height: 16, color: DeliveryOrderColors.border),
                deliveryOrderMoneyRow('Customer Total', orderMoney(order.invoiceTotal!), strong: true, valueColor: DeliveryOrderColors.blueBright),
                const SizedBox(height: 5),
                deliveryOrderMoneyRow('Net Partner Settlement (after 15% fee)', orderMoney(order.netPartnerSettlement!), valueColor: DeliveryOrderColors.green),
              ],
            ],
          ),
        ),
      ],
    ),
  );

  Widget _riderCard(DeliveryOrderRecord order) => DeliveryOrderCard(
    margin: EdgeInsets.zero,
    child: Row(
      children: [
        const CircleAvatar(
          radius: 18,
          backgroundColor: DeliveryOrderColors.surfaceLow,
          child: Icon(Icons.delivery_dining_rounded, color: DeliveryOrderColors.blueBright, size: 20),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Rider Assignment', style: orderHeadline(size: 11.5)),
              Text(order.riderName, style: orderBody(size: 10)),
            ],
          ),
        ),
        if (order.riderOtp.isNotEmpty)
          DeliveryOrderStatusBadge(label: 'OTP ${order.riderOtp}', kind: 'neutral'),
      ],
    ),
  );
}
