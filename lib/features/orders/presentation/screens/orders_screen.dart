import 'package:flutter/material.dart';

import '../../../../app/router/oxro_page_route.dart';
import '../../../../app/theme/app_colors.dart';
import '../../data/order_models.dart';
import '../../data/orders_repository.dart';
import 'order_processing_screen.dart';

enum _OrderFilter { all, newOrder, preparing, delivered }

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key, this.repository = const OrdersRepository()});

  final OrdersRepository repository;

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  _OrderFilter _filter = _OrderFilter.newOrder;
  List<PartnerOrder> _orders = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    final orders = await widget.repository.fetchOrders();
    if (!mounted) return;
    setState(() {
      _orders = orders;
      _loading = false;
    });
  }

  List<PartnerOrder> get _visibleOrders {
    return switch (_filter) {
      _OrderFilter.all => _orders.where((o) => o.status != OrderStatus.rejected).toList(),
      _OrderFilter.newOrder => _orders.where((o) => o.status == OrderStatus.newOrder).toList(),
      _OrderFilter.preparing => _orders.where((o) => o.status == OrderStatus.preparing).toList(),
      _OrderFilter.delivered => _orders.where((o) => o.status == OrderStatus.delivered).toList(),
    };
  }

  int _countFor(OrderStatus status) => _orders.where((o) => o.status == status).length;

  void _replace(PartnerOrder order) {
    setState(() {
      _orders = [
        for (final current in _orders)
          if (current.id == order.id) order else current,
      ];
    });
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _accept(PartnerOrder order) async {
    final accepted = order.copyWith(
      status: OrderStatus.preparing,
      stage: OrderStage.preparing,
    );
    if (!await widget.repository.accept(order.id)) {
      _showError('Could not accept order #${order.id} on the server.');
      return;
    }
    if (!mounted) return;
    _replace(accepted);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Order #${order.id} accepted. Start preparing.')),
    );
    pushScreen(
      context,
      OrderProcessingScreen(order: accepted, onStageChanged: _onStageChanged),
    );
  }

  void _onStageChanged(PartnerOrder updated) {
    _replace(updated);
    widget.repository.advanceStage(updated.id, updated.stage).then((ok) {
      if (!ok) _showError('Could not update order #${updated.id} on the server.');
    });
    final message = updated.status == OrderStatus.delivered
        ? 'Order #${updated.id} completed.'
        : switch (updated.stage) {
            OrderStage.accepted => 'Order #${updated.id} accepted.',
            OrderStage.preparing => 'Order #${updated.id} is being prepared.',
            OrderStage.foodReady => 'Order #${updated.id} is ready.',
            OrderStage.handedToRider => 'Order #${updated.id} handed to rider.',
          };
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _reject(PartnerOrder order) async {
    if (!await widget.repository.reject(order.id)) {
      _showError('Could not reject order #${order.id} on the server.');
      return;
    }
    if (!mounted) return;
    _replace(order.copyWith(status: OrderStatus.rejected));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Order #${order.id} rejected.')),
    );
  }

  String _formatAmount(double value) => '₹${value.toStringAsFixed(0)}';

  String _formatTime(DateTime time) {
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    final suffix = time.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $suffix';
  }

  String _timeAgo(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} hr ${diff.inMinutes % 60} min ago';
    return '${diff.inDays} day${diff.inDays == 1 ? '' : 's'} ago';
  }

  void _openDetails(PartnerOrder order) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _OrderDetailsSheet(
        order: order,
        formatAmount: _formatAmount,
        formatTime: _formatTime,
        onAccept: order.status == OrderStatus.newOrder ? () => _accept(order) : null,
        onReject: order.status == OrderStatus.newOrder ? () => _reject(order) : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visibleOrders;

    return Scaffold(
      backgroundColor: OxroColors.pageBg,
      appBar: AppBar(
        backgroundColor: OxroColors.navyDark,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'New Orders',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        top: false,
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: OxroColors.orange))
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
                    child: _buildFilters(),
                  ),
                  Expanded(
                    child: visible.isEmpty
                        ? _buildEmptyState()
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(14, 10, 14, 18),
                            itemCount: visible.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 10),
                            itemBuilder: (_, index) => _OrderCard(
                              order: visible[index],
                              formatAmount: _formatAmount,
                              formatTime: _formatTime,
                              timeAgo: _timeAgo(visible[index].placedAt),
                              onTap: () => _openDetails(visible[index]),
                              onAccept: () => _accept(visible[index]),
                              onReject: () => _reject(visible[index]),
                            ),
                          ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildFilters() {
    final newCount = _countFor(OrderStatus.newOrder);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _FilterChip(
            label: 'New ($newCount)',
            selected: _filter == _OrderFilter.newOrder,
            onTap: () => setState(() => _filter = _OrderFilter.newOrder),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'Preparing',
            selected: _filter == _OrderFilter.preparing,
            onTap: () => setState(() => _filter = _OrderFilter.preparing),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'Delivered',
            selected: _filter == _OrderFilter.delivered,
            onTap: () => setState(() => _filter = _OrderFilter.delivered),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'All',
            selected: _filter == _OrderFilter.all,
            onTap: () => setState(() => _filter = _OrderFilter.all),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final (icon, title, subtitle) = switch (_filter) {
      _OrderFilter.newOrder => (
        Icons.inbox_rounded,
        'No new orders',
        'New orders from customers will appear here.',
      ),
      _OrderFilter.preparing => (
        Icons.soup_kitchen_rounded,
        'Nothing preparing',
        'Accepted orders being prepared will show up here.',
      ),
      _OrderFilter.delivered => (
        Icons.check_circle_outline_rounded,
        'No delivered orders yet',
        'Completed orders will be listed here.',
      ),
      _OrderFilter.all => (
        Icons.receipt_long_rounded,
        'No orders yet',
        'Orders for your restaurant will appear here.',
      ),
    };

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: OxroColors.orange.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(icon, size: 40, color: OxroColors.orange),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              style: const TextStyle(
                color: OxroColors.text,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: OxroColors.muted, fontSize: 13, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? OxroColors.orange : OxroColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: selected ? OxroColors.orange : OxroColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : OxroColors.text,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final info = orderStatusInfo(status);
    final color = Color(info.color);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Color(info.bg),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        info.label,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.formatAmount,
    required this.formatTime,
    required this.timeAgo,
    required this.onTap,
    required this.onAccept,
    required this.onReject,
  });

  final PartnerOrder order;
  final String Function(double) formatAmount;
  final String Function(DateTime) formatTime;
  final String timeAgo;
  final VoidCallback onTap;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final firstImage = order.items.firstWhere(
      (item) => item.imageAsset != null,
      orElse: () => order.items.first,
    ).imageAsset;

    return Material(
      color: OxroColors.surface,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: OxroColors.border),
            boxShadow: const [
              BoxShadow(
                color: Color(0x10000000),
                blurRadius: 14,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    '#${order.id}',
                    style: const TextStyle(
                      color: OxroColors.navyDark,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${formatTime(order.placedAt)} · $timeAgo',
                    style: const TextStyle(color: OxroColors.muted, fontSize: 10),
                  ),
                  const Spacer(),
                  _StatusPill(status: order.status),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: firstImage != null
                        ? Image.asset(
                            firstImage,
                            width: 64,
                            height: 64,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            width: 64,
                            height: 64,
                            color: OxroColors.pageBg,
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.restaurant_rounded,
                              color: OxroColors.muted,
                              size: 28,
                            ),
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final item in order.items.take(2))
                          Text(
                            '${item.name}  ×${item.quantity}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: OxroColors.text,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              height: 1.35,
                            ),
                          ),
                        if (order.items.length > 2)
                          Text(
                            '+${order.items.length - 2} more item${order.items.length - 2 == 1 ? '' : 's'}',
                            style: const TextStyle(color: OxroColors.muted, fontSize: 10),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formatAmount(order.total),
                    style: const TextStyle(
                      color: OxroColors.navyDark,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              if (order.status == OrderStatus.newOrder) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onAccept,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: OxroColors.green,
                          side: const BorderSide(color: OxroColors.green, width: 1.4),
                          backgroundColor: const Color(0xFFEFFBF3),
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.check_rounded, size: 18),
                        label: const Text(
                          'Accept',
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onReject,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: OxroColors.red,
                          side: const BorderSide(color: OxroColors.red, width: 1.4),
                          backgroundColor: const Color(0xFFFDECEC),
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.close_rounded, size: 18),
                        label: const Text(
                          'Reject',
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderDetailsSheet extends StatelessWidget {
  const _OrderDetailsSheet({
    required this.order,
    required this.formatAmount,
    required this.formatTime,
    this.onAccept,
    this.onReject,
  });

  final PartnerOrder order;
  final String Function(double) formatAmount;
  final String Function(DateTime) formatTime;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD8DEE7),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text(
                    '#${order.id}',
                    style: const TextStyle(
                      color: OxroColors.navyDark,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(width: 10),
                  _StatusPill(status: order.status),
                  const Spacer(),
                  Text(
                    formatTime(order.placedAt),
                    style: const TextStyle(color: OxroColors.muted, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const CircleAvatar(
                    radius: 20,
                    backgroundColor: OxroColors.pageBg,
                    child: Icon(Icons.person_rounded, color: OxroColors.muted),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.customerName,
                        style: const TextStyle(
                          color: OxroColors.text,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        order.customerPhone,
                        style: const TextStyle(color: OxroColors.muted, fontSize: 11),
                      ),
                    ],
                  ),
                  const Spacer(),
                  const Icon(Icons.payments_rounded, size: 16, color: OxroColors.muted),
                  const SizedBox(width: 5),
                  Text(
                    order.paymentMethod,
                    style: const TextStyle(color: OxroColors.muted, fontSize: 11),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(height: 1, color: OxroColors.border),
              const SizedBox(height: 10),
              const Text(
                'ITEMS',
                style: TextStyle(
                  color: OxroColors.muted,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 8),
              for (final item in order.items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.name,
                          style: const TextStyle(
                            color: OxroColors.text,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '${item.quantity} × ${formatAmount(item.unitPrice)}',
                        style: const TextStyle(color: OxroColors.muted, fontSize: 12),
                      ),
                      const SizedBox(width: 14),
                      Text(
                        formatAmount(item.lineTotal),
                        style: const TextStyle(
                          color: OxroColors.text,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              const Divider(height: 1, color: OxroColors.border),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Text(
                    'Total',
                    style: TextStyle(
                      color: OxroColors.navyDark,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    formatAmount(order.total),
                    style: const TextStyle(
                      color: OxroColors.orangeDeep,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              if (onAccept != null || onReject != null) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    if (onReject != null)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context).pop();
                            onReject!();
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: OxroColors.red,
                            side: const BorderSide(color: OxroColors.red, width: 1.4),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(Icons.close_rounded),
                          label: const Text(
                            'Reject',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    if (onAccept != null && onReject != null) const SizedBox(width: 10),
                    if (onAccept != null)
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () {
                            Navigator.of(context).pop();
                            onAccept!();
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: OxroColors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(Icons.check_rounded),
                          label: const Text(
                            'Accept Order',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
