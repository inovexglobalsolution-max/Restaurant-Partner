import '../../../app/api/partner_api.dart';
import 'menu_item.dart';

class MenuRepository {
  const MenuRepository();

  Future<List<MenuItem>> fetchItems() async {
    try {
      final res = await PartnerApi.get('/partner/v1/menu');
      final raw = res.body['items'];
      if (raw is! List) return const <MenuItem>[];
      return raw
          .whereType<Map>()
          .map((item) => MenuItem.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (_) {
      return MenuItem.fallbackMenuItems;
    }
  }

  Future<MenuItem?> create(MenuItem item) async {
    try {
      final res = await PartnerApi.post('/partner/v1/menu', item.toJson(), requireAuth: true);
      final raw = res.body['item'];
      if (raw is Map) return MenuItem.fromJson(Map<String, dynamic>.from(raw));
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<MenuItem?> update(MenuItem item) async {
    try {
      final res = await PartnerApi.put('/partner/v1/menu/${item.id}', item.toJson(), requireAuth: true);
      final raw = res.body['item'];
      if (raw is Map) return MenuItem.fromJson(Map<String, dynamic>.from(raw));
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> setAvailability(String id, bool isAvailable) async {
    try {
      await PartnerApi.patch('/partner/v1/menu/$id/availability', {'isAvailable': isAvailable});
      return true;
    } catch (_) {
      return false;
    }
  }
}
