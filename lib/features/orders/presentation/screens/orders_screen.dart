import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/router/oxro_page_route.dart';
import '../../data/delivery_order_store.dart';
import '../widgets/delivery_order_widgets.dart';
import 'delivery_tax_invoice_screen.dart';
import 'order_details_screen.dart';
import 'order_history_screen.dart';
import '../../../../partner_port/navigation.dart';
import '../../../../partner_port/theme.dart' as partner_theme;

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  String _selectedTab = 'new';

  void _onNav(String destination) {
    if (destination == 'orders') {
      setState(() => _selectedTab = 'new');
      return;
    }
    goPartnerDestination(context, destination);
  }

  void _openHistory() {
    pushScreen(context, const OrderHistoryScreen());
  }

  void _openDetails(String id) {
    pushScreen(context, OrderDetailsScreen(orderId: id));
  }

  void _openInvoice(String id) {
    pushScreen(context, DeliveryTaxInvoiceScreen(orderId: id));
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<DeliveryOrdersStore>();

    return Scaffold(
      backgroundColor: DeliveryOrderColors.background,
      body: Column(
        children: [
          _header(store),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
              children: [
                _statusTabs(store),
                const SizedBox(height: 13),
                if (_selectedTab == 'new')
                  _buildNewOrders(store.newOrders),
                if (_selectedTab == 'preparing')
                  _buildPreparingOrders(store.preparingOrders),
                if (_selectedTab == 'ready') _buildReadyOrders(store.readyOrders),
                if (_selectedTab == 'past') _pastPanel(store),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: partner_theme.OxroBottomNav(
        current: 'orders',
        onTap: _onNav,
      ),
    );
  }

  Widget _header(DeliveryOrdersStore store) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: Image.asset(
                  'assets/images/dashboard/logo_header.jpg',
                  width: 38,
                  height: 38,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'OXRO Partner',
                      style: orderBody(
                        size: 10.5,
                        color: const Color(0xFFBFDBFE),
                        weight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Royal Kitchens',
                      style: orderHeadline(size: 17, color: Colors.white),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: _openHistory,
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E4C91),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFF60A5FA)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.history_rounded,
                        size: 15,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'History',
                        style: orderHeadline(size: 10, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFF071A43),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: const Color(0xFF24579F)),
            ),
            child: Row(
              children: [
                deliveryOrderImage(
                  'assets/images/orders/chef_orders.png',
                  size: 48,
                  borderRadius: BorderRadius.circular(8),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Live Orders',
                        style: orderHeadline(size: 17, color: Colors.white),
                      ),
                      Text(
                        '${store.activeCount} active tickets • Avg prep 14m',
                        style: orderBody(
                          size: 10.5,
                          color: const Color(0xFF93C5FD),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF164B83),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFF3B82C4)),
                  ),
                  child: Text(
                    '${store.newOrders.length} New',
                    style: orderHeadline(
                      size: 10,
                      color: const Color(0xFFBAE6FD),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _statusTabs(DeliveryOrdersStore store) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: DeliveryOrderColors.surfaceContainer,
      borderRadius: BorderRadius.circular(30),
      border: Border.all(color: DeliveryOrderColors.border),
    ),
    child: Row(
      children: [
        _tabButton('new', 'New (${store.newOrders.length})'),
        _tabButton('preparing', 'Prep (${store.preparingOrders.length})'),
        _tabButton('ready', 'Ready (${store.readyOrders.length})'),
        _tabButton('past', 'Past'),
      ],
    ),
  );

  Widget _tabButton(String key, String label) {
    final selected = _selectedTab == key;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedTab = key),
        borderRadius: BorderRadius.circular(24),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 9),
          decoration: BoxDecoration(
            gradient: selected ? deliveryOrderButtonGradient : null,
            borderRadius: BorderRadius.circular(24),
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: Color(0x170A2463),
                      blurRadius: 5,
                      offset: Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: orderHeadline(
              size: 10,
              color: selected
                  ? Colors.white
                  : DeliveryOrderColors.muted,
              weight: selected ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNewOrders(List<DeliveryOrderRecord> orders) {
    if (orders.isEmpty) return _emptyState('No new orders', 'New orders will appear here.');
    return Column(
      children: orders.map(_newOrderCard).toList(),
    );
  }

  Widget _newOrderCard(DeliveryOrderRecord order) => DeliveryOrderCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            deliveryOrderImage(
              order.items.isEmpty ? null : order.items.first.imageAsset,
              size: 49,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          '#${order.id}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: orderHeadline(size: 12),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const DeliveryOrderStatusBadge(
                        label: 'New',
                        kind: 'success',
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${order.customerName} • ${order.distanceLabel.isEmpty ? order.dateLabel : '${order.distanceLabel} • ${order.dateLabel}'}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: orderBody(size: 10.3),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Text(
              orderMoney(order.displayAmount),
              style: orderHeadline(size: 16, color: DeliveryOrderColors.ink),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
          decoration: BoxDecoration(
            color: DeliveryOrderColors.surfaceLow,
            border: Border.all(color: DeliveryOrderColors.border),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Column(
            children: order.items
                .map(
                  (item) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${item.quantity}x ${item.name}${item.description.isEmpty ? '' : ' • ${item.description}'}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: orderBody(
                              size: 10.7,
                              color: DeliveryOrderColors.ink,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          orderMoney(item.orderCardLineTotal),
                          style: orderBody(size: 10.5),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 9),
        Row(
          children: [
            const Icon(
              Icons.timer_outlined,
              size: 14,
              color: DeliveryOrderColors.blueBright,
            ),
            const SizedBox(width: 4),
            Text(
              'Prep time: ${order.prepMinutes} mins',
              style: orderHeadline(size: 9.8, color: DeliveryOrderColors.blueBright),
            ),
            const Spacer(),
            Flexible(
              child: Text(
                order.paymentLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: orderHeadline(
                  size: 9.5,
                  color: DeliveryOrderColors.blueBright,
                ),
              ),
            ),
            TextButton(
              onPressed: () => _openDetails(order.id),
              style: TextButton.styleFrom(
                foregroundColor: DeliveryOrderColors.blueBright,
                padding: const EdgeInsets.symmetric(horizontal: 5),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text('Details', style: orderHeadline(size: 10)),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  context.read<DeliveryOrdersStore>().rejectOrder(order.id);
                  showDeliveryOrderMessage(context, 'Order declined');
                },
                style: OutlinedButton.styleFrom(
                  backgroundColor: DeliveryOrderColors.surfaceContainer,
                  foregroundColor: DeliveryOrderColors.muted,
                  side: const BorderSide(color: DeliveryOrderColors.border),
                  minimumSize: const Size(0, 42),
                  shape: const StadiumBorder(),
                  textStyle: orderHeadline(size: 11.5, weight: FontWeight.w700),
                ),
                child: const Text('Reject'),
              ),
            ),
            const SizedBox(width: 9),
            DeliveryOrderPrimaryButton(
              label: 'Accept',
              icon: Icons.check_circle_outline,
              onPressed: () {
                context.read<DeliveryOrdersStore>().acceptOrder(order.id);
                showDeliveryOrderMessage(context, 'Order accepted — start preparing');
              },
            ),
          ],
        ),
      ],
    ),
  );

  Widget _buildPreparingOrders(List<DeliveryOrderRecord> orders) {
    if (orders.isEmpty) return _emptyState('No orders in preparation', 'Accepted orders appear here.');
    return Column(children: orders.map(_preparingCard).toList());
  }

  Widget _preparingCard(DeliveryOrderRecord order) => DeliveryOrderCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('#${order.id}', style: orderHeadline(size: 12)),
            ),
            Text(
              orderMoney(order.displayAmount),
              style: orderHeadline(size: 15, color: DeliveryOrderColors.ink),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: Text(
                order.riderEta,
                style: orderBody(size: 10.5),
              ),
            ),
            TextButton(
              onPressed: () => _openDetails(order.id),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text('Details', style: orderHeadline(size: 10)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          order.itemSummary,
          style: orderBody(size: 11, color: DeliveryOrderColors.ink),
        ),
        const SizedBox(height: 11),
        Row(
          children: [
            DeliveryOrderSecondaryButton(
              label: 'Bill',
              icon: Icons.receipt_long_outlined,
              expand: true,
              onPressed: () => _openInvoice(order.id),
            ),
            const SizedBox(width: 8),
            DeliveryOrderPrimaryButton(
              label: 'Mark Ready',
              icon: Icons.task_alt_rounded,
              expand: true,
              onPressed: () {
                context.read<DeliveryOrdersStore>().markReady(order.id);
                showDeliveryOrderMessage(context, 'Marked ready for rider pickup');
              },
            ),
          ],
        ),
      ],
    ),
  );

  Widget _buildReadyOrders(List<DeliveryOrderRecord> orders) {
    if (orders.isEmpty) return _emptyState('No orders ready', 'Orders marked ready will appear here.');
    return Column(children: orders.map(_readyCard).toList());
  }

  Widget _readyCard(DeliveryOrderRecord order) => DeliveryOrderCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            deliveryOrderImage(
              'assets/images/orders/rider_handover.png',
              size: 46,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('#${order.id}', style: orderHeadline(size: 12)),
                  Text(order.riderEta, style: orderBody(size: 10.5)),
                ],
              ),
            ),
            if (order.riderOtp.isNotEmpty)
              DeliveryOrderStatusBadge(
                label: 'OTP ${order.riderOtp}',
                kind: 'neutral',
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(order.itemSummary, style: orderBody(size: 11.5, color: DeliveryOrderColors.ink)),
        const SizedBox(height: 11),
        SizedBox(
          width: double.infinity,
          child: DeliveryOrderPrimaryButton(
            label: 'Confirm Rider Handover',
            icon: Icons.two_wheeler_rounded,
            expand: false,
            onPressed: () {
              context.read<DeliveryOrdersStore>().confirmHandover(order.id);
              showDeliveryOrderMessage(context, 'Order handed over to rider');
            },
          ),
        ),
      ],
    ),
  );

  Widget _pastPanel(DeliveryOrdersStore store) {
    final today = store.todayDeliveredOrders;
    final total = today.fold<int>(0, (sum, order) => sum + order.displayAmount);
    if (today.isEmpty && store.historyOrders.isEmpty) {
      return _emptyState('No delivered orders', 'Completed orders will appear here.');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DeliveryOrderCard(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.only(bottom: 11),
          child: Row(
            children: [
              const Icon(Icons.task_alt_rounded, color: DeliveryOrderColors.green, size: 19),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Today’s Delivered', style: orderHeadline(size: 11.5)),
                    Text(
                      '09 Dec 2026 • ${today.length} Orders • ${orderMoney(total)}',
                      style: orderBody(size: 9.8),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: _openHistory,
                icon: const Icon(Icons.history, size: 15),
                label: Text('All History', style: orderHeadline(size: 10)),
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
              ),
            ],
          ),
        ),
        ...today.take(2).map(_pastOrderCard),
        const SizedBox(height: 2),
        SizedBox(
          width: double.infinity,
          child: DeliveryOrderSecondaryButton(
            label: 'View Full Order History & Filters',
            icon: Icons.calendar_month_outlined,
            expand: false,
            onPressed: _openHistory,
            height: 46,
          ),
        ),
      ],
    );
  }

  Widget _pastOrderCard(DeliveryOrderRecord order) => DeliveryOrderCard(
    padding: const EdgeInsets.all(12),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('#${order.id}', style: orderHeadline(size: 11.5)),
                      const SizedBox(width: 6),
                      const DeliveryOrderStatusBadge(label: 'Delivered', kind: 'success'),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(order.dateLabel, style: orderBody(size: 9.8)),
                ],
              ),
            ),
            Text(orderMoney(order.displayAmount), style: orderHeadline(size: 14)),
          ],
        ),
        const SizedBox(height: 9),
        Row(
          children: [
            deliveryOrderImage(
              order.items.isEmpty ? null : order.items.first.imageAsset,
              size: 42,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${order.customerName} • ${order.itemCount} Items',
                    style: orderHeadline(size: 10.2),
                  ),
                  Text(
                    order.itemSummary,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: orderBody(size: 9.5),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                order.paymentLabel,
                style: orderHeadline(size: 9.5, color: DeliveryOrderColors.blueBright),
              ),
            ),
            TextButton(
              onPressed: () => _openInvoice(order.id),
              child: Text('Bill', style: orderHeadline(size: 10)),
            ),
            TextButton(
              onPressed: () => _openDetails(order.id),
              child: Text('Details', style: orderHeadline(size: 10, color: DeliveryOrderColors.blueBright)),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _emptyState(String title, String subtitle) => DeliveryOrderCard(
    padding: const EdgeInsets.all(24),
    child: Column(
      children: [
        const Icon(Icons.inbox_outlined, size: 30, color: DeliveryOrderColors.mutedLight),
        const SizedBox(height: 8),
        Text(title, style: orderHeadline(size: 13)),
        const SizedBox(height: 3),
        Text(subtitle, textAlign: TextAlign.center, style: orderBody(size: 10.5)),
      ],
    ),
  );
}
