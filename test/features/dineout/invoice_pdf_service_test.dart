import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:restaurant_partner/features/dineout/data/dineout_models.dart';
import 'package:restaurant_partner/features/dineout/services/invoice_pdf_service.dart';
import 'package:restaurant_partner/features/dineout/state/dineout_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Dine-Out invoice PDF export', () {
    late DineOutStore store;
    late InvoiceData invoice;

    setUp(() {
      store = DineOutStore();
      final order = store.orderByTable('T3')!;
      invoice = store.invoiceForOrder(
        order,
        store.calculateBill(order),
        'Payment Request Sent',
      );
    });

    test('creates a valid A4 GST invoice PDF with the Dine-Out bill amount', () async {
      final bytes = await InvoicePdfService.build(invoice);
      expect(bytes, isNotEmpty);
      expect(utf8.decode(bytes.take(5).toList()), '%PDF-');
      expect(invoice.summary.grandTotal, 1470);
      expect(invoice.isPaid, isFalse);
    });

    test('creates an 80mm thermal PDF with the same total and unpaid status', () async {
      final bytes = await InvoicePdfService.build(invoice, thermal: true);
      expect(bytes, isNotEmpty);
      expect(utf8.decode(bytes.take(5).toList()), '%PDF-');
      expect(invoice.summary.grandTotal, 1470);
      expect(invoice.isPaid, isFalse);
    });
  });
}
