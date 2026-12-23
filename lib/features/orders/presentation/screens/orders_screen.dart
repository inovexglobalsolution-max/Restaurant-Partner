import 'package:flutter/material.dart';

import 'package:restaurant_partner/partner_port/navigation.dart';
import 'package:restaurant_partner/partner_port/theme.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});
  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  String _tab = 'new';
  bool _kitchenOpen = true;
  final Set<String> _accepted = {};
  final Set<String> _rejected = {};
  final Set<String> _markedReady = {};
  bool _handedOver = false;
  String _dateFilter = 'all';
  DateTime _selectedDate = DateTime(2026, 12, 9);

  final List<_Order> _newOrders = [
    _Order(id: 'OXR-1025', customer: 'Ravi Kumar', customerMeta: '1.8 km • 4 mins ago', amount: 360, image: 'assets/images/chicken_biryani.jpg', payment: 'Paid • UPI', paymentDetail: 'Paid via UPI', prep: 15, items: const [('2x Chicken Biryani', 320), ('1x Masala Dosa • Extra chutney', 40)], phone: '+91 98401 23456', note: 'Extra chutney on the side'),
    _Order(id: 'OXR-1026', customer: 'Priya Lakshmi', customerMeta: '2.4 km • 9 mins ago', amount: 280, image: 'assets/images/paneer_butter_masala.jpg', payment: 'Cash on Delivery', paymentDetail: 'Cash on Delivery', prep: 18, items: const [('1x Paneer Butter Masala', 160), ('1x Veg Fried Rice', 120)], phone: '+91 97908 76543', note: 'No special instructions'),
  ];
  final List<_Order> _preparingOrders = [
    _Order(id: 'OXR-1024', customer: 'Rider Arun arriving', customerMeta: '6 mins left', amount: 420, image: 'assets/images/crispy_chicken_burger.jpg', payment: 'Paid • UPI', paymentDetail: 'Paid via UPI', prep: 0, items: const [('2x Crispy Chicken Burger', 300), ('1x Peri Peri Fries', 120)], phone: '+91 90000 00000', note: 'Rider Arun is arriving'),
    _Order(id: 'OXR-1023', customer: 'Rider assigned', customerMeta: '11 mins left', amount: 680, image: 'assets/images/pepper_chicken_roast.jpg', payment: 'Paid • Card', paymentDetail: 'Paid via Card', prep: 0, items: const [('1x Tandoori Chicken Tikka', 440), ('3x Butter Naan', 240)], phone: '+91 90000 00001', note: 'Rider assigned'),
  ];
  final List<_PastOrder> _pastOrders = [
    _PastOrder(id: 'OXR-1021', itemCount: '2 Items', time: 'Today, 12:40 PM', customer: 'Deepika R', payment: 'Paid via Card', amount: 320, dateGroup: 'today', date: DateTime(2026, 12, 9), phone: '+91 88385 43210', items: '2x Masala Dosa (₹120), 2x Filter Coffee (₹200)', note: 'Delivered on 09 Dec, 12:40 PM'),
    _PastOrder(id: 'OXR-1020', itemCount: '1 Item', time: 'Today, 11:15 AM', customer: 'Karthik S', payment: 'Cash on Delivery', amount: 150, dateGroup: 'today', date: DateTime(2026, 12, 9), phone: '+91 90475 67890', items: '1x Chicken 65 (₹150)', note: 'Delivered on 09 Dec, 11:15 AM'),
    _PastOrder(id: 'OXR-1018', itemCount: '3 Items', time: 'Yesterday, 08:30 PM', customer: 'Suresh B', payment: 'Paid via UPI', amount: 480, dateGroup: 'yesterday', date: DateTime(2026, 12, 8), phone: '+91 98409 11223', items: '2x Mutton Biryani (₹440), 1x Gulab Jamun (₹40)', note: 'Delivered on 08 Dec, 08:30 PM'),
    _PastOrder(id: 'OXR-1017', itemCount: '2 Items', time: 'Yesterday, 01:15 PM', customer: 'Meena V', payment: 'Paid via UPI', amount: 260, dateGroup: 'yesterday', date: DateTime(2026, 12, 8), phone: '+91 97890 33445', items: '1x Paneer Tikka Roll (₹140), 1x Mango Lassi (₹120)', note: 'Delivered on 08 Dec, 01:15 PM'),
    _PastOrder(id: 'OXR-1012', itemCount: '2 Items', time: '06 Dec, 09:10 PM', customer: 'Vikash N', payment: 'Paid via Card', amount: 370, dateGroup: 'week', date: DateTime(2026, 12, 6), phone: '+91 99402 55667', items: '1x Tandoori Platter (₹370)', note: 'Delivered on 06 Dec, 09:10 PM'),
  ];

  List<_PastOrder> get _visiblePast {
    if (_dateFilter == 'all' || _dateFilter == 'week') return _pastOrders;
    if (_dateFilter == 'iso') return _pastOrders.where((o) => _sameDate(o.date, _selectedDate)).toList();
    return _pastOrders.where((o) => o.dateGroup == _dateFilter).toList();
  }
  int get _pastTotal => _visiblePast.fold(0, (sum, order) => sum + order.amount);
  bool _sameDate(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  void _onNav(String destination) {
    if (destination == 'orders') {
      setState(() => _tab = 'new');
      return;
    }
    goPartnerDestination(context, destination);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: OxroColors.background,
        body: SafeArea(bottom: false, child: Column(children: [
          _header(),
          Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 18), children: [
            _tabs(),
            const SizedBox(height: 12),
            if (_tab == 'new') ..._newOrders.map(_newOrderCard),
            if (_tab == 'preparing') ..._preparingOrders.map(_preparingCard),
            if (_tab == 'ready') _readyCard(),
            if (_tab == 'past') _pastPanel(),
            const SizedBox(height: 8),
          ])),
        ])),
        bottomNavigationBar: OxroBottomNav(current: 'orders', onTap: _onNav),
      );

  Widget _header() => Container(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        decoration: BoxDecoration(gradient: oxroGradient, borderRadius: const BorderRadius.vertical(bottom: Radius.circular(23)), boxShadow: const [BoxShadow(color: Color(0x220A2463), blurRadius: 12, offset: Offset(0, 4))]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            IconButton(onPressed: () => goPartnerHome(context), padding: EdgeInsets.zero, constraints: const BoxConstraints.tightFor(width: 32, height: 38), icon: const Icon(Icons.arrow_back, color: Colors.white, size: 22)),
            const SizedBox(width: 2),
            Container(width: 30, height: 30, decoration: BoxDecoration(color: Colors.white.withValues(alpha: .13), borderRadius: BorderRadius.circular(9)), child: const Icon(Icons.restaurant, size: 16, color: Colors.white)),
            const SizedBox(width: 8),
            Text('OXRO Partner', style: oxroHeadline(size: 11.5, color: Colors.white)),
            const Spacer(),
            TextButton.icon(onPressed: () => oxroToast(context, 'No new notifications'), icon: const Icon(Icons.notifications_none, size: 17, color: Colors.white), label: Text('Alerts', style: oxroBody(size: 10, color: Colors.white)), style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 4), minimumSize: Size.zero)),
          ]),
          const SizedBox(height: 8),
          Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Royal Kitchens', style: oxroHeadline(size: 21, color: Colors.white)),
              const SizedBox(height: 3),
              Text('storefront • ${_kitchenOpen ? 'Accepting new orders' : 'Orders paused'}', style: oxroBody(size: 10.5, color: const Color(0xFF93C5FD))),
            ])),
            InkWell(onTap: () => setState(() => _kitchenOpen = !_kitchenOpen), borderRadius: BorderRadius.circular(24), child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7), decoration: BoxDecoration(gradient: _kitchenOpen ? oxroButtonGradient : null, color: _kitchenOpen ? null : const Color(0xFF1E293B), borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.white.withValues(alpha: .28))), child: Row(children: [Container(width: 7, height: 7, decoration: BoxDecoration(color: _kitchenOpen ? const Color(0xFF86EFAC) : const Color(0xFFFCA5A5), shape: BoxShape.circle)), const SizedBox(width: 6), Text(_kitchenOpen ? 'Open' : 'Closed', style: oxroHeadline(size: 10.5, color: Colors.white))]))),
          ]),
          const SizedBox(height: 13),
          Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), decoration: BoxDecoration(color: OxroColors.navyDark.withValues(alpha: .4), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF60A5FA).withValues(alpha: .25))), child: Row(children: [
            const Icon(Icons.receipt_long_outlined, color: OxroColors.cyanPale, size: 18), const SizedBox(width: 8),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Live Orders', style: oxroHeadline(size: 12, color: Colors.white)), Text('5 active tickets • Avg prep 14m', style: oxroBody(size: 9.8, color: const Color(0xFF93C5FD)))])),
            Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5), decoration: BoxDecoration(color: const Color(0xFF38BDF8).withValues(alpha: .2), borderRadius: BorderRadius.circular(18)), child: Text('2 New', style: oxroHeadline(size: 9.5, color: OxroColors.cyanPale))),
          ])),
        ]),
      );

  Widget _tabs() => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: OxroColors.surfaceContainer, borderRadius: BorderRadius.circular(25), border: Border.all(color: OxroColors.outline.withValues(alpha: .55))),
        child: Row(children: [
          _tabButton('new', 'New (2)'), _tabButton('preparing', 'Prep (2)'), _tabButton('ready', 'Ready (1)'), _tabButton('past', 'Past'),
        ]),
      );

  Widget _tabButton(String id, String label) {
    final selected = _tab == id;
    return Expanded(child: InkWell(onTap: () => setState(() => _tab = id), borderRadius: BorderRadius.circular(22), child: Container(padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 2), decoration: selected ? BoxDecoration(gradient: oxroButtonGradient, borderRadius: BorderRadius.circular(22), boxShadow: const [BoxShadow(color: Color(0x150A2463), blurRadius: 4)]) : null, child: Text(label, textAlign: TextAlign.center, style: oxroHeadline(size: 10.1, color: selected ? Colors.white : OxroColors.mutedText)))));
  }

  Widget _newOrderCard(_Order order) {
    if (_rejected.contains(order.id)) {
      return OxroCard(margin: const EdgeInsets.only(bottom: 11), child: Row(children: [const Icon(Icons.cancel_outlined, color: OxroColors.muted, size: 19), const SizedBox(width: 8), Text('Order declined.', style: oxroBody(size: 12))]));
    }
    if (_accepted.contains(order.id)) {
      return OxroCard(margin: const EdgeInsets.only(bottom: 11), child: Row(children: [const Icon(Icons.restaurant_menu, color: OxroColors.blueBright, size: 21), const SizedBox(width: 9), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Order Accepted', style: oxroHeadline(size: 12)), Text('Moved to Preparing queue', style: oxroBody(size: 10.5))])), Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: const Color(0xFFEFF6FF), border: Border.all(color: const Color(0xFFBFDBFE)), borderRadius: BorderRadius.circular(18)), child: Text('Preparing', style: oxroHeadline(size: 9.5, color: const Color(0xFF1D4ED8))))]));
    }
    return OxroCard(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(13),
      child: Column(children: [
        Row(children: [
          ClipRRect(borderRadius: BorderRadius.circular(9), child: Image.asset(order.image, width: 47, height: 47, fit: BoxFit.cover)),
          const SizedBox(width: 9),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Text('#${order.id}', style: oxroHeadline(size: 11.5)), const SizedBox(width: 6), Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3), decoration: BoxDecoration(color: const Color(0xFFECFDF5), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFBBF7D0))), child: Text('New', style: oxroHeadline(size: 8.8, color: OxroColors.green)))]),
            const SizedBox(height: 3), Text('${order.customer} • ${order.customerMeta}', style: oxroBody(size: 9.8), maxLines: 1, overflow: TextOverflow.ellipsis),
          ])),
          const SizedBox(width: 5),
          Text('₹${order.amount}', style: oxroHeadline(size: 14, color: OxroColors.onSurface)),
        ]),
        const SizedBox(height: 11),
        Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9), decoration: BoxDecoration(color: OxroColors.surfaceLow, borderRadius: BorderRadius.circular(9), border: Border.all(color: OxroColors.outline.withValues(alpha: .35))), child: Column(children: order.items.map((item) => Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Row(children: [Expanded(child: Text(item.$1, style: oxroBody(size: 10.5, color: OxroColors.onSurface))), Text('₹${item.$2}', style: oxroBody(size: 10.5))]))).toList())),
        const SizedBox(height: 10),
        Row(children: [
          const Icon(Icons.timer_outlined, size: 15, color: OxroColors.blueBright), const SizedBox(width: 4), Text('Prep time: ${order.prep} mins', style: oxroHeadline(size: 9.5, color: OxroColors.blueBright)),
          const Spacer(),
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5), decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(14)), child: Text(order.payment, style: oxroHeadline(size: 8.8, color: OxroColors.blueBright))),
          const SizedBox(width: 7),
          TextButton(onPressed: () => _showOrderDetail(order.id, order.customer, order.phone, order.paymentDetail, '₹${order.amount}', _itemsText(order.items), order.note), style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap), child: Text('Details', style: oxroHeadline(size: 10, color: OxroColors.blueBright))),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: OutlinedButton(onPressed: () => setState(() => _rejected.add(order.id)), style: OutlinedButton.styleFrom(foregroundColor: OxroColors.mutedText, side: BorderSide(color: OxroColors.outline.withValues(alpha: .8)), padding: const EdgeInsets.symmetric(vertical: 10)), child: Text('Reject', style: oxroHeadline(size: 11, color: OxroColors.mutedText)))),
          const SizedBox(width: 9),
          Expanded(child: OxroGradientButton(label: 'Accept', icon: Icons.check_circle_outline, height: 40, onPressed: () { setState(() => _accepted.add(order.id)); oxroToast(context, 'Order accepted — start preparing'); })),
        ]),
      ]),
    );
  }

  Widget _preparingCard(_Order order) {
    final isReady = _markedReady.contains(order.id);
    return OxroCard(margin: const EdgeInsets.only(bottom: 11), child: Column(children: [
      Row(children: [ClipRRect(borderRadius: BorderRadius.circular(9), child: Image.asset(order.image, width: 48, height: 48, fit: BoxFit.cover)), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('#${order.id}', style: oxroHeadline(size: 11.5)), Text('${order.customerMeta} • ${order.customer}', style: oxroBody(size: 10))])), Text('₹${order.amount}', style: oxroHeadline(size: 13))]),
      const SizedBox(height: 10),
      Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9), decoration: BoxDecoration(color: OxroColors.surfaceLow, borderRadius: BorderRadius.circular(9)), child: Column(children: order.items.map((item) => Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Row(children: [Expanded(child: Text(item.$1, style: oxroBody(size: 10.5))), Text('₹${item.$2}', style: oxroBody(size: 10.5))]))).toList())),
      const SizedBox(height: 10),
      SizedBox(width: double.infinity, child: OutlinedButton.icon(onPressed: () { setState(() => isReady ? _markedReady.remove(order.id) : _markedReady.add(order.id)); oxroToast(context, isReady ? 'Order moved back to Preparing' : 'Marked ready for rider pickup'); }, icon: Icon(isReady ? Icons.check_circle : Icons.task_alt, size: 17), label: Text(isReady ? 'Ready for Pickup' : 'Mark Order Ready'), style: OutlinedButton.styleFrom(foregroundColor: OxroColors.blueBright, side: const BorderSide(color: Color(0xFFBFDBFE)), backgroundColor: isReady ? const Color(0xFFEFF6FF) : null, padding: const EdgeInsets.symmetric(vertical: 10)))),
    ]));
  }

  Widget _readyCard() => OxroCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [ClipRRect(borderRadius: BorderRadius.circular(9), child: Image.asset('assets/images/royal_kitchens_thali.jpg', width: 48, height: 48, fit: BoxFit.cover)), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('#OXR-1022', style: oxroHeadline(size: 11.5)), Text('Rider Vikram at counter • OTP 492', style: oxroBody(size: 10))])), Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), decoration: BoxDecoration(color: OxroColors.surfaceContainer, borderRadius: BorderRadius.circular(17)), child: Text('OTP 492', style: oxroHeadline(size: 9.5, color: OxroColors.blueBright)))]),
        const SizedBox(height: 13),
        Text('1x Margherita Pizza • 2x Garlic Bread', style: oxroBody(size: 12, color: OxroColors.onSurface)),
        const SizedBox(height: 13),
        SizedBox(width: double.infinity, child: OxroGradientButton(label: _handedOver ? 'Handed Over' : 'Confirm Rider Handover', icon: Icons.two_wheeler, onPressed: () { setState(() => _handedOver = true); oxroToast(context, 'Order handed over to rider'); })),
      ]));

  Widget _pastPanel() => Column(children: [
        OxroCard(padding: const EdgeInsets.all(12), child: Column(children: [
          Row(children: [const Icon(Icons.calendar_month, color: OxroColors.blueBright, size: 17), const SizedBox(width: 7), Expanded(child: Text('Filter by Date', style: oxroHeadline(size: 11.5))), InkWell(onTap: _pickDate, child: Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6), decoration: BoxDecoration(color: OxroColors.surfaceLow, borderRadius: BorderRadius.circular(8), border: Border.all(color: OxroColors.outline)), child: Row(children: [Text('${_selectedDate.day.toString().padLeft(2, '0')}/${_selectedDate.month.toString().padLeft(2, '0')}/${_selectedDate.year}', style: oxroBody(size: 10, color: OxroColors.navy, weight: FontWeight.w600)), const SizedBox(width: 4), const Icon(Icons.date_range, size: 14, color: OxroColors.blueBright)]))) ]),
          const SizedBox(height: 11),
          SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [
            _datePill('all', 'All'), const SizedBox(width: 6), _datePill('today', 'Today'), const SizedBox(width: 6), _datePill('yesterday', 'Yesterday'), const SizedBox(width: 6), _datePill('week', 'This Week'),
          ])),
          const Divider(height: 18),
          Row(children: [Expanded(child: Text('Showing ${_visiblePast.length} past order${_visiblePast.length == 1 ? '' : 's'}', style: oxroBody(size: 9.8))), Text('Total: ₹${_pastTotal.toString()}', style: oxroHeadline(size: 10.5, color: OxroColors.onSurface))]),
        ])),
        const SizedBox(height: 10),
        if (_visiblePast.isEmpty)
          OxroCard(padding: const EdgeInsets.all(22), child: Column(children: [const Icon(Icons.event_busy, size: 28, color: OxroColors.muted), const SizedBox(height: 7), Text('No past orders on this date', style: oxroHeadline(size: 12.5)), Text('Try selecting All or another date above.', style: oxroBody(size: 10.5))]))
        else
          ..._visiblePast.map(_pastCard),
      ]);

  Widget _datePill(String id, String label) {
    final selected = _dateFilter == id;
    return InkWell(onTap: () => setState(() => _dateFilter = id), borderRadius: BorderRadius.circular(20), child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(gradient: selected ? oxroButtonGradient : null, color: selected ? null : OxroColors.surfaceContainer, borderRadius: BorderRadius.circular(20)), child: Text(label, style: oxroHeadline(size: 10, color: selected ? Colors.white : OxroColors.mutedText))));
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(context: context, initialDate: _selectedDate, firstDate: DateTime(2025, 1, 1), lastDate: DateTime(2027, 12, 31));
    if (date != null && mounted) setState(() { _selectedDate = date; _dateFilter = 'iso'; });
  }

  Widget _pastCard(_PastOrder order) => OxroCard(margin: const EdgeInsets.only(bottom: 9), padding: const EdgeInsets.all(12), child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Flexible(child: Text('#${order.id} • ${order.itemCount}', style: oxroHeadline(size: 10.7), maxLines: 1, overflow: TextOverflow.ellipsis)), const SizedBox(width: 5), Text(order.time, style: oxroBody(size: 8.8, color: OxroColors.blueBright))]),
          const SizedBox(height: 5),
          Text('${order.customer} • ${order.payment} • ₹${order.amount}', style: oxroBody(size: 9.5), maxLines: 2, overflow: TextOverflow.ellipsis),
        ])),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: OxroColors.surfaceContainer, borderRadius: BorderRadius.circular(20)), child: Text('Delivered', style: oxroHeadline(size: 9, color: OxroColors.blueBright))), const SizedBox(height: 4), TextButton(onPressed: () => _showOrderDetail(order.id, order.customer, order.phone, order.payment, '₹${order.amount}', order.items, order.note), style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap), child: Text('Details', style: oxroHeadline(size: 10, color: OxroColors.blueBright)))]),
      ]));

  void _showOrderDetail(String id, String customer, String phone, String payment, String total, String items, String note) {
    showModalBottomSheet<void>(context: context, isScrollControlled: true, useSafeArea: true, backgroundColor: Colors.transparent, builder: (context) => Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: OxroColors.outline, borderRadius: BorderRadius.circular(4)))),
        const SizedBox(height: 12),
        Row(children: [Expanded(child: Text('Order #$id', style: oxroHeadline(size: 17))), IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close, color: OxroColors.muted))]),
        const SizedBox(height: 8),
        _detailRow('Customer', customer), _detailRow('Phone', phone), _detailRow('Payment', payment), _detailRow('Total', total, valueColor: OxroColors.blueBright),
        const Divider(height: 22),
        Text('Items', style: oxroHeadline(size: 12)), const SizedBox(height: 5), Text(items, style: oxroBody(size: 11.5, color: OxroColors.onSurface)),
        const SizedBox(height: 12),
        Text('Kitchen Note', style: oxroHeadline(size: 12)), const SizedBox(height: 5), Text(note, style: oxroBody(size: 11, color: OxroColors.mutedText)),
        const SizedBox(height: 18),
        OxroGradientButton(label: 'Done', onPressed: () => Navigator.pop(context)),
      ]),
    ));
  }

  Widget _detailRow(String label, String value, {Color? valueColor}) => Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Row(children: [Expanded(child: Text(label, style: oxroBody(size: 11))), Text(value, style: oxroHeadline(size: 11, color: valueColor ?? OxroColors.onSurface))]));

  String _itemsText(List<(String, int)> items) => items.map((item) => '${item.$1} (₹${item.$2})').join(', ');
}

class _Order {
  const _Order({required this.id, required this.customer, required this.customerMeta, required this.amount, required this.image, required this.payment, required this.paymentDetail, required this.prep, required this.items, required this.phone, required this.note});
  final String id, customer, customerMeta, image, payment, paymentDetail, phone, note;
  final int amount, prep;
  final List<(String, int)> items;
}

class _PastOrder {
  const _PastOrder({required this.id, required this.itemCount, required this.time, required this.customer, required this.payment, required this.amount, required this.dateGroup, required this.date, required this.phone, required this.items, required this.note});
  final String id, itemCount, time, customer, payment, dateGroup, phone, items, note;
  final int amount;
  final DateTime date;
}
