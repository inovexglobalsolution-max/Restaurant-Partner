import '../../../app/api/partner_api.dart';
import 'order_models.dart';

class OrdersRepository {
  const OrdersRepository();

  Future<List<PartnerOrder>> fetchOrders() async {
    try {
      final res = await PartnerApi.get('/partner/v1/orders');
      final raw = res.body['orders'];
      if (raw is! List) return const <PartnerOrder>[];
      return raw
          .whereType<Map>()
          .map((item) => PartnerOrder.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (_) {
      return List<PartnerOrder>.from(PartnerOrder.fallback);
    }
  }

  Future<bool> accept(String id) => _write('/partner/v1/orders/$id/accept');

  Future<bool> reject(String id) => _write('/partner/v1/orders/$id/reject');

  Future<bool> advanceStage(String id, OrderStage stage) =>
      _write('/partner/v1/orders/$id/stage', {'stage': stage.index});

  Future<bool> _write(
    String path, [
    Map<String, dynamic> body = const {},
  ]) async {
    try {
      await PartnerApi.post(path, body, requireAuth: true);
      return true;
    } catch (_) {
      return false;
    }
  }
}
