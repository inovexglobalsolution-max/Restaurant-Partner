import '../../../../app/api/partner_api.dart';

class PartnerNotification {
  const PartnerNotification({
    required this.id,
    required this.orderId,
    required this.kind,
    required this.createdAt,
    required this.payload,
    this.readAt,
  });

  final String id;
  final String orderId;
  final String kind;
  final DateTime? createdAt;
  final Map<String, dynamic> payload;
  final DateTime? readAt;

  bool get isRead => readAt != null;

  String get title {
    switch (kind) {
      case 'order_paid_upi':
        return 'Order payment received';
      case 'order_paid':
        return 'Order paid';
      default:
        return kind.replaceAll('_', ' ');
    }
  }

  String get body {
    final txn = payload['txnid'];
    final amountPaise = payload['amountPaise'];
    final amount = amountPaise is num ? (amountPaise / 100).toStringAsFixed(0) : null;
    final parts = <String>[];
    if (orderId.isNotEmpty) parts.add('Order #$orderId');
    if (amount != null) parts.add('Rs $amount');
    if (txn != null && txn.toString().isNotEmpty) parts.add('Txn ${txn.toString()}');
    return parts.isEmpty ? 'Tap to view details.' : parts.join(' • ');
  }

  factory PartnerNotification.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic v) {
      if (v == null) return null;
      return DateTime.tryParse(v.toString());
    }
    final payload = json['payload'];
    return PartnerNotification(
      id: (json['id'] ?? '').toString(),
      orderId: (json['order_id'] ?? json['orderId'] ?? '').toString(),
      kind: (json['kind'] ?? 'notification').toString(),
      createdAt: parseDate(json['created_at'] ?? json['createdAt']),
      readAt: parseDate(json['read_at'] ?? json['readAt']),
      payload: payload is Map ? Map<String, dynamic>.from(payload) : const {},
    );
  }

  PartnerNotification copyWith({DateTime? readAt}) => PartnerNotification(
        id: id,
        orderId: orderId,
        kind: kind,
        createdAt: createdAt,
        payload: payload,
        readAt: readAt ?? this.readAt,
      );

  static List<PartnerNotification> get fallback => [
        PartnerNotification(
          id: 'demo_n1',
          orderId: 'OX-2041',
          kind: 'order_paid_upi',
          createdAt: DateTime.now().subtract(const Duration(minutes: 3)),
          payload: const {'txnid': 'TXN2041', 'amountPaise': 34900},
        ),
        PartnerNotification(
          id: 'demo_n2',
          orderId: 'OX-2038',
          kind: 'order_paid_upi',
          createdAt: DateTime.now().subtract(const Duration(minutes: 18)),
          readAt: DateTime.now().subtract(const Duration(minutes: 10)),
          payload: const {'txnid': 'TXN2038', 'amountPaise': 21900},
        ),
        PartnerNotification(
          id: 'demo_n3',
          orderId: 'OX-2031',
          kind: 'order_paid',
          createdAt: DateTime.now().subtract(const Duration(hours: 1, minutes: 5)),
          payload: const {'amountPaise': 56000},
        ),
      ];
}

class NotificationsRepository {
  const NotificationsRepository();

  Future<List<PartnerNotification>> fetchNotifications() async {
    try {
      final res = await PartnerApi.get('/partner/v1/notifications');
      final list = (res.body['notifications'] as List?) ?? const [];
      return list
          .whereType<Map>()
          .map((e) => PartnerNotification.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return PartnerNotification.fallback;
    }
  }

  Future<void> markRead(String id) async {
    if (id.isEmpty) return;
    try {
      await PartnerApi.patch('/partner/v1/notifications/$id/read', <String, dynamic>{});
    } catch (_) {}
  }

  Future<void> markAllRead() async {
    try {
      await PartnerApi.patch('/partner/v1/notifications/read-all', <String, dynamic>{});
    } catch (_) {}
  }
}
