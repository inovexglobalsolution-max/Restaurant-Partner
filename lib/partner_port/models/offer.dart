class Offer {
  Offer({
    required this.id,
    required this.code,
    required this.type,
    required this.discount,
    required this.minOrder,
    required this.title,
    required this.audience,
    required this.orders,
    required this.revenue,
    required this.validity,
    required this.imageAsset,
    required this.status,
  });

  final String id;
  String code;
  String type;
  int discount;
  int minOrder;
  String title;
  String audience;
  int orders;
  String revenue;
  String validity;
  String imageAsset;
  String status;

  static List<Offer> demoItems() => [
        Offer(id: 'OF1', code: 'ROYAL20', type: 'percent', discount: 20, minOrder: 249, title: '20% OFF up to ₹100', audience: 'All Customers', orders: 42, revenue: '₹9,840', validity: 'Valid till Dec 31', imageAsset: 'assets/images/royal_kitchens_thali.jpg', status: 'active'),
        Offer(id: 'OF2', code: 'BIRYANI50', type: 'flat', discount: 50, minOrder: 299, title: 'Flat ₹50 OFF on Biryani', audience: 'All Customers', orders: 28, revenue: '₹6,420', validity: 'Valid till Dec 25', imageAsset: 'assets/images/chicken_biryani.jpg', status: 'active'),
        Offer(id: 'OF3', code: 'FREEDEL', type: 'delivery', discount: 0, minOrder: 199, title: 'Free Delivery on ₹199+', audience: 'New Users Only', orders: 16, revenue: '₹3,160', validity: 'Valid till Dec 31', imageAsset: 'assets/images/takeaway_meal.jpg', status: 'active'),
        Offer(id: 'OF4', code: 'WEEKEND30', type: 'percent', discount: 30, minOrder: 399, title: '30% OFF Weekend Feast', audience: 'Repeat Buyers', orders: 0, revenue: '₹0', validity: 'Starts Sat 6 PM', imageAsset: 'assets/images/pepper_chicken_roast.jpg', status: 'scheduled'),
        Offer(id: 'OF5', code: 'LUNCH15', type: 'percent', discount: 15, minOrder: 179, title: '15% OFF Lunch Combo', audience: 'All Customers', orders: 19, revenue: '₹3,420', validity: 'Paused by partner', imageAsset: 'assets/images/royal_kitchens_thali.jpg', status: 'paused'),
      ];
}
