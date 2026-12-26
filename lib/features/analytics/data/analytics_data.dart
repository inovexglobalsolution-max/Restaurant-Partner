class AnalyticsPoint {
  const AnalyticsPoint({
    required this.label,
    required this.salesValue,
    required this.ordersValue,
    required this.salesText,
    required this.ordersText,
    this.active = false,
  });

  final String label;
  final double salesValue;
  final double ordersValue;
  final String salesText;
  final String ordersText;
  final bool active;
}

class AnalyticsPeriodData {
  const AnalyticsPeriodData({
    required this.subtitle,
    required this.salesTotal,
    required this.ordersTotal,
    required this.delta,
    required this.orders,
    required this.averageBasket,
    required this.prepSpeed,
    required this.salesAxis,
    required this.ordersAxis,
    required this.points,
  });

  final String subtitle;
  final String salesTotal;
  final String ordersTotal;
  final String delta;
  final String orders;
  final String averageBasket;
  final String prepSpeed;
  final List<String> salesAxis;
  final List<String> ordersAxis;
  final List<AnalyticsPoint> points;

  String totalFor(String metric) => metric == 'sales' ? salesTotal : ordersTotal;
  List<String> axisFor(String metric) => metric == 'sales' ? salesAxis : ordersAxis;
  String selectedText(AnalyticsPoint point, String metric) =>
      metric == 'sales' ? point.salesText : point.ordersText;
}

const analyticsPeriods = <String, AnalyticsPeriodData>{
  'today': AnalyticsPeriodData(
    subtitle: 'Royal Kitchens • Today Live',
    salesTotal: '₹7,140',
    ordersTotal: '39 orders',
    delta: '+18.0%',
    orders: '39',
    averageBasket: '₹183',
    prepSpeed: '14m',
    salesAxis: ['₹2k', '₹1k', '₹0'],
    ordersAxis: ['12', '6', '0'],
    points: [
      AnalyticsPoint(label: '10a', salesValue: 22, ordersValue: 25, salesText: '₹620', ordersText: '4 orders'),
      AnalyticsPoint(label: '12p', salesValue: 64, ordersValue: 60, salesText: '₹1,480', ordersText: '8 orders'),
      AnalyticsPoint(label: '2p', salesValue: 48, ordersValue: 46, salesText: '₹1,120', ordersText: '6 orders'),
      AnalyticsPoint(label: '4p', salesValue: 28, ordersValue: 30, salesText: '₹710', ordersText: '4 orders'),
      AnalyticsPoint(label: '6p', salesValue: 58, ordersValue: 54, salesText: '₹1,290', ordersText: '7 orders'),
      AnalyticsPoint(label: '8p', salesValue: 94, ordersValue: 90, salesText: '₹1,920', ordersText: '10 orders', active: true),
      AnalyticsPoint(label: '10p', salesValue: 38, ordersValue: 36, salesText: '₹840', ordersText: '5 orders'),
    ],
  ),
  'week': AnalyticsPeriodData(
    subtitle: 'Royal Kitchens • Dec 12 – 18',
    salesTotal: '₹48,250',
    ordersTotal: '264 orders',
    delta: '+14.2%',
    orders: '264',
    averageBasket: '₹183',
    prepSpeed: '16m',
    salesAxis: ['₹10k', '₹5k', '₹0'],
    ordersAxis: ['60', '30', '0'],
    points: [
      AnalyticsPoint(label: 'Mon', salesValue: 52, ordersValue: 48, salesText: '₹5,480', ordersText: '30 orders'),
      AnalyticsPoint(label: 'Tue', salesValue: 44, ordersValue: 42, salesText: '₹4,920', ordersText: '27 orders'),
      AnalyticsPoint(label: 'Wed', salesValue: 62, ordersValue: 58, salesText: '₹6,310', ordersText: '35 orders'),
      AnalyticsPoint(label: 'Thu', salesValue: 55, ordersValue: 52, salesText: '₹5,890', ordersText: '32 orders'),
      AnalyticsPoint(label: 'Fri', salesValue: 78, ordersValue: 74, salesText: '₹7,950', ordersText: '43 orders'),
      AnalyticsPoint(label: 'Sat', salesValue: 94, ordersValue: 92, salesText: '₹9,420', ordersText: '51 orders', active: true),
      AnalyticsPoint(label: 'Sun', salesValue: 82, ordersValue: 78, salesText: '₹8,280', ordersText: '46 orders'),
    ],
  ),
  'month': AnalyticsPeriodData(
    subtitle: 'Royal Kitchens • Last 30 days',
    salesTotal: '₹1,94,800',
    ordersTotal: '1,064 orders',
    delta: '+21.6%',
    orders: '1,064',
    averageBasket: '₹183',
    prepSpeed: '16m',
    salesAxis: ['₹60k', '₹30k', '₹0'],
    ordersAxis: ['350', '175', '0'],
    points: [
      AnalyticsPoint(label: 'W1', salesValue: 60, ordersValue: 56, salesText: '₹41,200', ordersText: '226 orders'),
      AnalyticsPoint(label: 'W2', salesValue: 70, ordersValue: 66, salesText: '₹45,800', ordersText: '251 orders'),
      AnalyticsPoint(label: 'W3', salesValue: 78, ordersValue: 74, salesText: '₹49,550', ordersText: '271 orders'),
      AnalyticsPoint(label: 'W4', salesValue: 94, ordersValue: 90, salesText: '₹58,250', ordersText: '316 orders', active: true),
      AnalyticsPoint(label: 'Avg', salesValue: 72, ordersValue: 68, salesText: '₹48,700', ordersText: '266 orders'),
      AnalyticsPoint(label: 'Wknd', salesValue: 86, ordersValue: 82, salesText: '₹54,100', ordersText: '294 orders'),
      AnalyticsPoint(label: 'Goal', salesValue: 90, ordersValue: 88, salesText: '₹60,000', ordersText: '325 orders'),
    ],
  ),
};

class HourlySlot {
  const HourlySlot(this.label, this.percent, this.orders);
  final String label;
  final double percent;
  final int orders;
}

const hourlySlots = <HourlySlot>[
  HourlySlot('9a', 20, 12),
  HourlySlot('11a', 36, 22),
  HourlySlot('1p', 68, 42),
  HourlySlot('3p', 32, 19),
  HourlySlot('5p', 42, 26),
  HourlySlot('7p', 84, 54),
  HourlySlot('9p', 98, 64),
  HourlySlot('11p', 28, 17),
];

class TopDish {
  const TopDish(this.name, this.revenue, this.orders, this.share, this.percent, this.veg);
  final String name;
  final String revenue;
  final int orders;
  final int share;
  final double percent;
  final bool veg;
}

const topDishes = <TopDish>[
  TopDish('Chicken Biryani', '₹8,640', 48, 18, .82, false),
  TopDish('Paneer Butter Masala', '₹4,480', 28, 11, .56, true),
  TopDish('Masala Dosa', '₹3,840', 32, 9, .48, true),
];
