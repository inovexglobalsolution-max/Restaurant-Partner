import 'package:flutter_test/flutter_test.dart';
import 'package:restaurant_partner/features/orders/data/delivery_order_store.dart';

void main() {
  group('DeliveryOrdersStore demo records', () {
    late DeliveryOrdersStore store;

    setUp(() => store = DeliveryOrdersStore());

    test('seeds the same live-order buckets as the supplied Stitch sample', () {
      expect(store.newOrders.length, 2);
      expect(store.preparingOrders.length, 2);
      expect(store.readyOrders.length, 1);
      expect(store.activeCount, 5);
      expect(store.historyOrders.length, 7);
    });

    test('keeps order-card amount separate from invoice calculation', () {
      final order = store.orderById('OXR-1025')!;
      expect(order.displayAmount, 360);
      expect(order.itemSubtotal, 324);
      expect(order.taxableValue, 339);
      expect(order.gstTotal, 17);
      expect(order.platformFee, 49);
      expect(order.platformFeeGst, 9);
      expect(order.invoiceTotal, 414);
    });

    test('calculates invoice sample shown for OXR-1021', () {
      final order = store.orderById('OXR-1021')!;
      expect(order.displayAmount, 320);
      expect(order.itemSubtotal, 286);
      expect(order.invoiceTotal, 367);
    });

    test('preserves history KPI totals and excludes the cancelled order', () {
      final delivered = store.historyOrders
          .where((order) => order.status == DeliveryOrderStatus.delivered)
          .toList();
      final gross = delivered.fold<int>(0, (sum, order) => sum + order.displayAmount);
      expect(store.historyOrders.length, 7);
      expect(gross, 2160);
      expect((gross * .85).round(), 1836);
    });

    test('does not invent historical invoice rates', () {
      final cancelled = store.orderById('OXR-1009')!;
      final oldOrder = store.orderById('OXR-0994')!;
      expect(cancelled.itemSubtotal, isNull);
      expect(cancelled.invoiceTotal, isNull);
      expect(oldOrder.itemSubtotal, isNull);
      expect(oldOrder.invoiceTotal, isNull);
    });

    test('preserves details required by the order detail and rider screens', () {
      final newOrder = store.orderById('OXR-1025')!;
      final readyOrder = store.orderById('OXR-1022')!;
      expect(newOrder.customerPhone, '+91 98401 23456');
      expect(newOrder.deliveryAddress, contains('Anna Nagar East'));
      expect(readyOrder.riderOtp, '4829');
      expect(readyOrder.riderName, contains('Vikram S'));
    });

    test('advances live order through preparation and rider handover', () {
      store.advanceStatus('OXR-1025');
      expect(store.orderById('OXR-1025')!.status, DeliveryOrderStatus.preparing);
      store.advanceStatus('OXR-1025');
      expect(store.orderById('OXR-1025')!.status, DeliveryOrderStatus.ready);
      store.advanceStatus('OXR-1025');
      expect(store.orderById('OXR-1025')!.status, DeliveryOrderStatus.delivered);
    });
  });
}
