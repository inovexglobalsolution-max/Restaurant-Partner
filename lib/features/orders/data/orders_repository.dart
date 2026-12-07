import 'order_models.dart';

class OrdersRepository {
  const OrdersRepository();

  Future<List<PartnerOrder>> fetchOrders() async {
    return List<PartnerOrder>.from(PartnerOrder.fallback);
  }
}
