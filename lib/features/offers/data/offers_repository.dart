import '../../../app/api/partner_api.dart';

class PartnerOffer {
  const PartnerOffer({
    required this.id,
    required this.title,
    required this.detail,
    required this.isActive,
    this.discountPercent,
    this.validUntil,
  });

  final String id;
  final String title;
  final String detail;
  final bool isActive;
  final int? discountPercent;
  final DateTime? validUntil;

  factory PartnerOffer.fromJson(Map<String, dynamic> json) {
    final discount = json['discountPercent'];
    final valid = json['validUntil'];
    return PartnerOffer(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Offer').toString(),
      detail: (json['description'] ?? '').toString(),
      isActive: (json['status'] ?? 'active').toString() == 'active',
      discountPercent: discount is num
          ? discount.toInt()
          : int.tryParse('$discount'),
      validUntil: valid == null ? null : DateTime.tryParse('$valid'),
    );
  }
}

class OffersRepository {
  const OffersRepository();

  Future<List<PartnerOffer>> fetchOffers() async {
    try {
      final res = await PartnerApi.get('/partner/v1/offers');
      final raw = res.body['offers'];
      if (raw is! List) return const <PartnerOffer>[];
      return raw
          .whereType<Map>()
          .map((item) => PartnerOffer.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (_) {
      return const <PartnerOffer>[];
    }
  }

  Future<PartnerOffer?> create({
    required String title,
    required String description,
    required int discountPercent,
    required DateTime validUntil,
    required bool isActive,
  }) async {
    try {
      final res = await PartnerApi.post('/partner/v1/offers', {
        'title': title,
        'description': description,
        'discountPercent': discountPercent,
        'validUntil': validUntil.toIso8601String(),
        'status': isActive ? 'active' : 'paused',
      }, requireAuth: true);
      final raw = res.body['offer'];
      if (raw is Map) {
        return PartnerOffer.fromJson(Map<String, dynamic>.from(raw));
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> setActive(String id, bool active) async {
    try {
      await PartnerApi.patch('/partner/v1/offers/$id', {
        'status': active ? 'active' : 'paused',
      });
      return true;
    } catch (_) {
      return false;
    }
  }
}
