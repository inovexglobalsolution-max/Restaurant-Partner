class DashboardStats {
  const DashboardStats({
    required this.totalOrders,
    required this.ordersDeltaPct,
    required this.totalRevenue,
    required this.revenueDeltaPct,
    required this.customerRating,
    required this.weeklyRevenue,
    required this.weekdayLabels,
    required this.performanceDeltaPct,
    required this.performanceBars,
  });

  final int totalOrders;
  final double ordersDeltaPct;
  final double totalRevenue;
  final double revenueDeltaPct;
  final double customerRating;
  final List<double> weeklyRevenue;
  final List<String> weekdayLabels;
  final double performanceDeltaPct;
  final List<double> performanceBars;

  factory DashboardStats.fallback() => const DashboardStats(
    totalOrders: 152,
    ordersDeltaPct: 12,
    totalRevenue: 48750,
    revenueDeltaPct: 15,
    customerRating: 4.7,
    weeklyRevenue: [30, 43, 34, 51, 41, 59, 68],
    weekdayLabels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    performanceDeltaPct: 18,
    performanceBars: [0.32, 0.48, 0.62, 0.78, 1.0],
  );

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    final fallback = DashboardStats.fallback();
    double num2(dynamic v, double d) =>
        v is num ? v.toDouble() : double.tryParse('$v') ?? d;
    int int2(dynamic v, int d) =>
        v is num ? v.toInt() : int.tryParse('$v') ?? d;
    List<double> doubleList(dynamic v, List<double> d) {
      if (v is List && v.isNotEmpty) {
        final out = v.map((e) => num2(e, 0)).toList();
        if (out.length >= 2) return out;
      }
      return d;
    }

    final weeklyRaw =
        json['weeklyRevenue'] ?? json['weekly_revenue'] ?? json['series'];
    final labelsRaw = json['weekdayLabels'] ?? json['labels'];
    return DashboardStats(
      totalOrders: int2(
        json['totalOrders'] ?? json['total_orders'],
        fallback.totalOrders,
      ),
      ordersDeltaPct: num2(
        json['ordersDeltaPct'] ?? json['orders_delta_pct'],
        fallback.ordersDeltaPct,
      ),
      totalRevenue: num2(
        json['totalRevenue'] ?? json['total_revenue'],
        fallback.totalRevenue,
      ),
      revenueDeltaPct: num2(
        json['revenueDeltaPct'] ?? json['revenue_delta_pct'],
        fallback.revenueDeltaPct,
      ),
      customerRating: num2(
        json['customerRating'] ?? json['customer_rating'],
        fallback.customerRating,
      ),
      weeklyRevenue: doubleList(weeklyRaw, fallback.weeklyRevenue),
      weekdayLabels: labelsRaw is List && labelsRaw.length >= 2
          ? labelsRaw.map((e) => '$e').toList()
          : fallback.weekdayLabels,
      performanceDeltaPct: num2(
        json['performanceDeltaPct'] ?? json['performance_delta_pct'],
        fallback.performanceDeltaPct,
      ),
      performanceBars: doubleList(
        json['performanceBars'] ?? json['performance_bars'],
        fallback.performanceBars,
      ),
    );
  }
}

class TopDish {
  const TopDish({
    required this.name,
    required this.orders,
    required this.imageAsset,
    required this.rank,
  });

  final String name;
  final int orders;
  final String imageAsset;
  final int rank;

  static const fallbackList = [
    TopDish(
      name: 'Chicken\nBiryani',
      orders: 48,
      imageAsset: 'assets/images/dashboard/dish_biryani.png',
      rank: 1,
    ),
    TopDish(
      name: 'Masala\nDosa',
      orders: 32,
      imageAsset: 'assets/images/dashboard/dish_dosa.png',
      rank: 2,
    ),
    TopDish(
      name: 'Paneer\nButter Masala',
      orders: 28,
      imageAsset: 'assets/images/dashboard/dish_paneer.png',
      rank: 3,
    ),
  ];

  static List<TopDish> listFromJson(dynamic raw) {
    if (raw is! List || raw.isEmpty) return fallbackList;
    final images = [
      'assets/images/dashboard/dish_biryani.png',
      'assets/images/dashboard/dish_dosa.png',
      'assets/images/dashboard/dish_paneer.png',
    ];
    final out = <TopDish>[];
    for (var i = 0; i < raw.length && i < 3; i++) {
      final item = raw[i];
      if (item is! Map) continue;
      final name = (item['name'] ?? item['dishName'] ?? '').toString().trim();
      if (name.isEmpty) continue;
      final orders = item['orders'] is num
          ? (item['orders'] as num).toInt()
          : int.tryParse('${item['orders']}') ?? 0;
      out.add(
        TopDish(
          name: name,
          orders: orders,
          imageAsset: images[i % images.length],
          rank: i + 1,
        ),
      );
    }
    return out.isEmpty ? fallbackList : out;
  }
}

class LiveOrder {
  const LiveOrder({
    required this.id,
    required this.stage,
    required this.amount,
  });

  /// 0 = New Order, 1 = Preparing, 2 = On the Way, 3 = Delivered
  final int stage;
  final String id;
  final double amount;

  static const fallback = LiveOrder(id: 'OXR1025', stage: 2, amount: 360);

  factory LiveOrder.fromJson(Map<String, dynamic> json) {
    final fb = LiveOrder.fallback;
    final id = (json['id'] ?? json['orderId'] ?? json['order_id'] ?? fb.id)
        .toString()
        .replaceFirst(RegExp(r'^#'), '');
    int stage = fb.stage;
    final rawStage = json['stage'] ?? json['status'];
    if (rawStage is num) {
      stage = rawStage.toInt().clamp(0, 3);
    } else if (rawStage is String) {
      final s = rawStage.toLowerCase();
      if (s.contains('new') || s.contains('placed')) {
        stage = 0;
      } else if (s.contains('prepar')) {
        stage = 1;
      } else if (s.contains('way') || s.contains('out')) {
        stage = 2;
      } else if (s.contains('deliver') || s.contains('complete')) {
        stage = 3;
      }
    }
    final amountRaw = json['amount'] ?? json['orderAmount'] ?? json['total'];
    final amount = amountRaw is num
        ? amountRaw.toDouble()
        : double.tryParse('$amountRaw') ?? fb.amount;
    return LiveOrder(id: id, stage: stage, amount: amount);
  }
}
