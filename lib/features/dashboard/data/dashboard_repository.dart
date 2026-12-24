import '../../../app/api/partner_api.dart';
import 'dashboard_models.dart';

class DashboardRepository {
  const DashboardRepository();

  Future<DashboardStats> fetchStats() async {
    try {
      final res = await PartnerApi.get('/partner/v1/dashboard/home');
      final body = res.body['stats'];
      if (body is Map<String, dynamic>) {
        return DashboardStats.fromJson(body);
      }
      if (res.body.isNotEmpty) {
        return DashboardStats.fromJson(res.body);
      }
      return DashboardStats.fallback();
    } catch (_) {
      return DashboardStats.fallback();
    }
  }

  Future<List<TopDish>> fetchTopDishes() async {
    try {
      final res = await PartnerApi.get('/partner/v1/dashboard/home');
      final raw = res.body['topDishes'] ?? res.body['top_dishes'];
      return TopDish.listFromJson(raw);
    } catch (_) {
      return TopDish.fallbackList;
    }
  }

  Future<LiveOrder> fetchLiveOrder() async {
    try {
      final res = await PartnerApi.get('/partner/v1/orders/live');
      final body = res.body;
      final raw = body['order'] ??
          (body['orders'] is List && (body['orders'] as List).isNotEmpty
              ? (body['orders'] as List).first
              : body);
      if (raw is Map<String, dynamic> && raw.isNotEmpty) {
        return LiveOrder.fromJson(raw);
      }
      return LiveOrder.fallback;
    } catch (_) {
      return LiveOrder.fallback;
    }
  }

  Future<bool?> fetchOpenStatus() async {
    try {
      final res = await PartnerApi.get('/partner/v1/restaurant/open-status');
      final raw = res.body['isOpen'];
      if (raw is bool) return raw;
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> setOpenStatus(bool isOpen) async {
    try {
      final res = await PartnerApi.patch('/partner/v1/restaurant/open-status', {'isOpen': isOpen});
      final raw = res.body['isOpen'];
      return raw is bool ? raw : isOpen;
    } catch (_) {
      return !isOpen;
    }
  }
}
