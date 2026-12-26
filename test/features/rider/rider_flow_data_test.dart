import 'package:flutter_test/flutter_test.dart';
import 'package:restaurant_partner/features/rider/data/rider_flow_data.dart';

void main() {
  test('rider handover starts with all packing checks ready in demo data', () {
    final data = RiderFlowData();
    expect(data.packedCount, 4);
    expect(data.allPacked, isTrue);
  });

  test('packing progress reflects changes', () {
    final data = RiderFlowData();
    data.packingChecks[0] = false;
    expect(data.packedCount, 3);
    expect(data.allPacked, isFalse);
  });
}
