import 'dart:math' as math;

import 'package:restaurant_partner/features/orders/data/order_models.dart';

enum RiderStage { searching, assigned, onTheWay }

class RiderPartner {
  const RiderPartner({
    required this.id,
    required this.name,
    this.phone,
    this.photoUrl,
    this.rating,
    this.completedDeliveries,
    this.vehicleType,
    this.vehicleNumber,
  });

  final String id;
  final String name;
  final String? phone;
  final String? photoUrl;
  final double? rating;
  final int? completedDeliveries;
  final String? vehicleType;
  final String? vehicleNumber;

  factory RiderPartner.fromJson(Map<String, dynamic> m) {
    double? rating;
    final r = m['rating'];
    if (r is num) {
      rating = r.toDouble();
    } else if (r != null) {
      rating = double.tryParse('$r');
    }
    int? deliveries;
    final d = m['completedDeliveries'];
    if (d is num) {
      deliveries = d.toInt();
    } else if (d != null) {
      deliveries = int.tryParse('$d');
    }
    return RiderPartner(
      id: (m['id'] ?? '').toString(),
      name: (m['name'] ?? 'Rider').toString(),
      phone: m['phone']?.toString(),
      photoUrl: m['photoUrl']?.toString(),
      rating: rating,
      completedDeliveries: deliveries,
      vehicleType: m['vehicleType']?.toString(),
      vehicleNumber: m['vehicleNumber']?.toString(),
    );
  }
}

class RiderTracking {
  const RiderTracking({
    required this.status,
    this.partner,
    this.partnerLat,
    this.partnerLng,
    this.customerLat,
    this.customerLng,
    this.etaMinutes,
    this.etaLabel,
    this.distanceKm,
    this.acceptedAt,
    this.assignedAt,
    this.pickedUpAt,
    this.deliveredAt,
    this.pickupOtp,
  });

  final String status;
  final RiderPartner? partner;
  final double? partnerLat;
  final double? partnerLng;
  final double? customerLat;
  final double? customerLng;
  final int? etaMinutes;
  final String? etaLabel;
  final double? distanceKm;
  final String? acceptedAt;
  final String? assignedAt;
  final String? pickedUpAt;
  final String? deliveredAt;
  final String? pickupOtp;

  bool get hasPartner => partner != null;
  bool get hasPartnerLocation => partnerLat != null && partnerLng != null;

  static RiderTracking? fromJson(Map<String, dynamic> m) {
    double? d(Object? v) => v is num ? v.toDouble() : double.tryParse('$v');
    int? i(Object? v) => v is num ? v.toInt() : int.tryParse('$v');
    final p = m['partner'];
    final partnerLat = d(
      m['partnerLocation'] is Map
          ? (m['partnerLocation'] as Map)['latitude']
          : null,
    );
    final partnerLng = d(
      m['partnerLocation'] is Map
          ? (m['partnerLocation'] as Map)['longitude']
          : null,
    );
    final customerLat = d(
      m['customerCoordinates'] is Map
          ? (m['customerCoordinates'] as Map)['latitude']
          : null,
    );
    final customerLng = d(
      m['customerCoordinates'] is Map
          ? (m['customerCoordinates'] as Map)['longitude']
          : null,
    );
    double? distance = d(m['distanceKm'] ?? m['distance_km'] ?? m['distance']);
    if (distance == null &&
        partnerLat != null &&
        partnerLng != null &&
        customerLat != null &&
        customerLng != null) {
      distance = _haversineKm(partnerLat, partnerLng, customerLat, customerLng);
    }
    return RiderTracking(
      status: (m['status'] as String?) ?? '',
      partner: p is Map<String, dynamic> ? RiderPartner.fromJson(p) : null,
      partnerLat: partnerLat,
      partnerLng: partnerLng,
      customerLat: customerLat,
      customerLng: customerLng,
      etaMinutes: i(m['estimatedArrivalMinutes']),
      etaLabel: m['etaLabel'] as String?,
      distanceKm: distance,
      acceptedAt: m['acceptedAt'] as String?,
      assignedAt: m['assignedAt'] as String?,
      pickedUpAt: m['pickedUpAt'] as String?,
      deliveredAt: m['deliveredAt'] as String?,
      pickupOtp: (m['pickupOtp'] ?? m['pickup_otp'])?.toString(),
    );
  }

  static double _haversineKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadiusKm = 6371.0;
    final dLat = (lat2 - lat1) * math.pi / 180.0;
    final dLon = (lon2 - lon1) * math.pi / 180.0;
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1 * math.pi / 180.0) *
            math.cos(lat2 * math.pi / 180.0) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    return earthRadiusKm * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }
}

class RiderAvailability {
  const RiderAvailability(this.count, this.partners);
  final int count;
  final List<RiderPartner> partners;
}

class RiderOrderDetails {
  const RiderOrderDetails({
    required this.id,
    required this.customerName,
    required this.itemsSummary,
    required this.total,
    required this.placedAt,
    this.items = const <OrderItem>[],
  });
  final String id;
  final String customerName;
  final String itemsSummary;
  final double total;
  final DateTime placedAt;
  final List<OrderItem> items;

  OrderItem? get firstItem => items.isEmpty ? null : items.first;
}

class RiderMessage {
  const RiderMessage({
    required this.id,
    required this.senderRole,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String senderRole;
  final String body;
  final String createdAt;

  bool get fromPartner => senderRole == 'partner';

  static RiderMessage? fromJson(Map<String, dynamic> m) {
    final body = (m['body'] ?? '').toString();
    if (body.trim().isEmpty) return null;
    return RiderMessage(
      id: (m['id'] ?? '').toString(),
      senderRole: (m['senderRole'] ?? '').toString(),
      body: body,
      createdAt: (m['createdAt'] ?? '').toString(),
    );
  }
}
