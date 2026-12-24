import '../../../app/api/partner_api.dart';
import '../../orders/data/orders_repository.dart';
import 'rider_models.dart';

class RiderRepository {
  const RiderRepository();

  Future<RiderAvailability> fetchAvailability() async {
    try {
      final res = await PartnerApi.get(
        '/delivery-partners',
        requireAuth: false,
      );
      final list = res.body['partners'];
      if (list is List) {
        final partners = list
            .whereType<Map<String, dynamic>>()
            .map(RiderPartner.fromJson)
            .toList();
        return RiderAvailability(partners.length, partners);
      }
    } catch (_) {}
    return const RiderAvailability(0, <RiderPartner>[]);
  }

  Future<RiderTracking?> fetchTracking(String orderId) async {
    try {
      final res = await PartnerApi.get('/orders/$orderId/live-tracking');
      if (res.body.isEmpty) return null;
      return RiderTracking.fromJson(res.body);
    } catch (_) {
      return null;
    }
  }

  Future<RiderOrderDetails> fetchOrderDetails({String? orderId}) async {
    try {
      const ordersRepo = OrdersRepository();
      final orders = await ordersRepo.fetchOrders();
      if (orders.isEmpty) {
        return RiderOrderDetails(
          id: orderId ?? 'OXR0000',
          customerName: '',
          itemsSummary: '',
          total: 0,
          placedAt: DateTime.now(),
        );
      }
      final order = orderId == null
          ? orders.first
          : orders.firstWhere(
              (item) => item.id == orderId,
              orElse: () => orders.first,
            );
      return RiderOrderDetails(
        id: order.id,
        customerName: order.customerName,
        itemsSummary: order.itemsSummary,
        total: order.total,
        placedAt: order.placedAt,
        items: order.items,
      );
    } catch (_) {
      return RiderOrderDetails(
        id: orderId ?? 'OXR0000',
        customerName: '',
        itemsSummary: '',
        total: 0,
        placedAt: DateTime.now(),
      );
    }
  }

  Future<bool> assignPartner(String orderId, String partnerId) async {
    try {
      await PartnerApi.post('/orders/$orderId/assign-partner', {
        'partnerId': partnerId,
      }, requireAuth: true);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<List<RiderMessage>> fetchMessages(String orderId) async {
    try {
      final res = await PartnerApi.get('/orders/$orderId/messages');
      final raw = res.body['messages'];
      if (raw is! List) return const <RiderMessage>[];
      return raw
          .whereType<Map>()
          .map((item) => RiderMessage.fromJson(Map<String, dynamic>.from(item)))
          .whereType<RiderMessage>()
          .toList();
    } catch (_) {
      return const <RiderMessage>[];
    }
  }

  Future<bool> sendMessage(String orderId, String body) async {
    try {
      await PartnerApi.post('/orders/$orderId/messages', {
        'body': body,
        'senderRole': 'partner',
      }, requireAuth: true);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> setLocation(
    String partnerId,
    double latitude,
    double longitude,
  ) async {
    try {
      await PartnerApi.post('/delivery-partners/$partnerId/location', {
        'latitude': latitude,
        'longitude': longitude,
      }, requireAuth: true);
      return true;
    } catch (_) {
      return false;
    }
  }
}
