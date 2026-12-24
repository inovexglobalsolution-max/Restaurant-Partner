import '../../../app/api/partner_api.dart';
import '../../dashboard/data/dashboard_models.dart';

enum AnalyticsRange { d7, d30, m1, m3 }

extension AnalyticsRangeApi on AnalyticsRange {
  String get backendRange => switch (this) {
        AnalyticsRange.d7 => 'd7',
        AnalyticsRange.d30 => 'd28',
        AnalyticsRange.m1 => 'd28',
        AnalyticsRange.m3 => 'm3',
      };
}

class AnalyticsData {
  const AnalyticsData({
    required this.barValues,
    required this.barLabels,
    required this.totalOrders,
    required this.totalRevenue,
    required this.revenueDeltaPct,
    required this.ordersDeltaPct,
    required this.topDishes,
  });

  final List<double> barValues;
  final List<String> barLabels;
  final int totalOrders;
  final double totalRevenue;
  final double revenueDeltaPct;
  final double ordersDeltaPct;
  final List<TopDish> topDishes;
}

class AnalyticsRepository {
  const AnalyticsRepository();

  Future<AnalyticsData> fetchAnalytics(AnalyticsRange range) async {
    try {
      final res = await PartnerApi.get(
        '/partner/v1/analytics?range=${range.backendRange}',
      );
      final data = _fromJson(res.body, range);
      if (data != null) return data;
      return fallbackFor(range);
    } catch (_) {
      return fallbackFor(range);
    }
  }

  AnalyticsData? _fromJson(Map<String, dynamic> body, AnalyticsRange range) {
    final rawBars = body['bars'];
    final bars = rawBars is List
        ? rawBars
              .map((e) => e is num ? e.toDouble() : double.tryParse('$e') ?? 0)
              .toList()
        : const <double>[];
    final rawLabels = body['labels'];
    final labels = rawLabels is List ? rawLabels.map((e) => '$e').toList() : const <String>[];
    if (bars.length < 2 || labels.length != bars.length) return null;
    double num2(dynamic v, double d) =>
        v is num ? v.toDouble() : double.tryParse('$v') ?? d;
    return AnalyticsData(
      barValues: bars,
      barLabels: labels,
      totalOrders: (num2(body['totalOrders'], 0)).round(),
      totalRevenue: num2(body['totalRevenue'], 0),
      revenueDeltaPct: num2(body['revenueDeltaPct'], 0),
      ordersDeltaPct: num2(body['ordersDeltaPct'], 0),
      topDishes: TopDish.listFromJson(body['topDishes'] ?? body['top_dishes']),
    );
  }

  static AnalyticsData fallbackFor(AnalyticsRange range) => switch (range) {
        AnalyticsRange.d7 => const AnalyticsData(
            barValues: [30, 43, 34, 51, 41, 59, 68],
            barLabels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
            totalOrders: 152,
            totalRevenue: 48750,
            revenueDeltaPct: 12,
            ordersDeltaPct: 9,
            topDishes: TopDish.fallbackList,
          ),
        AnalyticsRange.d30 => const AnalyticsData(
            barValues: [210, 340, 290, 410],
            barLabels: ['W1', 'W2', 'W3', 'W4'],
            totalOrders: 620,
            totalRevenue: 183400,
            revenueDeltaPct: 15,
            ordersDeltaPct: 11,
            topDishes: TopDish.fallbackList,
          ),
        AnalyticsRange.m1 => const AnalyticsData(
            barValues: [210, 340, 290, 410],
            barLabels: ['W1', 'W2', 'W3', 'W4'],
            totalOrders: 620,
            totalRevenue: 183400,
            revenueDeltaPct: 15,
            ordersDeltaPct: 11,
            topDishes: TopDish.fallbackList,
          ),
        AnalyticsRange.m3 => const AnalyticsData(
            barValues: [2400, 2600, 2900],
            barLabels: ['Aug', 'Sep', 'Oct'],
            totalOrders: 7900,
            totalRevenue: 2215000,
            revenueDeltaPct: 21,
            ordersDeltaPct: 16,
            topDishes: TopDish.fallbackList,
          ),
      };
}
