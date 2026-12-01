import 'app_state.dart';

class Dish {
  final String id;
  final String name;
  final double price;
  final DishCategory category;
  final String? categoryId;
  final int stock;
  final int cap;
  final String image;
  final String? photoUrl;
  final bool isAvailable;

  const Dish({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    this.categoryId,
    required this.stock,
    required this.cap,
    required this.image,
    this.photoUrl,
    this.isAvailable = true,
  });

  String get resolvedCategoryId =>
      (categoryId != null && categoryId!.isNotEmpty) ? categoryId! : category.name;

  bool get hasPhoto => (photoUrl != null && photoUrl!.isNotEmpty);

  bool get isSoldOut => !isAvailable || stock <= 0;

  double get stockRatio => cap > 0 ? (stock / cap).clamp(0.0, 1.0) : 0.0;

  Dish copyWith({
    String? id,
    String? name,
    double? price,
    DishCategory? category,
    String? categoryId,
    int? stock,
    int? cap,
    String? image,
    String? photoUrl,
    bool? isAvailable,
  }) {
    return Dish(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      category: category ?? this.category,
      categoryId: categoryId ?? this.categoryId,
      stock: stock ?? this.stock,
      cap: cap ?? this.cap,
      image: image ?? this.image,
      photoUrl: photoUrl ?? this.photoUrl,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }
}
