import 'package:flutter_test/flutter_test.dart';
import 'package:restaurant_partner/features/dineout/state/dineout_store.dart';

void main() {
  group('Dine-Out bill request calculations', () {
    late DineOutStore store;

    setUp(() {
      store = DineOutStore();
    });

    test('new T3 bill uses the flat Rs. 5 platform fee and matches the design total', () {
      final order = store.orderByTable('T3')!;
      final bill = store.calculateBill(order);

      expect(bill.regularTotal, 1880);
      expect(bill.menuSavings, 240);
      expect(bill.subtotal, 1640);
      expect(bill.offerDiscount, 246);
      expect(bill.taxable, 1394);
      expect(bill.gst, 70);
      expect(bill.cgst, 35);
      expect(bill.sgst, 35);
      expect(bill.platformFee, 5);
      expect(bill.feeGst, 1);
      expect(bill.totalSavings, 486);
      expect(bill.grandTotal, 1470);
    });

    test('bill amount has no payment-method-dependent calculation', () {
      final order = store.orderByTable('T3')!;
      final bill = store.calculateBill(order);

      expect(bill.platformFee, 5);
      expect(bill.feeGst, 1);
      expect(bill.grandTotal, 1470);
    });

    test('removing the 15 percent offer recalculates the bill', () {
      final order = store.orderByTable('T3')!;
      final bill = store.calculateBill(order, offerApplied: false);

      expect(bill.offerDiscount, 0);
      expect(bill.taxable, 1640);
      expect(bill.gst, 82);
      expect(bill.grandTotal, 1728);
    });

    test('sending a payment request does not mark paid or vacate the table', () {
      final order = store.orderByTable('T3')!;
      final bill = store.calculateBill(order);

      expect(order.paymentRequested, isFalse);
      final draft = store.invoiceForOrder(order, bill, 'Payment Request');
      expect(draft.isPaid, isFalse);

      store.requestPayment('T3');

      expect(order.paymentRequested, isTrue);
      expect(store.orderByTable('T3'), same(order));
      expect(store.tableById('T3')!.status, 'seated');
      final requestInvoice = store.invoiceForOrder(
        order,
        store.calculateBill(order),
        'Payment Request Sent',
      );
      expect(requestInvoice.isPaid, isFalse);
    });

    test('custom dining shift keeps allocated table count', () {
      store.addOrUpdateShift(
        index: null,
        name: 'Weekend Brunch',
        start: '10:00',
        end: '12:00',
        tablesAllocated: 10,
      );
      expect(store.shifts.last.name, 'Weekend Brunch');
      expect(store.shifts.last.tables, 10);
    });

    test('historical settlements retain their original recorded fee amounts', () {
      final t3 = store.history.firstWhere((entry) => entry.id == '#DO-2048');
      final t9 = store.history.firstWhere((entry) => entry.id == '#DO-2036');
      final completed = store.history.where((entry) => entry.completed);
      final settledTotal = completed.fold<int>(
        0,
        (sum, entry) => sum + entry.summary.grandTotal,
      );
      final netPayout = completed.fold<int>(
        0,
        (sum, entry) =>
            sum + entry.summary.grandTotal - entry.summary.platformFee - entry.summary.feeGst,
      );

      expect(t3.summary.platformFee, 70);
      expect(t3.summary.feeGst, 13);
      expect(t3.summary.grandTotal, 1547);
      expect(t9.summary.platformFee, 163);
      expect(t9.summary.feeGst, 30);
      expect(t9.summary.grandTotal, 3613);
      expect(settledTotal, 8790);
      expect(netPayout, 8514);
      expect(t3.itemsSummary, contains('Hyderabadi Chicken Biryani'));
      expect(
        store.history.firstWhere((entry) => entry.id == '#DO-2045').itemsSummary,
        contains('Tandoori Platter'),
      );
    });
  });
}
