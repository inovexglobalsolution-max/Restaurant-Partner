class MenuItem {
  const MenuItem({
    this.id = '',
    required this.name,
    required this.price,
    required this.category,
    required this.orders,
    required this.imageAsset,
    this.imagePath,
    this.gstPercent = 1.0,
    this.isAvailable = true,
  });

  final String id;
  final String name;
  final double price;
  final String category;
  final int orders;
  final String imageAsset;
  final String? imagePath;
  final double gstPercent;
  final bool isAvailable;

  MenuItem copyWith({
    String? id,
    String? name,
    double? price,
    String? category,
    int? orders,
    String? imageAsset,
    String? imagePath,
    bool clearImagePath = false,
    double? gstPercent,
    bool? isAvailable,
  }) {
    return MenuItem(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      category: category ?? this.category,
      orders: orders ?? this.orders,
      imageAsset: imageAsset ?? this.imageAsset,
      imagePath: clearImagePath ? null : imagePath ?? this.imagePath,
      gstPercent: gstPercent ?? this.gstPercent,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    final rawPrice = json['price'] ?? 0;
    final rawOrders = json['orders'] ?? 0;
    final rawGst = json['gstPercent'] ?? json['gst_percent'] ?? 1.0;
    final image = (json['imageAsset'] ?? json['imageUrl'] ?? '').toString();
    return MenuItem(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      price: rawPrice is num ? rawPrice.toDouble() : double.tryParse('$rawPrice') ?? 0,
      category: (json['category'] ?? 'Veg').toString(),
      orders: rawOrders is num ? rawOrders.toInt() : int.tryParse('$rawOrders') ?? 0,
      imageAsset: image.isEmpty ? 'assets/images/dashboard/dish_biryani.png' : image,
      gstPercent: rawGst is num ? rawGst.toDouble() : double.tryParse('$rawGst') ?? 1.0,
      isAvailable: json['isAvailable'] is bool ? json['isAvailable'] as bool : true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'price': price,
        'category': category,
        'orders': orders,
        'imageAsset': imageAsset,
        'imageUrl': imagePath,
        'gstPercent': gstPercent,
        'isAvailable': isAvailable,
      };

  static const fallbackMenuItems = <MenuItem>[
    MenuItem(
      name: 'Chicken Biryani',
      price: 180,
      category: 'Non-Veg',
      orders: 48,
      imageAsset: 'assets/images/dashboard/dish_biryani.png',
    ),
    MenuItem(
      name: 'Masala Dosa',
      price: 120,
      category: 'Veg',
      orders: 32,
      imageAsset: 'assets/images/dashboard/dish_dosa.png',
    ),
    MenuItem(
      name: 'Paneer Butter Masala',
      price: 160,
      category: 'Veg',
      orders: 28,
      imageAsset: 'assets/images/dashboard/dish_paneer.png',
    ),
  ];
}
