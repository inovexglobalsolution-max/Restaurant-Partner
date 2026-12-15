import '../../../app/api/partner_api.dart';
import '../../../app/session/session_service.dart';

class SupportFaq {
  const SupportFaq({required this.id, required this.question, required this.answer});

  final String id;
  final String question;
  final String answer;

  factory SupportFaq.fromJson(Map<String, dynamic> json) {
    return SupportFaq(
      id: (json['id'] ?? '').toString(),
      question: (json['question'] ?? '').toString(),
      answer: (json['answer'] ?? '').toString(),
    );
  }

  static const fallback = [
    SupportFaq(id: 'f1', question: 'When are payouts settled?', answer: 'Completed order payouts follow the agreed T+1 daily or weekly Monday cycle.'),
    SupportFaq(id: 'f2', question: 'What if a delivery rider is delayed?', answer: 'Open the active order in Orders and contact the partner desk if needed.'),
    SupportFaq(id: 'f3', question: 'How do I renew FSSAI or GST?', answer: 'Go to Settings → Documents & Verification to upload your renewed certificate.'),
  ];
}

class SupportTicketResult {
  const SupportTicketResult({required this.id, required this.status, required this.assignedTeam});

  final String id;
  final String status;
  final String assignedTeam;

  factory SupportTicketResult.fromJson(Map<String, dynamic> json) {
    return SupportTicketResult(
      id: (json['id'] ?? '').toString(),
      status: (json['status'] ?? 'Submitted').toString(),
      assignedTeam: (json['assignedTeam'] ?? '').toString(),
    );
  }
}

class SupportConfig {
  const SupportConfig({this.supportEmail='', this.supportPhone='', this.supportWhatsapp='', this.supportHours='', this.termsUrl='', this.privacyUrl='', this.updateUrl='', this.latestVersionCode=''});
  final String supportEmail, supportPhone, supportWhatsapp, supportHours, termsUrl, privacyUrl, updateUrl, latestVersionCode;
  factory SupportConfig.fromJson(Map<String, dynamic> json) => SupportConfig(
    supportEmail: (json['supportEmail'] ?? '').toString(),
    supportPhone: (json['supportPhone'] ?? '').toString(),
    supportWhatsapp: (json['supportWhatsapp'] ?? '').toString(),
    supportHours: (json['supportHours'] ?? '').toString(),
    termsUrl: (json['termsUrl'] ?? '').toString(),
    privacyUrl: (json['privacyUrl'] ?? '').toString(),
    updateUrl: (json['updateUrl'] ?? '').toString(),
    latestVersionCode: (json['latestVersionCode'] ?? '').toString(),
  );
  static const empty = SupportConfig();
}

class SupportRepository {
  const SupportRepository();

  static const _categoryIds = {
    'Payout & Settlement': 'payout_settlement',
    'Order or Rider Issue': 'order_rider',
    'Menu & Pricing': 'menu_pricing',
    'Account & Verification': 'account_verification',
  };

  Future<SupportConfig> fetchConfig() async {
    try {
      final res = await PartnerApi.get('/support/config', requireAuth: false);
      final raw = res.body['config'];
      if (raw is Map<String, dynamic>) return SupportConfig.fromJson(raw);
      if (raw is Map) return SupportConfig.fromJson(Map<String, dynamic>.from(raw));
      return SupportConfig.empty;
    } catch (_) {
      return SupportConfig.empty;
    }
  }

  Future<List<SupportFaq>> fetchFaqs() async {
    try {
      final res = await PartnerApi.get('/support/faqs?role=restaurant', requireAuth: false);
      final list = (res.body['faqs'] as List?) ?? const [];
      final faqs = list
          .whereType<Map>()
          .map((e) => SupportFaq.fromJson(Map<String, dynamic>.from(e)))
          .where((f) => f.question.isNotEmpty && f.answer.isNotEmpty)
          .toList();
      return faqs.isEmpty ? SupportFaq.fallback : faqs;
    } catch (_) {
      return SupportFaq.fallback;
    }
  }

  Future<SupportTicketResult> createTicket({
    required String categoryLabel,
    required String note,
  }) async {
    final partner = await SessionService.partner();
    final customerId = (partner?['id'] ?? partner?['sub'] ?? '').toString();
    final restaurantName = (partner?['restaurantName'] ?? '').toString();
    final trimmed = note.trim();
    final orderMatch = RegExp(r'(OXR?\-?\d+)', caseSensitive: false).firstMatch(trimmed);
    final orderId = orderMatch?.group(1)?.toUpperCase();
    final res = await PartnerApi.post('/support/tickets', {
      'customerId': customerId.isEmpty ? 'partner' : customerId,
      'role': 'restaurant',
      'source': orderId == null ? 'bag' : 'order',
      'categoryId': _categoryIds[categoryLabel] ?? 'other',
      'categoryLabel': categoryLabel,
      'priority': 'normal',
      'note': trimmed,
      if (restaurantName.isNotEmpty) 'restaurantName': restaurantName,
      'orderId': ?orderId,
    });
    final ticket = res.body['ticket'];
    if (ticket is! Map) throw PartnerApiException('BAD_RESPONSE', 'Ticket was not created');
    return SupportTicketResult.fromJson(Map<String, dynamic>.from(ticket));
  }
}
