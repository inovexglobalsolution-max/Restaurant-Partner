import 'package:flutter_test/flutter_test.dart';
import 'package:restaurant_partner/features/analytics/data/settlement.dart';

void main() {
  group('Payout history filters', () {
    test('all filter shows all source payouts', () {
      final result = filterSettlements(
        source: settlements,
        status: 'all',
        month: 'all',
        query: '',
      );
      expect(result.length, 6);
    });

    test('paid and pending filters match source statuses', () {
      final paid = filterSettlements(
        source: settlements,
        status: 'settled',
        month: 'all',
        query: '',
      );
      final pending = filterSettlements(
        source: settlements,
        status: 'pending',
        month: 'all',
        query: '',
      );
      expect(paid.length, 5);
      expect(pending.length, 1);
    });

    test('UTR search returns the matching settlement', () {
      final result = filterSettlements(
        source: settlements,
        status: 'all',
        month: 'all',
        query: '6338192041',
      );
      expect(result.single.id, 'SET-2026-1202');
    });
  });
}
