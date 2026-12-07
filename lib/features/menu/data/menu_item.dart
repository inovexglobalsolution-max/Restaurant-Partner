class MenuItem {
  const MenuItem({
    required this.name,
    required this.price,
    required this.category,
    required this.orders,
    required this.imageAsset,
    this.imagePath,
    this.gstPercent = 1.0,
    this.isAvailable = true,
  });

  final String name;
  final double price;
  final String category;
  final int orders;
  final String imageAsset;
  final String? imagePath;
  final double gstPercent;
  final bool isAvailable;

  MenuItem copyWith({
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
