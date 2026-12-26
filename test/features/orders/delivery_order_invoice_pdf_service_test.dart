import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:restaurant_partner/features/orders/data/delivery_order_store.dart';
import 'package:restaurant_partner/features/orders/services/delivery_order_invoice_pdf_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Delivery order invoice PDF export', () {
    late DeliveryOrdersStore store;
    late DeliveryOrderRecord order;

    setUp(() {
      store = DeliveryOrdersStore();
      order = store.orderById('OXR-1025')!;
    });

    test('creates an A4 delivery tax invoice with the supplied OXRO logo', () async {
      final bytes = await DeliveryOrderInvoicePdfService.build(order);
      expect(bytes, isNotEmpty);
      expect(utf8.decode(bytes.take(5).toList()), '%PDF-');
      expect(order.invoiceTotal, 414);
    });

    test('creates a monochrome 80mm thermal delivery receipt', () async {
      final bytes = await DeliveryOrderInvoicePdfService.build(order, thermal: true);
      expect(bytes, isNotEmpty);
      expect(utf8.decode(bytes.take(5).toList()), '%PDF-');
      expect(order.invoiceTotal, 414);
    });
  });
}
