import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restaurant_partner/features/analytics/data/settlement.dart';
import 'package:restaurant_partner/features/analytics/services/export_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Payout PDF export', () {
    test('uses the current OXRO app logo asset and creates a PDF', () async {
      final logo = await rootBundle.load('assets/images/oxro_app_logo.png');
      expect(logo.lengthInBytes, greaterThan(0));

      final bytes = await ExportService.buildPayoutPdfBytes(
        rangeLabel: 'December 2026',
        payouts: settlements,
      );

      expect(bytes, isNotEmpty);
      expect(bytes.take(4).toList(), equals([0x25, 0x50, 0x44, 0x46])); // %PDF
    });

    test('creates a valid PDF for an empty payout period', () async {
      final bytes = await ExportService.buildPayoutPdfBytes(
        rangeLabel: 'No payouts',
        payouts: const [],
      );

      expect(bytes, isNotEmpty);
      expect(bytes.take(4).toList(), equals([0x25, 0x50, 0x44, 0x46]));
    });
  });
}
