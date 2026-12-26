class RiderFlowData {
  static const orderId = 'OX-4928';
  static const customerName = 'Ravi Kumar';
  static const customerAddress = 'Anna Nagar, Chennai';
  static const riderName = 'Arun Kumar';
  static const riderPhone = '+91 98401 48210';
  static const riderPlate = 'TN 09 CX 4821';
  static const riderOtp = '4829';
  static const orderTotal = 540.0;

  final List<bool> packingChecks = <bool>[true, true, true, true];
  bool handoverCompleted = false;
  DateTime? handoverCompletedAt;

  int get packedCount => packingChecks.where((isPacked) => isPacked).length;
  bool get allPacked => packedCount == packingChecks.length;
}
