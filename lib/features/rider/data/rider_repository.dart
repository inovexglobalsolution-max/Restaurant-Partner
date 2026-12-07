import 'dart:async';

import 'package:restaurant_partner/app/api/partner_api.dart';
import 'package:restaurant_partner/features/orders/data/order_models.dart';
import 'package:restaurant_partner/features/orders/data/orders_repository.dart';
import 'rider_models.dart';

class RiderRepository {
  const RiderRepository();

  Future<RiderAvailability> fetchAvailability() async {
    try {
      final res = await PartnerApi.get('/delivery-partners', requireAuth: false);
      final raw = res.body['partners'];
      final list = raw is List
          ? raw
              .whereType<Map>()
              .map((m) => RiderPartner.fromJson(Map<String, dynamic>.from(m)))
              .toList()
          : <RiderPartner>[];
      return RiderAvailability(list.length, list);
    } catch (_) {
      return const RiderAvailability(0, <RiderPartner>[]);
    }
  }

  /// Returns the live-tracking payload for [orderId], or null on failure.
  Future<RiderTracking?> fetchTracking(String orderId) async {
    try {
      final res = await PartnerApi.get('/orders/$orderId/live-tracking');
      return RiderTracking.fromJson(res.body);
    } catch (_) {
      return null;
    }
  }

  Future<RiderOrderDetails?> fetchOrderDetails() async {
    try {
      final orders = await const OrdersRepository().fetchOrders();
      final candidate = orders.firstWhere(
        (o) => o.status == OrderStatus.preparing || o.status == OrderStatus.newOrder,
        orElse: () => orders.isNotEmpty ? orders.first : PartnerOrder.fallback.first,
      );
      return RiderOrderDetails(
        id: candidate.id,
        customerName: candidate.customerName,
        itemsSummary: candidate.itemsSummary,
        total: candidate.total,
        placedAt: candidate.placedAt,
        items: candidate.items,
      );
    } catch (_) {
      final fb = PartnerOrder.fallback.first;
      return RiderOrderDetails(
        id: fb.id,
        customerName: fb.customerName,
        itemsSummary: fb.itemsSummary,
        total: fb.total,
        placedAt: fb.placedAt,
        items: fb.items,
      );
    }
  }

  /// A synthetic assigned-rider payload used by the demo flow so the hub can
  /// transition from "Finding a Rider..." to the Rider Details view offline.
  RiderTracking demoAssignedTracking() {
    final now = DateTime.now();
    return RiderTracking(
      status: 'assigned',
      partner: const RiderPartner(
        id: 'demo-rider',
        name: 'Arun Kumar',
        phone: '+91 98401 23456',
        rating: 4.8,
        completedDeliveries: 1200,
        vehicleType: 'Bike',
        vehicleNumber: 'TN 09 BX 7421',
      ),
      etaMinutes: 5,
      etaLabel: '5 min',
      distanceKm: 1.8,
      partnerLat: 13.0621,
      partnerLng: 80.2455,
      customerLat: 13.0850,
      customerLng: 80.2793,
      acceptedAt: now.subtract(const Duration(minutes: 1)).toIso8601String(),
      assignedAt: now.toIso8601String(),
      pickupOtp: '4821',
    );
  }

  Future<bool> sendMessage(String orderId, String body) async {
    try {
      await PartnerApi.post('/orders/$orderId/messages',
          {'body': body, 'senderRole': 'partner'});
      return true;
    } catch (_) {
      return false;
    }
  }
}
