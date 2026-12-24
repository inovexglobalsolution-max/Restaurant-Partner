import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/router/oxro_page_route.dart';
import '../../data/delivery_order_store.dart';
import '../widgets/delivery_order_widgets.dart';
import 'delivery_tax_invoice_screen.dart';
import 'order_details_screen.dart';
import '../../../../partner_port/navigation.dart';
import '../../../../partner_port/theme.dart' as partner_theme;

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _period = 'all';
  String _status = 'all';
  String _payment = 'all';
  DateTime? _fromDate;
  DateTime? _toDate;

  static final DateTime _sampleToday = DateTime(2026, 12, 9);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<DeliveryOrderRecord> _filteredOrders(List<DeliveryOrderRecord> source) {
    final query = _searchController.text.trim().toLowerCase();
    DateTime? from = _fromDate;
    DateTime? to = _toDate;
    if (from != null && to != null && from.isAfter(to)) {
      final oldFrom = from;
      from = to;
      to = oldFrom;
    }

    return source.where((order) {
      if (query.isNotEmpty) {
        final searchable = '${order.id} ${order.customerName} ${order.itemSummary}'
            .toLowerCase();
        if (!searchable.contains(query)) return false;
      }
      final day = DateTime(order.date.year, order.date.month, order.date.day);
      if (from != null && day.isBefore(_dateOnly(from))) return false;
      if (to != null && day.isAfter(_dateOnly(to))) return false;
      if (_status != 'all' && order.status.name != _status) return false;
      if (_payment != 'all' && order.paymentType != _payment) return false;
      return true;
    }).toList();
  }

  DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

  void _setPeriod(String value) {
    setState(() {
      _period = value;
      switch (value) {
        case 'today':
          _fromDate = _sampleToday;
          _toDate = _sampleToday;
          break;
        case 'yesterday':
          final day = _sampleToday.subtract(const Duration(days: 1));
          _fromDate = day;
          _toDate = day;
          break;
        case 'week':
          _fromDate = DateTime(2026, 12, 3);
          _toDate = DateTime(2026, 12, 9);
          break;
        case 'month':
          _fromDate = DateTime(2026, 12, 1);
          _toDate = DateTime(2026, 12, 31);
          break;
        case 'lastMonth':
          _fromDate = DateTime(2026, 11, 1);
          _toDate = DateTime(2026, 11, 30);
          break;
        default:
          _fromDate = null;
          _toDate = null;
      }
    });
  }

  Future<void> _pickFromDate() async {
    final initial = _fromDate ?? _sampleToday;
    final selected = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2025, 1, 1),
      lastDate: DateTime(2028, 12, 31),
    );
    if (selected != null && mounted) {
      setState(() {
        _period = 'custom';
        _fromDate = selected;
      });
    }
  }

  Future<void> _pickToDate() async {
    final initial = _toDate ?? _sampleToday;
    final selected = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2025, 1, 1),
      lastDate: DateTime(2028, 12, 31),
    );
    if (selected != null && mounted) {
      setState(() {
        _period = 'custom';
        _toDate = selected;
      });
    }
  }

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _period = 'all';
      _status = 'all';
      _payment = 'all';
      _fromDate = null;
      _toDate = null;
    });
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
    final visible = _filteredOrders(store.historyOrders);
    final gross = visible
        .where((order) => order.status == DeliveryOrderStatus.delivered)
        .fold<int>(0, (sum, order) => sum + order.displayAmount);
    final net = (gross * 0.85).round();

    return Scaffold(
      backgroundColor: DeliveryOrderColors.background,
      body: Column(
        children: [
          _header(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
              children: [
                _filters(),
                const SizedBox(height: 11),
                Row(
                  children: [
                    Expanded(child: _metricCard('ORDERS', '${visible.length}', DeliveryOrderColors.navyText)),
                    const SizedBox(width: 8),
                    Expanded(child: _metricCard('GROSS SALES', orderMoney(gross), DeliveryOrderColors.blueBright)),
                    const SizedBox(width: 8),
                    Expanded(child: _metricCard('NET PAYOUT', orderMoney(net), DeliveryOrderColors.green)),
                  ],
                ),
                const SizedBox(height: 11),
                if (visible.isEmpty)
                  _emptyState()
                else
                  ...visible.map(_historyCard),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: partner_theme.OxroBottomNav(
        current: 'orders',
        onTap: (destination) {
          if (destination == 'orders') {
            Navigator.maybePop(context);
          } else {
            goPartnerDestination(context, destination);
          }
        },
      ),
    );
  }

  Widget _header() => Container(
    padding: const EdgeInsets.fromLTRB(14, 7, 14, 17),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Order History', style: orderHeadline(size: 18, color: Colors.white)),
                    Text(
                      'All Delivery Orders • Royal Kitchens',
                      style: orderBody(size: 10.5, color: const Color(0xFFBFDBFE)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            style: orderBody(size: 12, color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Search #OXR ID, customer, or dish...',
              hintStyle: orderBody(size: 11.5, color: const Color(0xFF93B4DB)),
              prefixIcon: const Icon(Icons.search, color: Color(0xFFBFDBFE), size: 20),
              filled: true,
              fillColor: const Color(0xFF071A43),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: const BorderSide(color: Color(0xFF315B91)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: const BorderSide(color: Color(0xFF315B91)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: const BorderSide(color: Color(0xFF60A5FA), width: 1.2),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _filters() => DeliveryOrderCard(
    padding: const EdgeInsets.all(13),
    margin: EdgeInsets.zero,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('FILTERS', style: orderHeadline(size: 10, color: DeliveryOrderColors.muted)),
            const Spacer(),
            TextButton(
              onPressed: _resetFilters,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text('Reset All', style: orderHeadline(size: 10, color: DeliveryOrderColors.blueBright)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            _periodPill('all', 'All'),
            _periodPill('today', 'Today'),
            _periodPill('yesterday', 'Yesterday'),
            _periodPill('week', 'This Week'),
            _periodPill('month', 'This Month'),
            _periodPill('lastMonth', 'Last Month'),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _dateSelector('FROM DATE', _fromDate, _pickFromDate)),
            const SizedBox(width: 8),
            Expanded(child: _dateSelector('TO DATE', _toDate, _pickToDate)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _filterDropdown(
                label: 'ORDER STATUS',
                value: _status,
                options: const [
                  ('all', 'All Status'),
                  ('delivered', 'Delivered'),
                  ('cancelled', 'Cancelled'),
                ],
                onChanged: (value) => setState(() => _status = value ?? 'all'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _filterDropdown(
                label: 'PAYMENT MODE',
                value: _payment,
                options: const [
                  ('all', 'All Payments'),
                  ('upi', 'UPI'),
                  ('card', 'Card'),
                  ('cod', 'Cash on Delivery'),
                ],
                onChanged: (value) => setState(() => _payment = value ?? 'all'),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _periodPill(String value, String label) {
    final selected = _period == value;
    return InkWell(
      onTap: () => _setPeriod(value),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          gradient: selected ? deliveryOrderButtonGradient : null,
          color: selected ? null : DeliveryOrderColors.surfaceContainer,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: orderHeadline(
            size: 10,
            color: selected ? Colors.white : DeliveryOrderColors.muted,
            weight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _dateSelector(String label, DateTime? date, VoidCallback onTap) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: orderHeadline(size: 9, color: DeliveryOrderColors.muted)),
          const SizedBox(height: 5),
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 11),
              decoration: BoxDecoration(
                color: DeliveryOrderColors.surfaceLow,
                border: Border.all(color: DeliveryOrderColors.border),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      date == null ? 'mm/dd/yyyy' : _formatDate(date),
                      style: orderBody(size: 10.5, color: DeliveryOrderColors.ink),
                    ),
                  ),
                  const Icon(Icons.calendar_month_outlined, size: 15, color: DeliveryOrderColors.navyText),
                ],
              ),
            ),
          ),
        ],
      );

  Widget _filterDropdown({
    required String label,
    required String value,
    required List<(String, String)> options,
    required ValueChanged<String?> onChanged,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: orderHeadline(size: 9, color: DeliveryOrderColors.muted)),
      const SizedBox(height: 5),
      DropdownButtonFormField<String>(
        value: value,
        isExpanded: true,
        icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
        style: orderBody(size: 10.5, color: DeliveryOrderColors.ink, weight: FontWeight.w500),
        decoration: InputDecoration(
          filled: true,
          fillColor: DeliveryOrderColors.surfaceLow,
          contentPadding: const EdgeInsets.symmetric(horizontal: 9, vertical: 1),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: DeliveryOrderColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: DeliveryOrderColors.border),
          ),
        ),
        items: options
            .map((entry) => DropdownMenuItem(value: entry.$1, child: Text(entry.$2, overflow: TextOverflow.ellipsis)))
            .toList(),
        onChanged: onChanged,
      ),
    ],
  );

  Widget _metricCard(String label, String value, Color valueColor) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: DeliveryOrderColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: orderHeadline(size: 8.4, color: DeliveryOrderColors.muted)),
            const SizedBox(height: 4),
            Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: orderHeadline(size: 15, color: valueColor)),
          ],
        ),
      );

  Widget _historyCard(DeliveryOrderRecord order) => DeliveryOrderCard(
    padding: const EdgeInsets.all(13),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text('#${order.id}', style: orderHeadline(size: 12.5)),
                      ),
                      const SizedBox(width: 6),
                      DeliveryOrderStatusBadge(
                        label: order.status == DeliveryOrderStatus.cancelled ? 'Cancelled' : 'Delivered',
                        kind: order.status == DeliveryOrderStatus.cancelled ? 'danger' : 'success',
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(order.dateLabel, style: orderBody(size: 10.5)),
                ],
              ),
            ),
            Text(orderMoney(order.displayAmount), style: orderHeadline(size: 14.5)),
          ],
        ),
        const SizedBox(height: 9),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: DeliveryOrderColors.surfaceLow,
            border: Border.all(color: DeliveryOrderColors.border),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Row(
            children: [
              deliveryOrderImage(
                order.items.isEmpty ? null : order.items.first.imageAsset,
                size: 43,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${order.customerName} • ${order.itemCount} Items',
                      style: orderHeadline(size: 10.5),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      order.itemSummary,
                      style: orderBody(size: 10),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            Expanded(
              child: Text(
                order.paymentLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: orderHeadline(size: 10, color: DeliveryOrderColors.blueBright),
              ),
            ),
            TextButton.icon(
              onPressed: () => _openInvoice(order.id),
              icon: const Icon(Icons.receipt_long_outlined, size: 14),
              label: Text('Bill', style: orderHeadline(size: 10.5)),
              style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 4)),
            ),
            TextButton(
              onPressed: () => _openDetails(order.id),
              style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 4)),
              child: Text('Details', style: orderHeadline(size: 10.5, color: DeliveryOrderColors.blueBright)),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _emptyState() => DeliveryOrderCard(
    padding: const EdgeInsets.all(24),
    margin: EdgeInsets.zero,
    child: Column(
      children: [
        const Icon(Icons.event_busy_outlined, size: 30, color: DeliveryOrderColors.mutedLight),
        const SizedBox(height: 8),
        Text('No matching orders found', style: orderHeadline(size: 13)),
        const SizedBox(height: 4),
        Text(
          'Try clearing your date, month, or search filter.',
          textAlign: TextAlign.center,
          style: orderBody(size: 10.5),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: _resetFilters,
          child: const Text('Reset Filters'),
        ),
      ],
    ),
  );

  String _formatDate(DateTime date) =>
      '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}/${date.year}';
}
