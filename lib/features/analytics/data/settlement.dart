class PayoutOrder {
  const PayoutOrder({
    required this.id,
    required this.channel,
    required this.time,
    required this.items,
    required this.gross,
    required this.fee,
    required this.net,
  });

  final String id;
  final String channel;
  final String time;
  final String items;
  final String gross;
  final String fee;
  final String net;
}

class Settlement {
  const Settlement({
    required this.id,
    required this.month,
    required this.monthTitle,
    required this.isoDate,
    required this.dateRange,
    required this.payoutDate,
    required this.status,
    required this.utr,
    required this.orderCount,
    required this.gross,
    required this.commission,
    required this.gst,
    required this.net,
    required this.netNumber,
    required this.orders,
  });

  final String id;
  final String month;
  final String monthTitle;
  final String isoDate;
  final String dateRange;
  final String payoutDate;
  final String status;
  final String utr;
  final int orderCount;
  final String gross;
  final String commission;
  final String gst;
  final String net;
  final int netNumber;
  final List<PayoutOrder> orders;

  bool get isPaid => status == 'settled';
}

const settlements = <Settlement>[
  Settlement(
    id: 'SET-2026-1218', month: 'Dec 2026', monthTitle: 'December 2026',
    isoDate: '2026-12-21', dateRange: '12 Dec – 18 Dec 2026',
    payoutDate: 'Arrives Mon, 21 Dec', status: 'pending', utr: 'HDFC ••2740',
    orderCount: 84, gross: '₹17,200', commission: '-₹2,064', gst: '-₹516',
    net: '₹14,620', netNumber: 14620,
    orders: [
      PayoutOrder(id: '#OX-4821', channel: 'Delivery', time: '18 Dec, 8:42 PM', items: 'Chicken Biryani (2), Coke', gross: '₹640', fee: '-₹96', net: '₹544'),
      PayoutOrder(id: '#OX-4819', channel: 'Dine-Out', time: '18 Dec, 7:15 PM', items: 'Paneer Butter Masala, Naan (4)', gross: '₹520', fee: '-₹78', net: '₹442'),
      PayoutOrder(id: '#OX-4815', channel: 'Delivery', time: '17 Dec, 1:20 PM', items: 'Masala Dosa (3), Filter Coffee', gross: '₹480', fee: '-₹72', net: '₹408'),
      PayoutOrder(id: '#OX-4809', channel: 'Dine-Out', time: '16 Dec, 9:05 PM', items: 'Tandoori Chicken Half, Roti (4)', gross: '₹760', fee: '-₹114', net: '₹646'),
    ],
  ),
  Settlement(
    id: 'SET-2026-1202', month: 'Dec 2026', monthTitle: 'December 2026',
    isoDate: '2026-12-02', dateRange: '26 Nov – 02 Dec 2026',
    payoutDate: 'Credited 02 Dec', status: 'settled', utr: 'UTR 6338192041',
    orderCount: 148, gross: '₹28,450', commission: '-₹3,414', gst: '-₹856',
    net: '₹24,180', netNumber: 24180,
    orders: [
      PayoutOrder(id: '#OX-4690', channel: 'Delivery', time: '02 Dec, 8:10 PM', items: 'Mutton Biryani, Raita', gross: '₹780', fee: '-₹117', net: '₹663'),
      PayoutOrder(id: '#OX-4684', channel: 'Dine-Out', time: '01 Dec, 9:30 PM', items: 'Tandoori Platter, Lassi (2)', gross: '₹920', fee: '-₹138', net: '₹782'),
      PayoutOrder(id: '#OX-4672', channel: 'Delivery', time: '30 Nov, 1:45 PM', items: 'Veg Meals (2), Gulab Jamun', gross: '₹540', fee: '-₹81', net: '₹459'),
    ],
  ),
  Settlement(
    id: 'SET-2026-1125', month: 'Nov 2026', monthTitle: 'November 2026',
    isoDate: '2026-11-25', dateRange: '18 Nov – 25 Nov 2026',
    payoutDate: 'Credited 25 Nov', status: 'settled', utr: 'UTR 6331094821',
    orderCount: 118, gross: '₹23,110', commission: '-₹2,773', gst: '-₹697',
    net: '₹19,640', netNumber: 19640,
    orders: [
      PayoutOrder(id: '#OX-4512', channel: 'Delivery', time: '25 Nov, 7:55 PM', items: 'Family Biryani Combo', gross: '₹1,180', fee: '-₹177', net: '₹1,003'),
      PayoutOrder(id: '#OX-4507', channel: 'Dine-Out', time: '24 Nov, 2:10 PM', items: 'Veg Meals (3)', gross: '₹540', fee: '-₹81', net: '₹459'),
    ],
  ),
  Settlement(
    id: 'SET-2026-1118', month: 'Nov 2026', monthTitle: 'November 2026',
    isoDate: '2026-11-18', dateRange: '11 Nov – 17 Nov 2026',
    payoutDate: 'Credited 18 Nov', status: 'settled', utr: 'UTR 6324019382',
    orderCount: 109, gross: '₹20,680', commission: '-₹2,482', gst: '-₹623',
    net: '₹17,575', netNumber: 17575,
    orders: [PayoutOrder(id: '#OX-4398', channel: 'Delivery', time: '17 Nov, 8:20 PM', items: 'Butter Chicken, Garlic Naan', gross: '₹690', fee: '-₹104', net: '₹586')],
  ),
  Settlement(
    id: 'SET-2026-1028', month: 'Oct 2026', monthTitle: 'October 2026',
    isoDate: '2026-10-29', dateRange: '21 Oct – 28 Oct 2026',
    payoutDate: 'Credited 29 Oct', status: 'settled', utr: 'UTR 6309482710',
    orderCount: 132, gross: '₹25,120', commission: '-₹3,014', gst: '-₹756',
    net: '₹21,350', netNumber: 21350,
    orders: [
      PayoutOrder(id: '#OX-4180', channel: 'Dine-Out', time: '28 Oct, 1:15 PM', items: 'Special Chicken Thali (2)', gross: '₹720', fee: '-₹108', net: '₹612'),
      PayoutOrder(id: '#OX-4174', channel: 'Delivery', time: '27 Oct, 9:00 PM', items: 'Gobi Manchurian, Fried Rice', gross: '₹460', fee: '-₹69', net: '₹391'),
    ],
  ),
  Settlement(
    id: 'SET-2026-1014', month: 'Oct 2026', monthTitle: 'October 2026',
    isoDate: '2026-10-15', dateRange: '07 Oct – 14 Oct 2026',
    payoutDate: 'Credited 15 Oct', status: 'settled', utr: 'UTR 6298374615',
    orderCount: 96, gross: '₹18,705', commission: '-₹2,245', gst: '-₹560',
    net: '₹15,900', netNumber: 15900,
    orders: [PayoutOrder(id: '#OX-4022', channel: 'Delivery', time: '14 Oct, 8:45 PM', items: 'Egg Biryani (2), Gulab Jamun', gross: '₹560', fee: '-₹84', net: '₹476')],
  ),
];

List<Settlement> filterSettlements({
  required List<Settlement> source,
  required String status,
  required String month,
  required String query,
  DateTime? from,
  DateTime? to,
}) {
  final needle = query.trim().toLowerCase();
  return source.where((payout) {
    final statusMatches = status == 'all' || payout.status == status;
    final payoutDate = DateTime.tryParse(payout.isoDate);
    final dateMatches = from != null && to != null
        ? payoutDate != null && !payoutDate.isBefore(DateTime(from.year, from.month, from.day)) && !payoutDate.isAfter(DateTime(to.year, to.month, to.day))
        : month == 'all' || payout.month == month;
    final searchMatches = needle.isEmpty || [
      payout.utr, payout.dateRange, payout.payoutDate, payout.net,
      payout.monthTitle, payout.id,
    ].any((value) => value.toLowerCase().contains(needle));
    return statusMatches && dateMatches && searchMatches;
  }).toList();
}

int totalPaidOut(List<Settlement> source) =>
    source.where((p) => p.isPaid).fold(0, (sum, p) => sum + p.netNumber);
