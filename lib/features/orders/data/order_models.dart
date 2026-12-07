enum OrderStatus { newOrder, preparing, delivered, rejected }

enum OrderStage { accepted, preparing, foodReady, handedToRider }

OrderStage? nextStage(OrderStage stage) => switch (stage) {
  OrderStage.accepted => OrderStage.preparing,
  OrderStage.preparing => OrderStage.foodReady,
  OrderStage.foodReady => OrderStage.handedToRider,
  OrderStage.handedToRider => null,
};

const orderStageLabels = [
  'Order Accepted',
  'Preparing...',
  'Food Ready',
  'Handed to Rider',
];

class OrderStatusInfo {
  const OrderStatusInfo(this.label, this.color, this.bg);

  final String label;
  final int color;
  final int bg;
}

OrderStatusInfo orderStatusInfo(OrderStatus status) => switch (status) {
  OrderStatus.newOrder => const OrderStatusInfo('New', 0xFF16A34A, 0xFFE2F7E8),
  OrderStatus.preparing => const OrderStatusInfo('Preparing', 0xFFDB7C38, 0xFFFDEBDD),
  OrderStatus.delivered => const OrderStatusInfo('Delivered', 0xFF62758A, 0xFFEDF0F5),
  OrderStatus.rejected => const OrderStatusInfo('Rejected', 0xFFE84A4A, 0xFFFBE3E3),
};

class OrderItem {
  const OrderItem({
    required this.name,
    required this.quantity,
    required this.unitPrice,
    this.imageAsset,
  });

  final String name;
  final int quantity;
  final double unitPrice;
  final String? imageAsset;

  double get lineTotal => unitPrice * quantity;
}

class PartnerOrder {
  const PartnerOrder({
    required this.id,
    required this.items,
    required this.placedAt,
    required this.customerName,
    required this.customerPhone,
    required this.paymentMethod,
    required this.status,
    this.stage = OrderStage.accepted,
  });

  final String id;
  final List<OrderItem> items;
  final DateTime placedAt;
  final String customerName;
  final String customerPhone;
  final String paymentMethod;
  final OrderStatus status;
  final OrderStage stage;

  double get total => items.fold(0, (sum, item) => sum + item.lineTotal);

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  String get itemsSummary => items.map((e) => e.name).join(', ');

  PartnerOrder copyWith({OrderStatus? status, OrderStage? stage}) =>
      PartnerOrder(
        id: id,
        items: items,
        placedAt: placedAt,
        customerName: customerName,
        customerPhone: customerPhone,
        paymentMethod: paymentMethod,
        status: status ?? this.status,
        stage: stage ?? this.stage,
      );

  static final fallback = [
    PartnerOrder(
      id: 'OXR1025',
      items: const [
        OrderItem(
          name: 'Chicken Biryani',
          quantity: 2,
          unitPrice: 160,
          imageAsset: 'assets/images/dashboard/dish_biryani.png',
        ),
        OrderItem(name: 'Masala Dosa', quantity: 1, unitPrice: 40),
      ],
      placedAt: DateTime.now().subtract(const Duration(minutes: 4)),
      customerName: 'Ravi Kumar',
      customerPhone: '+91 98401 23456',
      paymentMethod: 'UPI',
      status: OrderStatus.newOrder,
    ),
    PartnerOrder(
      id: 'OXR1026',
      items: const [
        OrderItem(name: 'Paneer Butter Masala', quantity: 1, unitPrice: 160),
        OrderItem(name: 'Veg Fried Rice', quantity: 1, unitPrice: 120),
      ],
      placedAt: DateTime.now().subtract(const Duration(minutes: 9)),
      customerName: 'Priya Lakshmi',
      customerPhone: '+91 97908 76543',
      paymentMethod: 'Cash on Delivery',
      status: OrderStatus.newOrder,
    ),
    PartnerOrder(
      id: 'OXR1024',
      items: const [
        OrderItem(
          name: 'Paneer Butter Masala',
          quantity: 1,
          unitPrice: 160,
          imageAsset: 'assets/images/dashboard/dish_paneer.png',
        ),
      ],
      placedAt: DateTime.now().subtract(const Duration(minutes: 15)),
      customerName: 'Arun Prakash',
      customerPhone: '+91 96000 11223',
      paymentMethod: 'UPI',
      status: OrderStatus.preparing,
      stage: OrderStage.preparing,
    ),
    PartnerOrder(
      id: 'OXR1022',
      items: const [
        OrderItem(
          name: 'Masala Dosa',
          quantity: 2,
          unitPrice: 60,
          imageAsset: 'assets/images/dashboard/dish_dosa.png',
        ),
      ],
      placedAt: DateTime.now().subtract(const Duration(hours: 1, minutes: 20)),
      customerName: 'Deepika R',
      customerPhone: '+91 88385 43210',
      paymentMethod: 'Card',
      status: OrderStatus.delivered,
      stage: OrderStage.handedToRider,
    ),
    PartnerOrder(
      id: 'OXR1021',
      items: const [
        OrderItem(name: 'Chicken 65', quantity: 1, unitPrice: 150),
      ],
      placedAt: DateTime.now().subtract(const Duration(hours: 3)),
      customerName: 'Karthik S',
      customerPhone: '+91 90475 67890',
      paymentMethod: 'Cash on Delivery',
      status: OrderStatus.delivered,
      stage: OrderStage.handedToRider,
    ),
  ];
}
