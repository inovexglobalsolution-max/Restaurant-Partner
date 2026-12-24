class Dish {
  const Dish({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.gst,
    required this.foodType,
    required this.description,
    required this.orders,
    required this.imageAsset,
    this.available = true,
    this.bestseller = false,
  });

  final String id;
  final String name;
  final int price;
  final String category;
  final double gst;
  final String foodType;
  final String description;
  final int orders;
  final String imageAsset;
  final bool available;
  final bool bestseller;

  Dish copyWith({
    String? id,
    String? name,
    int? price,
    String? category,
    double? gst,
    String? foodType,
    String? description,
    int? orders,
    String? imageAsset,
    bool? available,
    bool? bestseller,
  }) => Dish(
        id: id ?? this.id,
        name: name ?? this.name,
        price: price ?? this.price,
        category: category ?? this.category,
        gst: gst ?? this.gst,
        foodType: foodType ?? this.foodType,
        description: description ?? this.description,
        orders: orders ?? this.orders,
        imageAsset: imageAsset ?? this.imageAsset,
        available: available ?? this.available,
        bestseller: bestseller ?? this.bestseller,
      );

  static List<Dish> demoItems() => const [
        Dish(id: 'dish-1', name: 'Chicken Biryani', price: 180, category: 'Biryani & Rice', gst: 5, foodType: 'Non-Veg', description: 'Aromatic basmati dum biryani with raita & salna • Serves 1', orders: 48, imageAsset: 'assets/images/chicken_biryani.jpg', bestseller: true),
        Dish(id: 'dish-2', name: 'Veg Fried Rice', price: 140, category: 'Biryani & Rice', gst: 5, foodType: 'Veg', description: 'Wok-tossed basmati rice with crisp garden veggies • Serves 1', orders: 22, imageAsset: 'assets/images/veg_fried_rice.jpg'),
        Dish(id: 'dish-3', name: 'Paneer Butter Masala', price: 160, category: 'Main Course & Curries', gst: 5, foodType: 'Veg', description: 'Rich tomato-cashew gravy with soft malai paneer • 300ml', orders: 28, imageAsset: 'assets/images/paneer_butter_masala.jpg', bestseller: true),
        Dish(id: 'dish-4', name: 'Pepper Chicken Roast', price: 210, category: 'Main Course & Curries', gst: 5, foodType: 'Non-Veg', description: 'Crushed black pepper & curry leaf dry roast • 6 pcs', orders: 19, imageAsset: 'assets/images/pepper_chicken_roast.jpg'),
        Dish(id: 'dish-5', name: 'Masala Dosa', price: 120, category: 'Tiffin & Burgers', gst: 5, foodType: 'Veg', description: 'Crispy ghee roast with sambar & 2 chutneys • 1 pc', orders: 32, imageAsset: 'assets/images/masala_dosa.jpg'),
        Dish(id: 'dish-6', name: 'Crispy Chicken Burger', price: 150, category: 'Tiffin & Burgers', gst: 5, foodType: 'Non-Veg', description: 'Auto-enables tomorrow at 9:00 AM', orders: 14, imageAsset: 'assets/images/crispy_chicken_burger.jpg', available: false),
      ];
}
