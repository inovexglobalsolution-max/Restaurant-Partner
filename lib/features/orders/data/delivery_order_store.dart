import 'package:flutter/foundation.dart';

enum DeliveryOrderStatus { newOrder, preparing, ready, delivered, cancelled }

class DeliveryOrderItem {
  const DeliveryOrderItem({
    required this.name,
    required this.quantity,
    this.rate,
    this.cardLineTotal,
    this.description = '',
    this.imageAsset,
    this.isVegetarian = false,
  });

  final String name;
  final int quantity;
  final int? rate;
  final int? cardLineTotal;
  final String description;
  final String? imageAsset;
  final bool isVegetarian;

  int? get lineTotal => rate == null ? null : rate! * quantity;
  int get orderCardLineTotal => cardLineTotal ?? lineTotal ?? 0;
}

/// Demo-first delivery order state built from the supplied Stitch screens.
/// Replace this store with the live orders API when the backend is connected.
class DeliveryOrderRecord {
  const DeliveryOrderRecord({
    required this.id,
    required this.customerName,
    required this.dateLabel,
    required this.date,
    required this.paymentLabel,
    required this.paymentType,
    required this.displayAmount,
    required this.items,
    required this.status,
    this.customerPhone = '',
    this.distanceLabel = '',
    this.deliveryAddress = '',
    this.deliveryNote = '',
    this.riderName = 'Rider Pending',
    this.riderOtp = '',
    this.riderEta = '',
    this.statusSubtitle = '',
    this.prepMinutes = 0,
    this.packagingCharges = 0,
    this.invoiceDateLabel,
    this.invoiceDetailsAvailable = true,
  });

  final String id;
  final String customerName;
  final String customerPhone;
  final String dateLabel;
  final DateTime date;
  final String distanceLabel;
  final String deliveryAddress;
  final String deliveryNote;
  final String riderName;
  final String riderOtp;
  final String riderEta;
  final String statusSubtitle;
  final String paymentLabel;
  final String paymentType;
  final int displayAmount;
  final int prepMinutes;
  final int packagingCharges;
  final String? invoiceDateLabel;
  final bool invoiceDetailsAvailable;
  final List<DeliveryOrderItem> items;
  final DeliveryOrderStatus status;

  String get invoiceNumber => id.replaceFirst('OXR-', 'INV-');
  String get invoiceDate => invoiceDateLabel ?? dateLabel;
  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);
  String get itemSummary => items
      .map((item) => '${item.quantity}x ${item.name}')
      .join(', ');

  bool get hasRates => items.every((item) => item.rate != null);

  int? get itemSubtotal {
    if (!invoiceDetailsAvailable || !hasRates) return null;
    return items.fold<int>(0, (sum, item) => sum + item.lineTotal!);
  }

  int? get taxableValue => itemSubtotal == null
      ? null
      : itemSubtotal! + packagingCharges;

  int? get gstTotal => taxableValue == null
      ? null
      : (taxableValue! * 0.05).round();

  int? get cgst => gstTotal == null ? null : gstTotal! ~/ 2;
  int? get sgst => gstTotal == null ? null : gstTotal! - cgst!;

  int? get platformFee => itemSubtotal == null
      ? null
      : (itemSubtotal! * 0.15).round();

  int? get platformFeeGst => platformFee == null
      ? null
      : (platformFee! * 0.18).round();

  int? get invoiceTotal => itemSubtotal == null
      ? null
      : taxableValue! + gstTotal! + platformFee! + platformFeeGst!;

  int? get netPartnerSettlement => itemSubtotal == null
      ? null
      : itemSubtotal! + packagingCharges - platformFee!;

  DeliveryOrderRecord copyWith({
    DeliveryOrderStatus? status,
    String? statusSubtitle,
  }) {
    return DeliveryOrderRecord(
      id: id,
      customerName: customerName,
      customerPhone: customerPhone,
      dateLabel: dateLabel,
      date: date,
      distanceLabel: distanceLabel,
      deliveryAddress: deliveryAddress,
      deliveryNote: deliveryNote,
      riderName: riderName,
      riderOtp: riderOtp,
      riderEta: riderEta,
      paymentLabel: paymentLabel,
      paymentType: paymentType,
      displayAmount: displayAmount,
      prepMinutes: prepMinutes,
      packagingCharges: packagingCharges,
      invoiceDateLabel: invoiceDateLabel,
      invoiceDetailsAvailable: invoiceDetailsAvailable,
      items: items,
      statusSubtitle: statusSubtitle ?? this.statusSubtitle,
      status: status ?? this.status,
    );
  }
}

class DeliveryOrdersStore extends ChangeNotifier {
  DeliveryOrdersStore() : _orders = _seedOrders();

  final List<DeliveryOrderRecord> _orders;

  List<DeliveryOrderRecord> get allOrders => List.unmodifiable(_orders);

  DeliveryOrderRecord? orderById(String id) {
    for (final order in _orders) {
      if (order.id == id) return order;
    }
    return null;
  }

  List<DeliveryOrderRecord> get newOrders => _withStatus(
    DeliveryOrderStatus.newOrder,
  );

  List<DeliveryOrderRecord> get preparingOrders => _withStatus(
    DeliveryOrderStatus.preparing,
  );

  List<DeliveryOrderRecord> get readyOrders => _withStatus(
    DeliveryOrderStatus.ready,
  );

  List<DeliveryOrderRecord> get historyOrders {
    final result = _orders
        .where(
          (order) =>
              order.status == DeliveryOrderStatus.delivered ||
              order.status == DeliveryOrderStatus.cancelled,
        )
        .toList();
    result.sort((a, b) => b.date.compareTo(a.date));
    return result;
  }

  List<DeliveryOrderRecord> get todayDeliveredOrders => historyOrders
      .where(
        (order) =>
            order.status == DeliveryOrderStatus.delivered &&
            _sameDay(order.date, DateTime(2026, 12, 9)),
      )
      .toList();

  int get activeCount =>
      newOrders.length + preparingOrders.length + readyOrders.length;

  List<DeliveryOrderRecord> _withStatus(DeliveryOrderStatus status) =>
      _orders.where((order) => order.status == status).toList();

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  void acceptOrder(String id) => _setStatus(id, DeliveryOrderStatus.preparing);
  void rejectOrder(String id) => _setStatus(id, DeliveryOrderStatus.cancelled);
  void markReady(String id) => _setStatus(id, DeliveryOrderStatus.ready);
  void confirmHandover(String id) =>
      _setStatus(id, DeliveryOrderStatus.delivered);

  void advanceStatus(String id) {
    final order = orderById(id);
    if (order == null) return;
    switch (order.status) {
      case DeliveryOrderStatus.newOrder:
        acceptOrder(id);
        break;
      case DeliveryOrderStatus.preparing:
        markReady(id);
        break;
      case DeliveryOrderStatus.ready:
        confirmHandover(id);
        break;
      case DeliveryOrderStatus.delivered:
      case DeliveryOrderStatus.cancelled:
        return;
    }
  }

  void _setStatus(String id, DeliveryOrderStatus status) {
    final index = _orders.indexWhere((order) => order.id == id);
    if (index < 0 || _orders[index].status == status) return;
    final current = _orders[index];
    final subtitle = switch (status) {
      DeliveryOrderStatus.newOrder => 'Awaiting restaurant confirmation',
      DeliveryOrderStatus.preparing => 'Kitchen preparation in progress',
      DeliveryOrderStatus.ready => 'Packed and ready for rider handover',
      DeliveryOrderStatus.delivered => 'Order handed over to rider',
      DeliveryOrderStatus.cancelled => 'Order declined or cancelled',
    };
    _orders[index] = current.copyWith(status: status, statusSubtitle: subtitle);
    notifyListeners();
  }

  static List<DeliveryOrderRecord> _seedOrders() => [
    DeliveryOrderRecord(
      id: 'OXR-1025',
      customerName: 'Ravi Kumar',
      customerPhone: '+91 98401 23456',
      dateLabel: 'Today, 4 mins ago',
      date: DateTime(2026, 12, 9, 12, 36),
      distanceLabel: '1.8 km away',
      deliveryAddress:
          'Flat 4B, Lotus Residency, 2nd Main Rd, Anna Nagar East, Chennai - 600102',
      deliveryNote: 'Extra chutney on the side • Ring bell once',
      riderName: 'Rider Pending Assignment',
      riderEta: 'Auto-assigning nearest OXRO rider',
      statusSubtitle: 'Confirm within 2 mins • 15 mins prep',
      paymentLabel: 'Paid • UPI',
      paymentType: 'upi',
      displayAmount: 360,
      prepMinutes: 15,
      packagingCharges: 15,
      status: DeliveryOrderStatus.newOrder,
      items: const [
        DeliveryOrderItem(
          name: 'Chicken Biryani',
          quantity: 2,
          rate: 145,
          cardLineTotal: 320,
          description: 'Regular • With Raita & Salna',
          imageAsset: 'assets/images/orders/biryani.png',
          isVegetarian: false,
        ),
        DeliveryOrderItem(
          name: 'Masala Dosa',
          quantity: 1,
          rate: 34,
          cardLineTotal: 40,
          description: 'Crispy • Extra coconut chutney',
          imageAsset: 'assets/images/masala_dosa.jpg',
          isVegetarian: true,
        ),
      ],
    ),
    DeliveryOrderRecord(
      id: 'OXR-1026',
      customerName: 'Priya Lakshmi',
      customerPhone: '+91 98409 87654',
      dateLabel: 'Today, 9 mins ago',
      date: DateTime(2026, 12, 9, 12, 31),
      distanceLabel: '2.4 km away',
      deliveryAddress:
          'No. 18, Bharathi Nagar, 4th Street, T. Nagar, Chennai - 600017',
      deliveryNote: 'No onions in Paneer Butter Masala',
      riderName: 'Rider Pending Assignment',
      riderEta: 'Rider will be assigned on accept',
      statusSubtitle: 'Confirm within 3 mins • 18 mins prep',
      paymentLabel: 'Cash on Delivery',
      paymentType: 'cod',
      displayAmount: 280,
      prepMinutes: 18,
      packagingCharges: 15,
      status: DeliveryOrderStatus.newOrder,
      items: const [
        DeliveryOrderItem(
          name: 'Paneer Butter Masala',
          quantity: 1,
          rate: 140,
          cardLineTotal: 160,
          description: 'No onion • Medium spice',
          imageAsset: 'assets/images/paneer_butter_masala.jpg',
          isVegetarian: true,
        ),
        DeliveryOrderItem(
          name: 'Veg Fried Rice',
          quantity: 1,
          rate: 106,
          cardLineTotal: 120,
          description: 'Standard portion',
          imageAsset: 'assets/images/veg_fried_rice.jpg',
          isVegetarian: true,
        ),
      ],
    ),
    DeliveryOrderRecord(
      id: 'OXR-1024',
      customerName: 'Sathish M',
      customerPhone: '+91 99402 11223',
      dateLabel: 'Today, 1:05 PM',
      date: DateTime(2026, 12, 9, 13, 5),
      distanceLabel: '1.5 km away',
      deliveryAddress: 'Plot 7, Greenways Apartments, Nungambakkam High Rd, Chennai - 600034',
      deliveryNote: 'Pack ketchup sachets separately',
      paymentLabel: 'Paid • UPI',
      paymentType: 'upi',
      displayAmount: 420,
      packagingCharges: 15,
      riderName: 'Arun K • TN-09-CR-4821',
      riderEta: 'Arriving at restaurant in 4 mins',
      statusSubtitle: 'Target pickup in 10 mins • KOT #K-204',
      status: DeliveryOrderStatus.preparing,
      items: const [
        DeliveryOrderItem(
          name: 'Crispy Chicken Burger',
          quantity: 2,
          rate: 135,
          imageAsset: 'assets/menu/crispy_chicken_burger.png',
          description: 'Extra cheese slice',
        ),
        DeliveryOrderItem(name: 'Peri Peri Fries', quantity: 1, rate: 110, description: 'Large • Extra dip'),
      ],
    ),
    DeliveryOrderRecord(
      id: 'OXR-1023',
      customerName: 'Nandhini R',
      customerPhone: '+91 97908 55441',
      dateLabel: 'Today, 12:55 PM',
      date: DateTime(2026, 12, 9, 12, 55),
      distanceLabel: '3.1 km away',
      deliveryAddress: '22/3, Kasturba Nagar 3rd Cross, Adyar, Chennai - 600020',
      deliveryNote: 'Send extra mint chutney',
      paymentLabel: 'Paid • Card',
      paymentType: 'card',
      displayAmount: 680,
      packagingCharges: 20,
      riderName: 'Karthik V • TN-07-BX-9012',
      riderEta: 'Waiting near restaurant',
      statusSubtitle: 'Target pickup in 6 mins • KOT #K-203',
      status: DeliveryOrderStatus.preparing,
      items: const [
        DeliveryOrderItem(
          name: 'Tandoori Chicken Tikka',
          quantity: 1,
          rate: 400,
          imageAsset: 'assets/images/orders/chicken_65.png',
          description: 'Full plate (8 pcs)',
        ),
        DeliveryOrderItem(
          name: 'Butter Naan',
          quantity: 3,
          rate: 74,
          imageAsset: 'assets/images/dineout/oxro_butter_naan.jpg',
          description: 'Cut into halves',
        ),
      ],
    ),
    DeliveryOrderRecord(
      id: 'OXR-1022',
      customerName: 'Vignesh P',
      customerPhone: '+91 98412 33009',
      dateLabel: 'Today, 12:48 PM',
      date: DateTime(2026, 12, 9, 12, 48),
      distanceLabel: '2.0 km away',
      deliveryAddress: '14, Luz Church Rd, Mylapore, Chennai - 600004',
      deliveryNote: 'Include oregano & chilli flakes',
      paymentLabel: 'Paid • UPI',
      paymentType: 'upi',
      displayAmount: 420,
      packagingCharges: 15,
      riderName: 'Vikram S • TN-01-AZ-7745',
      riderOtp: '4829',
      riderEta: 'At counter • Ready for OTP handover',
      statusSubtitle: 'Handover OTP: 4829 • Packed & sealed',
      status: DeliveryOrderStatus.ready,
      items: const [
        DeliveryOrderItem(name: 'Margherita Pizza', quantity: 1, rate: 260, description: 'Medium 10-inch • Thin crust'),
        DeliveryOrderItem(name: 'Garlic Bread', quantity: 2, rate: 80, description: '4 pcs per box'),
      ],
    ),
    DeliveryOrderRecord(
      id: 'OXR-1021',
      customerName: 'Deepika R',
      customerPhone: '+91 98405 67890',
      dateLabel: 'Today, 12:40 PM',
      invoiceDateLabel: '09 Dec 2026, 12:40 PM',
      date: DateTime(2026, 12, 9, 12, 40),
      paymentLabel: 'Paid • Card',
      distanceLabel: '1.4 km away',
      deliveryAddress: '9, Wallace Garden, Nungambakkam, Chennai - 600006',
      deliveryNote: 'Call upon arrival at gate',
      paymentType: 'card',
      displayAmount: 320,
      packagingCharges: 15,
      riderName: 'Arun K • TN-09-CR-4821',
      riderEta: 'Delivered safely at 1:12 PM',
      statusSubtitle: 'Handed over by Arun K • Settled',
      status: DeliveryOrderStatus.delivered,
      items: const [
        DeliveryOrderItem(
          name: 'Masala Dosa',
          quantity: 2,
          rate: 55,
          imageAsset: 'assets/images/orders/pancakes.png',
          description: 'With sambar & 2 chutneys',
          isVegetarian: true,
        ),
        DeliveryOrderItem(
          name: 'Filter Coffee',
          quantity: 2,
          rate: 88,
          description: 'Hot flask pack • Medium sugar',
          isVegetarian: true,
        ),
      ],
    ),
    DeliveryOrderRecord(
      id: 'OXR-1020',
      customerName: 'Karthik S',
      customerPhone: '+91 90475 67890',
      dateLabel: 'Today, 11:15 AM',
      invoiceDateLabel: '09 Dec 2026, 11:15 AM',
      date: DateTime(2026, 12, 9, 11, 15),
      paymentLabel: 'Cash on Delivery',
      distanceLabel: '2.1 km away',
      deliveryAddress: '15/2, West Masi Street, Madurai Colony, Chennai - 600024',
      deliveryNote: 'Extra lemon & onion rings',
      paymentType: 'cod',
      displayAmount: 150,
      packagingCharges: 10,
      riderName: 'Vikram S',
      statusSubtitle: 'Handed over by Vikram S • Cash collected',
      status: DeliveryOrderStatus.delivered,
      items: const [
        DeliveryOrderItem(
          name: 'Chicken 65',
          quantity: 1,
          rate: 128,
          imageAsset: 'assets/images/orders/chicken_65.png',
          description: 'Boneless • Crispy fry',
          isVegetarian: false,
        ),
      ],
    ),
    DeliveryOrderRecord(
      id: 'OXR-1018',
      customerName: 'Suresh B',
      customerPhone: '+91 98409 11223',
      dateLabel: 'Yesterday, 08:30 PM',
      invoiceDateLabel: '08 Dec 2026, 08:30 PM',
      date: DateTime(2026, 12, 8, 20, 30),
      paymentLabel: 'Paid • UPI',
      distanceLabel: '2.8 km away',
      deliveryAddress: '45, East Coast Road, Thiruvanmiyur, Chennai - 600041',
      deliveryNote: 'Delivered on 08 Dec, 08:30 PM',
      paymentType: 'upi',
      displayAmount: 480,
      packagingCharges: 20,
      riderName: 'Arun K',
      statusSubtitle: 'Handed over by Arun K • Settled',
      status: DeliveryOrderStatus.delivered,
      items: const [
        DeliveryOrderItem(
          name: 'Mutton Biryani',
          quantity: 2,
          rate: 198,
          imageAsset: 'assets/images/orders/biryani.png',
          description: 'Seeraga Samba • With Brinjals & Raita',
          isVegetarian: false,
        ),
        DeliveryOrderItem(name: 'Gulab Jamun', quantity: 1, rate: 36, description: '2 pcs warm pack'),
      ],
    ),
    DeliveryOrderRecord(
      id: 'OXR-1017',
      customerName: 'Meena V',
      customerPhone: '+91 97890 33445',
      dateLabel: 'Yesterday, 01:15 PM',
      invoiceDateLabel: '08 Dec 2026, 01:15 PM',
      date: DateTime(2026, 12, 8, 13, 15),
      paymentLabel: 'Paid • UPI',
      distanceLabel: '1.9 km away',
      deliveryAddress: '12, Besant Avenue, Adyar, Chennai - 600020',
      deliveryNote: 'Delivered on 08 Dec, 01:15 PM',
      paymentType: 'upi',
      displayAmount: 260,
      packagingCharges: 15,
      riderName: 'Karthik V',
      statusSubtitle: 'Handed over by Karthik V • Settled',
      status: DeliveryOrderStatus.delivered,
      items: const [
        DeliveryOrderItem(
          name: 'Paneer Tikka Roll',
          quantity: 1,
          rate: 124,
          imageAsset: 'assets/images/orders/paneer_tikka.png',
          description: 'Mint mayo • Whole wheat',
          isVegetarian: true,
        ),
        DeliveryOrderItem(name: 'Mango Lassi', quantity: 1, rate: 104, description: 'Chilled • Sealed bottle'),
      ],
    ),
    DeliveryOrderRecord(
      id: 'OXR-1012',
      customerName: 'Vikash N',
      customerPhone: '+91 99402 55667',
      dateLabel: '06 Dec 2026, 09:10 PM',
      invoiceDateLabel: '06 Dec 2026, 09:10 PM',
      date: DateTime(2026, 12, 6, 21, 10),
      paymentLabel: 'Paid • Card',
      distanceLabel: '3.4 km away',
      deliveryAddress: '88, Cathedral Road, Gopalapuram, Chennai - 600086',
      deliveryNote: 'Delivered on 06 Dec, 09:10 PM',
      paymentType: 'card',
      displayAmount: 370,
      packagingCharges: 15,
      riderName: 'Vikram S',
      statusSubtitle: 'Handed over by Vikram S • Settled',
      status: DeliveryOrderStatus.delivered,
      items: const [
        DeliveryOrderItem(
          name: 'Tandoori Platter',
          quantity: 1,
          rate: 332,
          imageAsset: 'assets/images/orders/chicken_65.png',
          description: 'Assorted kebabs + mint dip',
          isVegetarian: false,
        ),
      ],
    ),
    DeliveryOrderRecord(
      id: 'OXR-1009',
      customerName: 'Ananya K',
      dateLabel: '03 Dec 2026, 07:45 PM',
      invoiceDateLabel: '03 Dec 2026, 07:45 PM',
      date: DateTime(2026, 12, 3, 19, 45),
      paymentLabel: 'Refunded • UPI',
      paymentType: 'upi',
      displayAmount: 290,
      status: DeliveryOrderStatus.cancelled,
      invoiceDetailsAvailable: false,
      items: const [
        DeliveryOrderItem(
          name: 'Veg Fried Rice',
          quantity: 1,
          imageAsset: 'assets/images/veg_fried_rice.jpg',
          isVegetarian: true,
        ),
        DeliveryOrderItem(
          name: 'Gobi Manchurian',
          quantity: 1,
          isVegetarian: true,
        ),
      ],
    ),
    DeliveryOrderRecord(
      id: 'OXR-0994',
      customerName: 'Praveen M',
      dateLabel: '28 Nov 2026, 08:20 PM',
      invoiceDateLabel: '28 Nov 2026, 08:20 PM',
      date: DateTime(2026, 11, 28, 20, 20),
      paymentLabel: 'Paid • UPI',
      paymentType: 'upi',
      displayAmount: 580,
      status: DeliveryOrderStatus.delivered,
      invoiceDetailsAvailable: false,
      items: const [
        DeliveryOrderItem(
          name: 'Chicken Biryani',
          quantity: 2,
          imageAsset: 'assets/images/orders/biryani.png',
          isVegetarian: false,
        ),
        DeliveryOrderItem(name: 'Butter Naan', quantity: 2),
      ],
    ),
  ];
}
