import 'package:flutter/foundation.dart';
import '../data/dineout_models.dart';

class DineOutStore extends ChangeNotifier {
  bool accepting = true;
  bool masterLive = true;
  bool walkInBuffer = true;
  bool preOrderEnabled = true;
  String confirmMode = 'instant';
  int holdTime = 15;
  int maxParty = 8;
  String zoneFilter = 'All';

  final List<Booking> bookings = [
    Booking(
      id: 'B1', tableId: 'T4', guestName: 'Karthik Subramanian', phone: '+91 98401 44820',
      guests: 4, time: 'Today, 7:30 PM', slotRange: '7:30 PM \u2013 9:00 PM', eta: 'Arriving in 18m',
      status: 'New Request', offer: '15% Off', tier: 'OXRO Gold', history: '12th Dine-Out visit \u2022 4.9\u2605 guest',
      zone: 'Window Booth', diet: 'Mixed Menu', notes: 'Window booth preferred \u2022 Birthday celebration setup',
      dishes: const [BookingDish(name: 'Hyderabadi Chicken Biryani', qty: 2, price: 280, veg: false), BookingDish(name: 'Garlic Butter Naan', qty: 2, price: 60, veg: true)],
    ),
    Booking(
      id: 'B2', tableId: 'T2', guestName: 'Ananya Krishnan', phone: '+91 98842 11904',
      guests: 2, time: 'Today, 8:00 PM', slotRange: '8:00 PM \u2013 9:15 PM', eta: 'Arriving in 48m',
      status: 'Confirmed', offer: 'Standard', tier: 'Verified Guest', history: '5th Dine-Out visit \u2022 4.8\u2605 guest',
      zone: 'Quiet Corner', diet: 'Pure Veg', notes: 'Quiet corner table requested \u2022 Pure Veg preference', dishes: const [],
    ),
    Booking(
      id: 'B3', tableId: 'T9', guestName: 'Vikramaditya R.', phone: '+91 97908 66312',
      guests: 6, time: 'Today, 8:45 PM', slotRange: '8:45 PM \u2013 10:15 PM', eta: 'Arriving in 1h 33m',
      status: 'Confirmed', offer: '\u20B9300 Off', tier: 'OXRO Pro', history: '19th Dine-Out visit \u2022 5.0\u2605 guest',
      zone: 'Family Lounge', diet: 'Family Dining', notes: 'High chair x1 needed for toddler \u2022 App pre-order paid',
      dishes: const [BookingDish(name: 'Paneer Tikka Masala', qty: 3, price: 210, veg: true), BookingDish(name: 'Fresh Mint Lime Soda', qty: 3, price: 80, veg: true)],
    ),
  ];

  final List<DiningTable> tables = [
    DiningTable(id: 'T1', seats: 2, zone: 'Window Booth'),
    DiningTable(id: 'T2', seats: 2, zone: 'Window Booth', status: 'reserved'),
    DiningTable(id: 'T3', seats: 4, zone: 'Main Hall', status: 'seated'),
    DiningTable(id: 'T4', seats: 4, zone: 'Window Booth', status: 'reserved'),
    DiningTable(id: 'T5', seats: 4, zone: 'Main Hall'),
    DiningTable(id: 'T6', seats: 4, zone: 'Main Hall', status: 'seated'),
    DiningTable(id: 'T7', seats: 6, zone: 'Family Lounge', status: 'seated'),
    DiningTable(id: 'T8', seats: 4, zone: 'Main Hall'),
    DiningTable(id: 'T9', seats: 6, zone: 'Family Lounge', status: 'reserved'),
    DiningTable(id: 'T10', seats: 2, zone: 'Window Booth', status: 'seated'),
    DiningTable(id: 'T11', seats: 4, zone: 'Main Hall'),
    DiningTable(id: 'T12', seats: 6, zone: 'Family Lounge', status: 'seated', active: false),
  ];

  final List<DiningOrder> activeOrders = [
    DiningOrder(tableId: 'T3', guestName: 'Meenakshi Sundaram', guests: 3, source: 'OXRO App', items: [
      OrderLine(id: 't3-1', name: 'Hyderabadi Chicken Biryani', qty: 2, rate: 280, regularRate: 320, veg: false, category: 'biryani', status: 'Served'),
      OrderLine(id: 't3-2', name: 'Paneer Tikka Masala', qty: 1, rate: 210, regularRate: 250, veg: true, category: 'starters', status: 'Served'),
      OrderLine(id: 't3-3', name: 'Fresh Mint Lime Soda', qty: 3, rate: 80, regularRate: 90, veg: true, category: 'drinks', status: 'Served'),
      OrderLine(id: 't3-4', name: 'Pepper Chicken Roast', qty: 3, rate: 210, regularRate: 240, veg: false, category: 'starters', status: 'Preparing'),
    ]),
    DiningOrder(tableId: 'T7', guestName: 'Praveen Raj & Team', guests: 5, source: 'Table QR', items: [
      OrderLine(id: 't7-1', name: 'Paneer Tikka Masala', qty: 3, rate: 210, regularRate: 250, veg: true, category: 'starters', status: 'Preparing'),
      OrderLine(id: 't7-2', name: 'Garlic Butter Naan', qty: 4, rate: 60, regularRate: 70, veg: true, category: 'breads', status: 'Preparing'),
      OrderLine(id: 't7-3', name: 'Hyderabadi Chicken Biryani', qty: 5, rate: 404, regularRate: 440, veg: false, category: 'biryani', status: 'New from App'),
    ], kitchenStage: 'Preparing'),
  ];

  final List<HistoryEntry> history = [
    HistoryEntry(id: '#DO-2048', guestName: 'Meenakshi Sundaram', tableId: 'T3', guests: 3, dateLabel: 'Today, 7:15 PM \u2022 48m stay', dateGroup: 'today', paymentMode: 'Paid via OXRO App', completed: true, items: _t3HistoryItems(), summary: const BillSummary(regularTotal: 1880, menuSavings: 240, subtotal: 1640, offerDiscount: 246, taxable: 1394, gst: 70, cgst: 35, sgst: 35, platformFee: 70, feeGst: 13, grandTotal: 1547, totalSavings: 486)),
    HistoryEntry(id: '#DO-2045', guestName: 'Praveen Raj & Team', tableId: 'T7', guests: 5, dateLabel: 'Today, 5:40 PM \u2022 62m stay', dateGroup: 'today', paymentMode: 'Paid at Counter \u2022 UPI', completed: true, items: _t7HistoryItems(), summary: const BillSummary(regularTotal: 3150, menuSavings: 398, subtotal: 2752, offerDiscount: 0, taxable: 2752, gst: 138, cgst: 69, sgst: 69, platformFee: 0, feeGst: 0, grandTotal: 2890, totalSavings: 398)),
    HistoryEntry(id: '#DO-2041', guestName: 'Divya Bharathi', tableId: 'T1', guests: 2, dateLabel: 'Yesterday, 9:10 PM \u2022 35m stay', dateGroup: 'yesterday', paymentMode: 'Paid at Counter \u2022 Cash', completed: true, items: [OrderLine(id: 'h1', name: 'Masala Dosa', qty: 2, rate: 120, regularRate: 140, veg: true, category: 'tiffin'), OrderLine(id: 'h2', name: 'Paneer Butter Masala', qty: 1, rate: 160, regularRate: 180, veg: true, category: 'curry'), OrderLine(id: 'h3', name: 'Filter Coffee', qty: 2, rate: 40, regularRate: 50, veg: true, category: 'drinks')], summary: const BillSummary(regularTotal: 780, menuSavings: 75, subtotal: 705, offerDiscount: 0, taxable: 705, gst: 35, cgst: 17, sgst: 18, platformFee: 0, feeGst: 0, grandTotal: 740, totalSavings: 75)),
    HistoryEntry(id: '#DO-2039', guestName: 'Senthil Nathan', tableId: 'T4', guests: 2, dateLabel: 'Yesterday, 8:20 PM', dateGroup: 'yesterday', paymentMode: 'Cancelled \u2022 No show', completed: false, items: [], summary: _zeroSummary()),
    HistoryEntry(id: '#DO-2036', guestName: 'Kavitha Murali', tableId: 'T9', guests: 6, dateLabel: 'Yesterday, 1:30 PM \u2022 55m stay', dateGroup: 'yesterday', paymentMode: 'Paid via OXRO App', completed: true, items: [OrderLine(id: 'h4', name: 'Mutton Biryani', qty: 3, rate: 404, regularRate: 440, veg: false, category: 'biryani'), OrderLine(id: 'h5', name: 'Pepper Chicken Roast', qty: 3, rate: 210, regularRate: 240, veg: false, category: 'starters'), OrderLine(id: 'h6', name: 'Fresh Lime Soda', qty: 6, rate: 80, regularRate: 90, veg: true, category: 'drinks')], summary: const BillSummary(regularTotal: 3920, menuSavings: 663, subtotal: 3257, offerDiscount: 0, taxable: 3257, gst: 163, cgst: 81, sgst: 82, platformFee: 163, feeGst: 30, grandTotal: 3613, totalSavings: 663)),
    HistoryEntry(id: '#DO-2032', guestName: 'Arunachalam K.', tableId: 'T2', guests: 2, dateLabel: 'This week, 12:45 PM', dateGroup: 'week', paymentMode: 'Cancelled \u2022 Declined', completed: false, items: [], summary: _zeroSummary()),
  ];

  final List<DiningShift> shifts = [
    DiningShift(name: 'Lunch Service', start: '12:00', end: '15:30', tables: 8),
    DiningShift(name: 'Evening Snacks', start: '16:00', end: '18:30', tables: 6),
    DiningShift(name: 'Dinner Peak', start: '19:00', end: '23:00', tables: 12),
  ];

  final List<DiningOffer> offers = [
    DiningOffer(title: 'Flat 15% Off on Bill', hours: 'All Dining Hours', minBill: 'Min \u20B9500'),
    DiningOffer(title: 'Off-Peak 25% Off', hours: 'Off-Peak (3\u20137 PM)', minBill: 'No Min Bill'),
  ];

  static List<OrderLine> _t3HistoryItems() => [
    OrderLine(id: 'ht31', name: 'Hyderabadi Chicken Biryani', qty: 2, rate: 280, regularRate: 320, veg: false, category: 'biryani'),
    OrderLine(id: 'ht32', name: 'Paneer Tikka Masala', qty: 1, rate: 210, regularRate: 250, veg: true, category: 'starters'),
    OrderLine(id: 'ht33', name: 'Fresh Mint Lime Soda', qty: 3, rate: 80, regularRate: 90, veg: true, category: 'drinks'),
    OrderLine(id: 'ht34', name: 'Pepper Chicken Roast', qty: 3, rate: 210, regularRate: 240, veg: false, category: 'starters'),
  ];
  static List<OrderLine> _t7HistoryItems() => [
    OrderLine(id: 'ht71', name: 'Paneer Tikka Masala', qty: 3, rate: 210, regularRate: 250, veg: true, category: 'starters'),
    OrderLine(id: 'ht72', name: 'Garlic Butter Naan', qty: 4, rate: 60, regularRate: 70, veg: true, category: 'breads'),
    OrderLine(id: 'ht73', name: 'Hyderabadi Chicken Biryani', qty: 5, rate: 404, regularRate: 440, veg: false, category: 'biryani'),
  ];
  static BillSummary _zeroSummary() => const BillSummary(regularTotal: 0, menuSavings: 0, subtotal: 0, offerDiscount: 0, taxable: 0, gst: 0, cgst: 0, sgst: 0, platformFee: 0, feeGst: 0, grandTotal: 0, totalSavings: 0);

  static final catalog = <OrderLine>[
    OrderLine(id: 'D1', name: 'Hyderabadi Chicken Biryani', qty: 0, rate: 280, regularRate: 320, veg: false, category: 'biryani'),
    OrderLine(id: 'D2', name: 'Pepper Chicken Roast', qty: 0, rate: 220, regularRate: 250, veg: false, category: 'starters'),
    OrderLine(id: 'D3', name: 'Paneer Tikka Masala', qty: 0, rate: 210, regularRate: 250, veg: true, category: 'starters'),
    OrderLine(id: 'D4', name: 'Garlic Butter Naan', qty: 0, rate: 60, regularRate: 70, veg: true, category: 'breads'),
    OrderLine(id: 'D5', name: 'Fresh Mint Lime Soda', qty: 0, rate: 80, regularRate: 90, veg: true, category: 'drinks'),
  ];

  Booking? bookingById(String id) {
    for (final b in bookings) { if (b.id == id) return b; }
    return null;
  }

  DiningTable? tableById(String id) {
    for (final t in tables) { if (t.id == id) return t; }
    return null;
  }

  DiningOrder? orderByTable(String id) {
    for (final o in activeOrders) { if (o.tableId == id) return o; }
    return null;
  }

  int get occupiedTables => tables.where((t) => t.status == 'seated').length;
  int get seatedGuests => activeOrders.fold(0, (sum, o) => sum + o.guests);
  int get todayCovers => 42; // Matches the source screen's seeded demo KPI.

  void toggleAccepting() { accepting = !accepting; notifyListeners(); }
  void toggleMasterLive() { masterLive = !masterLive; accepting = masterLive; notifyListeners(); }
  void toggleWalkInBuffer() { walkInBuffer = !walkInBuffer; notifyListeners(); }
  void togglePreOrder() { preOrderEnabled = !preOrderEnabled; notifyListeners(); }
  void setConfirmMode(String value) { confirmMode = value; notifyListeners(); }
  void adjustHoldTime(int delta) { holdTime = (holdTime + delta).clamp(10, 30).toInt(); notifyListeners(); }
  void adjustMaxParty(int delta) { maxParty = (maxParty + delta).clamp(4, 12).toInt(); notifyListeners(); }
  void setZoneFilter(String zone) { zoneFilter = zone; notifyListeners(); }

  void acceptBooking(String id) {
    final booking = bookingById(id);
    if (booking == null || booking.status != 'New Request') return;
    booking.status = 'Confirmed';
    notifyListeners();
  }

  void declineBooking(String id) {
    final index = bookings.indexWhere((b) => b.id == id);
    if (index < 0) return;
    final booking = bookings.removeAt(index);
    final table = tableById(booking.tableId);
    if (table != null && table.status == 'reserved') table.status = 'free';
    history.insert(0, HistoryEntry(
      id: '#DO-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}', guestName: booking.guestName,
      tableId: booking.tableId, guests: booking.guests, dateLabel: 'Just now', dateGroup: 'today',
      paymentMode: 'Cancelled \u2022 Declined', completed: false, items: const [], summary: _zeroSummary(),
    ));
    notifyListeners();
  }

  bool checkInBooking(String id) {
    final index = bookings.indexWhere((b) => b.id == id);
    if (index < 0) return false;
    final b = bookings[index];
    final table = tableById(b.tableId);
    if (table == null || !table.active || (table.status == 'seated' && orderByTable(table.id) != null)) return false;
    final lines = <OrderLine>[];
    for (var i = 0; i < b.dishes.length; i++) {
      final d = b.dishes[i];
      lines.add(OrderLine(id: '${b.id}-$i', name: d.name, qty: d.qty, rate: d.price, regularRate: d.price, veg: d.veg, category: 'preorder', status: b.prepStarted ? 'Preparing' : 'New from App'));
    }
    activeOrders.insert(0, DiningOrder(tableId: b.tableId, guestName: b.guestName, guests: b.guests, source: 'OXRO App', items: lines, kitchenStage: b.prepStarted ? 'Preparing' : 'New from App'));
    table.status = 'seated';
    bookings.removeAt(index);
    notifyListeners();
    return true;
  }

  bool seatWalkIn({required String name, required int guests, required String tableId}) {
    final table = tableById(tableId);
    if (table == null || !table.active || table.status != 'free' || table.seats < guests || guests > maxParty) return false;
    table.status = 'seated';
    activeOrders.insert(0, DiningOrder(tableId: tableId, guestName: name.trim().isEmpty ? 'Walk-in Guest' : name.trim(), guests: guests, source: 'Walk-in', items: []));
    notifyListeners();
    return true;
  }

  void cycleFloorTable(String id) {
    final table = tableById(id);
    if (table == null || !table.active) return;
    if (table.status == 'free') {
      table.status = 'reserved';
      notifyListeners();
      return;
    }
    if (table.status == 'reserved') {
      // If this table belongs to an existing reservation, check that guest in
      // rather than creating a duplicate walk-in while leaving the booking open.
      final booking = bookings.where((b) => b.tableId == id).firstOrNull;
      if (booking != null) {
        checkInBooking(booking.id);
        return;
      }
      if (orderByTable(id) == null) {
        table.status = 'seated';
        activeOrders.insert(0, DiningOrder(tableId: id, guestName: 'Walk-in Guest', guests: table.seats, source: 'Walk-in', items: []));
      }
      notifyListeners();
      return;
    }
    table.status = 'free';
    activeOrders.removeWhere((o) => o.tableId == id);
    notifyListeners();
  }

  void setBookingPrep(String id, bool value) {
    final b = bookingById(id);
    if (b == null) return;
    b.prepStarted = value;
    notifyListeners();
  }

  void advanceKitchen(String tableId) {
    final order = orderByTable(tableId);
    if (order == null) return;
    if (order.kitchenStage == 'New from App') {
      order.kitchenStage = 'Preparing';
      for (final item in order.items) { if (item.status == 'New from App') item.status = 'Preparing'; }
    } else if (order.kitchenStage == 'Preparing') {
      order.kitchenStage = 'Served';
      for (final item in order.items) { item.status = 'Served'; }
    }
    notifyListeners();
  }

  void addOrderQuantity(String tableId, String dishId, int delta) {
    final order = orderByTable(tableId);
    if (order == null || delta == 0) return;
    final matches = catalog.where((d) => d.id == dishId);
    if (matches.isEmpty) return;
    final dish = matches.first;
    // Extra KOT quantities are kept on a separate line, so increasing an
    // existing customer item never re-sends its original quantity to kitchen.
    final addonId = '${dish.id}-addon';
    final existing = order.items.where((item) => item.id == addonId).firstOrNull;
    if (existing == null && delta > 0) {
      final qty = delta.clamp(0, 99).toInt();
      order.items.add(OrderLine(id: addonId, name: dish.name, qty: qty, rate: dish.rate, regularRate: dish.regularRate, veg: dish.veg, category: dish.category, status: 'Preparing', isAddon: true, pendingAddonQty: qty));
    } else if (existing != null) {
      if (delta > 0) {
        final added = delta.clamp(0, 99 - existing.qty).toInt();
        existing.qty += added;
        existing.pendingAddonQty += added;
      } else if (existing.pendingAddonQty > 0) {
        final removed = (-delta).clamp(0, existing.pendingAddonQty).toInt();
        existing.qty -= removed;
        existing.pendingAddonQty -= removed;
      }
      existing.isAddon = existing.pendingAddonQty > 0;
      if (existing.qty == 0) order.items.remove(existing);
    }
    notifyListeners();
  }

  void sendExtraKot(String tableId) {
    final order = orderByTable(tableId);
    if (order == null) return;
    for (final item in order.items.where((i) => i.pendingAddonQty > 0)) {
      item.status = 'Preparing';
      item.pendingAddonQty = 0;
      item.isAddon = false;
    }
    if (order.kitchenStage == 'Served') order.kitchenStage = 'Preparing';
    notifyListeners();
  }

  BillSummary calculateBill(DiningOrder order, {bool? offerApplied, String? paymentMode}) {
    final regular = order.items.fold<int>(0, (s, i) => s + i.regularTotal);
    final subtotal = order.items.fold<int>(0, (s, i) => s + i.total);
    final menuSavings = regular - subtotal;
    final useOffer = offerApplied ?? order.offerApplied;
    final mode = paymentMode ?? order.paymentMode;
    final discount = useOffer ? (subtotal * .15).round() : 0;
    final taxable = subtotal - discount;
    final gst = (taxable * .05).round();
    final cash = mode == 'cash';
    final platform = cash ? 0 : (taxable * .05).round();
    final feeGst = cash ? 0 : (platform * .18).round();
    return BillSummary(
      regularTotal: regular, menuSavings: menuSavings, subtotal: subtotal,
      offerDiscount: discount, taxable: taxable, gst: gst, cgst: gst ~/ 2,
      sgst: gst - gst ~/ 2, platformFee: platform, feeGst: feeGst,
      grandTotal: taxable + gst + platform + feeGst,
      totalSavings: menuSavings + discount,
    );
  }

  InvoiceData invoiceForOrder(DiningOrder order, BillSummary summary, String paymentMode) => InvoiceData(
    invoiceNo: '#INV-${order.tableId.substring(1)}${DateTime.now().millisecondsSinceEpoch.toString().substring(9)}',
    guestName: order.guestName, tableId: order.tableId, guests: order.guests,
    dateLabel: DateTime.now().toLocal().toString().substring(0, 16),
    paymentMode: paymentMode, items: order.items.map(_copyLine).toList(), summary: summary,
  );

  InvoiceData invoiceForHistory(HistoryEntry entry) => InvoiceData(
    invoiceNo: entry.id.replaceFirst('#DO-', '#INV-'), guestName: entry.guestName,
    tableId: entry.tableId, guests: entry.guests, dateLabel: entry.dateLabel,
    paymentMode: entry.paymentMode, items: entry.items.map(_copyLine).toList(), summary: entry.summary,
  );


  void toggleOfferApplied(String tableId) {
    final order = orderByTable(tableId);
    if (order == null) return;
    order.offerApplied = !order.offerApplied;
    notifyListeners();
  }

  void setPaymentMode(String tableId, String mode) {
    final order = orderByTable(tableId);
    if (order == null) return;
    order.paymentMode = mode;
    notifyListeners();
  }

  void requestPayment(String tableId) {
    final order = orderByTable(tableId);
    if (order == null) return;
    order.paymentRequested = true;
    notifyListeners();
  }
  InvoiceData settleOrder(String tableId, String mode) {
    final order = orderByTable(tableId);
    if (order == null) throw StateError('This table has no active order.');
    final summary = calculateBill(order, paymentMode: mode);
    final data = invoiceForOrder(order, summary, _paymentLabel(mode));
    history.insert(0, HistoryEntry(
      id: '#DO-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      guestName: order.guestName, tableId: tableId, guests: order.guests,
      dateLabel: 'Today, ${TimeOfDayLabel.now()} \u2022 Dine-out', dateGroup: 'today',
      paymentMode: _paymentLabel(mode), completed: true, items: order.items.map(_copyLine).toList(), summary: summary,
    ));
    order.settled = true;
    activeOrders.remove(order);
    final table = tableById(tableId);
    if (table != null) table.status = 'free';
    notifyListeners();
    return data;
  }

  static String _paymentLabel(String mode) => switch (mode) {
    'cash' => 'Paid at Counter \u2022 Cash',
    'upi' => 'Paid at Counter \u2022 UPI',
    'card' => 'Paid at Counter \u2022 Card',
    _ => 'Paid via OXRO App',
  };

  static OrderLine _copyLine(OrderLine i) => OrderLine(id: i.id, name: i.name, qty: i.qty, rate: i.rate, regularRate: i.regularRate, veg: i.veg, category: i.category, status: i.status, isAddon: i.isAddon, pendingAddonQty: i.pendingAddonQty);

  bool addOrUpdateTable({required int? index, required String id, required int seats, required String zone}) {
    final normalized = id.trim().toUpperCase();
    if (normalized.isEmpty || seats < 1) return false;
    if (tables.asMap().entries.any((e) => e.key != index && e.value.id.toLowerCase() == normalized.toLowerCase())) return false;
    if (index == null) {
      tables.add(DiningTable(id: normalized, seats: seats, zone: zone));
    } else {
      final t = tables[index];
      if (t.id != normalized && (t.status != 'free' || bookings.any((b) => b.tableId == t.id) || orderByTable(t.id) != null)) return false;
      t.id = normalized; t.seats = seats; t.zone = zone;
    }
    notifyListeners(); return true;
  }
  void toggleTableActive(DiningTable table) { table.active = !table.active; notifyListeners(); }
  void deleteTable(DiningTable table) { if (table.status == 'seated' || bookings.any((b) => b.tableId == table.id)) return; tables.remove(table); notifyListeners(); }
  void toggleShift(DiningShift shift) { shift.open = !shift.open; notifyListeners(); }
  void adjustShiftTables(DiningShift shift, int delta) { final maxTables = tables.length < 2 ? 2 : tables.length; shift.tables = (shift.tables + delta).clamp(2, maxTables).toInt(); notifyListeners(); }
  void addOrUpdateShift({required int? index, required String name, required String start, required String end}) {
    if (name.trim().isEmpty || start == end) return;
    if (index == null) {
      shifts.add(DiningShift(name: name.trim(), start: start, end: end));
    } else {
      shifts[index]
        ..name = name.trim()
        ..start = start
        ..end = end;
    }
    notifyListeners();
  }
  void deleteShift(DiningShift shift) { shifts.remove(shift); notifyListeners(); }
  void toggleOffer(DiningOffer offer) { offer.active = !offer.active; notifyListeners(); }
  void addOrUpdateOffer({required int? index, required String title, required String hours, required String minBill}) {
    if (title.trim().isEmpty) return;
    if (index == null) {
      offers.insert(0, DiningOffer(title: title.trim(), hours: hours, minBill: minBill.trim().isEmpty ? 'No Min Bill' : minBill.trim()));
    } else {
      offers[index]
        ..title = title.trim()
        ..hours = hours
        ..minBill = minBill.trim().isEmpty ? 'No Min Bill' : minBill.trim();
    }
    notifyListeners();
  }
  void deleteOffer(DiningOffer offer) { if (offers.length > 1) offers.remove(offer); notifyListeners(); }
  void markSetupSaved() { notifyListeners(); }
}

class TimeOfDayLabel {
  static String now() {
    final n = DateTime.now();
    final h = n.hour % 12 == 0 ? 12 : n.hour % 12;
    return '$h:${n.minute.toString().padLeft(2, '0')} ${n.hour >= 12 ? 'PM' : 'AM'}';
  }
}

