import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/api/partner_api.dart';
import '../data/dineout_models.dart';

class DineOutStore extends ChangeNotifier {
  DineOutStore() {
    _restoreDiningSetup();
  }

  static const String _setupStorageKey = 'oxro_partner_dineout_setup_v3';
  bool _setupDirty = false;
  bool setupLoading = true;
  bool get setupDirty => _setupDirty;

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
    DiningTable(id: 'T11', seats: 6, zone: 'Main Hall'),
    DiningTable(id: 'T12', seats: 4, zone: 'Family Lounge', status: 'seated'),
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
    ], kitchenStage: 'New from App'),
  ];

  final List<HistoryEntry> history = [
    HistoryEntry(id: '#DO-2048', guestName: 'Meenakshi Sundaram', tableId: 'T3', guests: 3, dateLabel: 'Today, 7:15 PM \u2022 48m stay', dateGroup: 'today', paymentMode: 'Paid via OXRO App', completed: true, items: _t3HistoryItems(), summary: const BillSummary(regularTotal: 1880, menuSavings: 240, subtotal: 1640, offerDiscount: 246, taxable: 1394, gst: 70, cgst: 35, sgst: 35, platformFee: 70, feeGst: 13, grandTotal: 1547, totalSavings: 486), itemsSummary: '2x Hyderabadi Chicken Biryani, 1x Paneer Tikka Masala, 3x Fresh Mint Lime Soda, 3x Pepper Chicken Roast'),
    HistoryEntry(id: '#DO-2045', guestName: 'Praveen Raj & Team', tableId: 'T7', guests: 5, dateLabel: 'Today, 5:40 PM \u2022 62m stay', dateGroup: 'today', paymentMode: 'Paid at Counter \u2022 UPI', completed: true, items: _t7HistoryItems(), summary: const BillSummary(regularTotal: 3150, menuSavings: 398, subtotal: 2752, offerDiscount: 0, taxable: 2752, gst: 138, cgst: 69, sgst: 69, platformFee: 0, feeGst: 0, grandTotal: 2890, totalSavings: 398), itemsSummary: '1x Tandoori Platter, 4x Butter Naan, 2x Dal Makhani, 5x Masala Chaas'),
    HistoryEntry(id: '#DO-2041', guestName: 'Divya Bharathi', tableId: 'T1', guests: 2, dateLabel: 'Yesterday, 9:10 PM \u2022 35m stay', dateGroup: 'yesterday', paymentMode: 'Paid at Counter \u2022 Cash', completed: true, items: [OrderLine(id: 'h1', name: 'Masala Dosa', qty: 2, rate: 120, regularRate: 140, veg: true, category: 'tiffin'), OrderLine(id: 'h2', name: 'Paneer Butter Masala', qty: 1, rate: 160, regularRate: 180, veg: true, category: 'curry'), OrderLine(id: 'h3', name: 'Filter Coffee', qty: 2, rate: 40, regularRate: 50, veg: true, category: 'drinks')], summary: const BillSummary(regularTotal: 780, menuSavings: 75, subtotal: 705, offerDiscount: 0, taxable: 705, gst: 35, cgst: 17, sgst: 18, platformFee: 0, feeGst: 0, grandTotal: 740, totalSavings: 75), itemsSummary: '2x Masala Dosa, 1x Paneer Butter Masala, 2x Filter Coffee'),
    HistoryEntry(id: '#DO-2039', guestName: 'Senthil Nathan', tableId: 'T4', guests: 2, dateLabel: 'Yesterday, 8:20 PM', dateGroup: 'yesterday', paymentMode: 'Cancelled \u2022 No show', completed: false, items: [], summary: _zeroSummary(), itemsSummary: 'OXRO App Booking • Auto-released after 20 mins'),
    HistoryEntry(id: '#DO-2036', guestName: 'Kavitha Murali', tableId: 'T9', guests: 6, dateLabel: 'Yesterday, 1:30 PM \u2022 55m stay', dateGroup: 'yesterday', paymentMode: 'Paid via OXRO App', completed: true, items: [OrderLine(id: 'h4', name: 'Mutton Biryani', qty: 3, rate: 404, regularRate: 440, veg: false, category: 'biryani'), OrderLine(id: 'h5', name: 'Pepper Chicken Roast', qty: 3, rate: 210, regularRate: 240, veg: false, category: 'starters'), OrderLine(id: 'h6', name: 'Fresh Lime Soda', qty: 6, rate: 80, regularRate: 90, veg: true, category: 'drinks')], summary: const BillSummary(regularTotal: 3920, menuSavings: 663, subtotal: 3257, offerDiscount: 0, taxable: 3257, gst: 163, cgst: 81, sgst: 82, platformFee: 163, feeGst: 30, grandTotal: 3613, totalSavings: 663), itemsSummary: '3x Mutton Biryani, 3x Pepper Chicken Roast, 6x Fresh Lime Soda'),
    HistoryEntry(id: '#DO-2032', guestName: 'Arunachalam K.', tableId: 'T2', guests: 2, dateLabel: 'This week, 12:45 PM', dateGroup: 'week', paymentMode: 'Cancelled \u2022 Declined', completed: false, items: [], summary: _zeroSummary(), itemsSummary: 'OXRO App Booking • Declined'),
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

  void toggleAccepting() { accepting = !accepting; masterLive = accepting; _markSetupDirty(); }
  void toggleMasterLive() { masterLive = !masterLive; accepting = masterLive; _markSetupDirty(); }
  void toggleWalkInBuffer() { walkInBuffer = !walkInBuffer; _markSetupDirty(); }
  void togglePreOrder() { preOrderEnabled = !preOrderEnabled; _markSetupDirty(); }
  void setConfirmMode(String value) { confirmMode = value; _markSetupDirty(); }
  void adjustHoldTime(int delta) { holdTime = (holdTime + delta).clamp(10, 30).toInt(); _markSetupDirty(); }
  void adjustMaxParty(int delta) { maxParty = (maxParty + delta).clamp(4, 12).toInt(); _markSetupDirty(); }
  void setZoneFilter(String zone) { zoneFilter = zone; notifyListeners(); }

  void _markSetupDirty() {
    _setupDirty = true;
    notifyListeners();
  }

  Future<void> _restoreDiningSetup() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_setupStorageKey);
      if (raw == null || raw.isEmpty) return;
      final saved = jsonDecode(raw);
      if (saved is! Map<String, dynamic>) return;

      masterLive = saved['masterLive'] is bool ? saved['masterLive'] as bool : masterLive;
      accepting = masterLive;
      walkInBuffer = saved['walkInBuffer'] is bool ? saved['walkInBuffer'] as bool : walkInBuffer;
      preOrderEnabled = saved['preOrderEnabled'] is bool ? saved['preOrderEnabled'] as bool : preOrderEnabled;
      confirmMode = saved['confirmMode'] is String ? saved['confirmMode'] as String : confirmMode;
      holdTime = (saved['holdTime'] as num?)?.toInt() ?? holdTime;
      maxParty = (saved['maxParty'] as num?)?.toInt() ?? maxParty;
      zoneFilter = saved['zoneFilter']?.toString() ?? zoneFilter;

      final existingStatuses = <String, String>{for (final table in tables) table.id: table.status};
      final savedTables = saved['tables'];
      if (savedTables is List) {
        final restored = <DiningTable>[];
        for (final value in savedTables.whereType<Map>()) {
          final id = value['id']?.toString() ?? '';
          final zone = value['zone']?.toString() ?? 'Main Hall';
          final seats = (value['seats'] as num?)?.toInt() ?? 4;
          if (id.isEmpty || seats < 1) continue;
          restored.add(DiningTable(
            id: id,
            seats: seats,
            zone: zone,
            // Table occupancy is runtime state, not dining configuration.
            // Preserve the current session status; newly configured tables start free.
            status: existingStatuses[id] ?? 'free',
            active: value['active'] is bool ? value['active'] as bool : true,
          ));
        }
        if (restored.isNotEmpty) {
          tables
            ..clear()
            ..addAll(restored);
        }
      }

      final savedShifts = saved['shifts'];
      if (savedShifts is List) {
        final restored = <DiningShift>[];
        for (final value in savedShifts.whereType<Map>()) {
          final name = value['name']?.toString() ?? '';
          final start = value['start']?.toString() ?? '';
          final end = value['end']?.toString() ?? '';
          if (name.isEmpty || start.isEmpty || end.isEmpty) continue;
          restored.add(DiningShift(
            name: name,
            start: start,
            end: end,
            open: value['open'] is bool ? value['open'] as bool : true,
            tables: (value['tables'] as num?)?.toInt() ?? 8,
          ));
        }
        if (restored.isNotEmpty) {
          shifts
            ..clear()
            ..addAll(restored);
        }
      }

      final savedOffers = saved['offers'];
      if (savedOffers is List) {
        final restored = <DiningOffer>[];
        for (final value in savedOffers.whereType<Map>()) {
          final title = value['title']?.toString() ?? '';
          if (title.isEmpty) continue;
          restored.add(DiningOffer(
            title: title,
            hours: value['hours']?.toString() ?? 'All Dining Hours',
            minBill: value['minBill']?.toString() ?? 'No Min Bill',
            active: value['active'] is bool ? value['active'] as bool : true,
          ));
        }
        if (restored.isNotEmpty) {
          offers
            ..clear()
            ..addAll(restored);
        }
      }
      _setupDirty = false;
    } catch (_) {
      // A malformed local setup snapshot must never stop the Dine-Out pages.
    } finally {
      setupLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveSetup() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final snapshot = <String, Object>{
        'version': 3,
        'masterLive': masterLive,
        'walkInBuffer': walkInBuffer,
        'preOrderEnabled': preOrderEnabled,
        'confirmMode': confirmMode,
        'holdTime': holdTime,
        'maxParty': maxParty,
        'zoneFilter': zoneFilter,
        'tables': tables.map((table) => {
          'id': table.id,
          'seats': table.seats,
          'zone': table.zone,
          'active': table.active,
        }).toList(),
        'shifts': shifts.map((shift) => {
          'name': shift.name,
          'start': shift.start,
          'end': shift.end,
          'open': shift.open,
          'tables': shift.tables,
        }).toList(),
        'offers': offers.map((offer) => {
          'title': offer.title,
          'hours': offer.hours,
          'minBill': offer.minBill,
          'active': offer.active,
        }).toList(),
      };
      final saved = await prefs.setString(_setupStorageKey, jsonEncode(snapshot));
      if (saved) {
        _setupDirty = false;
        notifyListeners();
      }
      return saved;
    } catch (_) {
      return false;
    }
  }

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
      paymentMode: 'Cancelled \u2022 Declined', completed: false, items: const [], summary: _zeroSummary(), itemsSummary: 'OXRO App Booking • Declined',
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

  BillSummary calculateBill(DiningOrder order, {bool? offerApplied}) {
    final regular = order.items.fold<int>(0, (sum, item) => sum + item.regularTotal);
    final subtotal = order.items.fold<int>(0, (sum, item) => sum + item.total);
    final menuSavings = regular - subtotal;
    final useOffer = offerApplied ?? order.offerApplied;
    final discount = useOffer ? (subtotal * .15).round() : 0;
    final taxable = subtotal - discount;
    final gst = (taxable * .05).round();

    // The Dine-Out bill uses one fixed platform fee; payment collection itself
    // stays outside this flow and is only requested from the guest.
    const platformFee = 5;
    final platformFeeGst = (platformFee * .18).round();

    return BillSummary(
      regularTotal: regular,
      menuSavings: menuSavings,
      subtotal: subtotal,
      offerDiscount: discount,
      taxable: taxable,
      gst: gst,
      cgst: gst ~/ 2,
      sgst: gst - gst ~/ 2,
      platformFee: platformFee,
      feeGst: platformFeeGst,
      grandTotal: taxable + gst + platformFee + platformFeeGst,
      totalSavings: menuSavings + discount,
    );
  }

  InvoiceData invoiceForOrder(DiningOrder order, BillSummary summary, String paymentMode) => InvoiceData(
    invoiceNo: '#INV-${order.tableId.substring(1)}${DateTime.now().millisecondsSinceEpoch.toString().substring(9)}',
    guestName: order.guestName, tableId: order.tableId, guests: order.guests,
    dateLabel: DateTime.now().toLocal().toString().substring(0, 16),
    paymentMode: paymentMode, items: order.items.map(_copyLine).toList(), summary: summary, isPaid: false,
  );

  InvoiceData invoiceForHistory(HistoryEntry entry) => InvoiceData(
    invoiceNo: entry.id.replaceFirst('#DO-', '#INV-'), guestName: entry.guestName,
    tableId: entry.tableId, guests: entry.guests, dateLabel: entry.dateLabel,
    paymentMode: entry.paymentMode, items: entry.items.map(_copyLine).toList(), summary: entry.summary, itemsSummary: entry.itemsSummary, isPaid: true,
  );


  void toggleOfferApplied(String tableId) {
    final order = orderByTable(tableId);
    if (order == null) return;
    order.offerApplied = !order.offerApplied;
    notifyListeners();
  }

  void requestPayment(String tableId) {
    final order = orderByTable(tableId);
    if (order == null) return;
    order.paymentRequested = true;
    notifyListeners();
  }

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
    _markSetupDirty(); return true;
  }
  void toggleTableActive(DiningTable table) { table.active = !table.active; _markSetupDirty(); }
  void deleteTable(DiningTable table) { if (table.status == 'seated' || bookings.any((b) => b.tableId == table.id)) return; tables.remove(table); _markSetupDirty(); }
  void toggleShift(DiningShift shift) { shift.open = !shift.open; _markSetupDirty(); }
  void adjustShiftTables(DiningShift shift, int delta) { final maxTables = tables.length < 2 ? 2 : tables.length; shift.tables = (shift.tables + delta).clamp(2, maxTables).toInt(); _markSetupDirty(); }
  void addOrUpdateShift({required int? index, required String name, required String start, required String end, int? tablesAllocated}) {
    if (name.trim().isEmpty || start == end) return;
    if (index == null) {
      shifts.add(DiningShift(name: name.trim(), start: start, end: end, tables: tablesAllocated ?? 8));
    } else {
      final current = shifts[index];
      current
        ..name = name.trim()
        ..start = start
        ..end = end
        ..tables = tablesAllocated ?? current.tables;
    }
    _markSetupDirty();
  }
  void deleteShift(DiningShift shift) { shifts.remove(shift); _markSetupDirty(); }
  void toggleOffer(DiningOffer offer) { offer.active = !offer.active; _markSetupDirty(); }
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
    _markSetupDirty();
  }
  void deleteOffer(DiningOffer offer) { if (offers.length > 1) offers.remove(offer); _markSetupDirty(); }
  void markSetupSaved() { _setupDirty = false; notifyListeners(); }

  /// Best-effort sync from partner dineout backend. Keeps local seed/fallback
  /// state when the API is unavailable or unauthenticated.
  Future<void> syncFromApi() async {
    try {
      final setup = await PartnerApi.get('/partner/v1/dineout/setup');
      final body = setup.body;
      final settings = body['settings'];
      if (settings is Map) {
        final s = Map<String, dynamic>.from(settings);
        masterLive = s['masterLive'] is bool ? s['masterLive'] as bool : masterLive;
        accepting = masterLive;
        if (s['walkInBuffer'] is bool) walkInBuffer = s['walkInBuffer'] as bool;
        if (s['preOrderEnabled'] is bool) preOrderEnabled = s['preOrderEnabled'] as bool;
        if (s['confirmMode'] is String) confirmMode = s['confirmMode'] as String;
        if (s['holdTime'] is num) holdTime = (s['holdTime'] as num).toInt();
        if (s['maxParty'] is num) maxParty = (s['maxParty'] as num).toInt();
        if (s['zoneFilter'] is String) zoneFilter = s['zoneFilter'] as String;
      }
      final t = body['tables'];
      if (t is List && t.isNotEmpty) {
        final parsed = <DiningTable>[];
        for (final row in t) {
          if (row is! Map) continue;
          final id = row['id']?.toString() ?? '';
          if (id.isEmpty) continue;
          final seats = row['seats'] is num ? (row['seats'] as num).toInt() : 4;
          final zone = row['zone']?.toString() ?? 'Main Hall';
          final status = row['status']?.toString() ?? 'free';
          final active = row['active'] is bool ? row['active'] as bool : true;
          parsed.add(DiningTable(id: id, seats: seats < 1 ? 4 : seats, zone: zone, status: status, active: active));
        }
        if (parsed.isNotEmpty) { tables..clear()..addAll(parsed); }
      }
      final sh = body['shifts'];
      if (sh is List && sh.isNotEmpty) {
        final parsed = <DiningShift>[];
        for (final row in sh) {
          if (row is! Map) continue;
          final name = row['name']?.toString() ?? '';
          final start = row['start']?.toString() ?? '';
          final end = row['end']?.toString() ?? '';
          if (name.isEmpty || start.isEmpty || end.isEmpty) continue;
          parsed.add(DiningShift(name: name, start: start, end: end, open: row['open'] is bool ? row['open'] as bool : true, tables: row['tables'] is num ? (row['tables'] as num).toInt() : 8));
        }
        if (parsed.isNotEmpty) { shifts..clear()..addAll(parsed); }
      }
      final of = body['offers'];
      if (of is List && of.isNotEmpty) {
        final parsed = <DiningOffer>[];
        for (final row in of) {
          if (row is! Map) continue;
          final title = row['title']?.toString() ?? '';
          if (title.isEmpty) continue;
          parsed.add(DiningOffer(title: title, hours: row['hours']?.toString() ?? 'All Dining Hours', minBill: row['minBill']?.toString() ?? 'No Min Bill', active: row['active'] is bool ? row['active'] as bool : true));
        }
        if (parsed.isNotEmpty) { offers..clear()..addAll(parsed); }
      }

      try {
        final bRes = await PartnerApi.get('/partner/v1/dineout/bookings');
        final b = bRes.body['bookings'];
        if (b is List && b.isNotEmpty) {
          final parsed = <Booking>[];
          for (final row in b) {
            if (row is! Map) continue;
            final dishesRaw = row['dishes'];
            final dishes = <BookingDish>[];
            if (dishesRaw is List) {
              for (final d in dishesRaw) {
                if (d is! Map) continue;
                dishes.add(BookingDish(name: d['name']?.toString() ?? '', qty: d['qty'] is num ? (d['qty'] as num).toInt() : 0, price: d['price'] is num ? (d['price'] as num).toInt() : 0, veg: d['veg'] == true));
              }
            }
            parsed.add(Booking(id: row['id']?.toString() ?? '', tableId: row['tableId']?.toString() ?? '', guestName: row['guestName']?.toString() ?? '', phone: row['phone']?.toString() ?? '', guests: row['guests'] is num ? (row['guests'] as num).toInt() : 0, time: row['time']?.toString() ?? '', slotRange: row['slotRange']?.toString() ?? '', eta: row['eta']?.toString() ?? '', status: row['status']?.toString() ?? 'New Request', offer: row['offer']?.toString() ?? 'None', tier: row['tier']?.toString() ?? 'Regular', history: row['history']?.toString() ?? '', zone: row['zone']?.toString() ?? 'Main Hall', diet: row['diet']?.toString() ?? 'No Diet', notes: row['notes']?.toString() ?? '', dishes: dishes));
          }
          if (parsed.isNotEmpty) { bookings..clear()..addAll(parsed); }
        }
      } catch (_) {}

      try {
        final oRes = await PartnerApi.get('/partner/v1/dineout/orders');
        final o = oRes.body['orders'];
        if (o is List && o.isNotEmpty) {
          final parsed = <DiningOrder>[];
          for (final row in o) {
            if (row is! Map) continue;
            final itemsRaw = row['items'];
            final items = <OrderLine>[];
            if (itemsRaw is List) {
              for (final it in itemsRaw) {
                if (it is! Map) continue;
                items.add(OrderLine(id: it['id']?.toString() ?? '', name: it['name']?.toString() ?? '', qty: it['qty'] is num ? (it['qty'] as num).toInt() : 0, rate: it['rate'] is num ? (it['rate'] as num).toInt() : 0, regularRate: it['regularRate'] is num ? (it['regularRate'] as num).toInt() : 0, veg: it['veg'] == true, category: it['category']?.toString() ?? '', status: it['status']?.toString() ?? 'Preparing', isAddon: it['isAddon'] == true, pendingAddonQty: it['pendingAddonQty'] is num ? (it['pendingAddonQty'] as num).toInt() : 0));
              }
            }
            parsed.add(DiningOrder(tableId: row['tableId']?.toString() ?? '', guestName: row['guestName']?.toString() ?? '', guests: row['guests'] is num ? (row['guests'] as num).toInt() : 0, source: row['source']?.toString() ?? '', items: items, kitchenStage: row['kitchenStage']?.toString() ?? 'Preparing')
              ..paymentRequested = row['paymentRequested'] == true
              ..offerApplied = row['offerApplied'] != false);
          }
          if (parsed.isNotEmpty) { activeOrders..clear()..addAll(parsed); }
        }
      } catch (_) {}

      _setupDirty = false;
      notifyListeners();
    } catch (_) {
      // Keep local seed/fallback state when backend is unavailable.
    }
  }
}

class TimeOfDayLabel {
  static String now() {
    final n = DateTime.now();
    final h = n.hour % 12 == 0 ? 12 : n.hour % 12;
    return '$h:${n.minute.toString().padLeft(2, '0')} ${n.hour >= 12 ? 'PM' : 'AM'}';
  }
}

