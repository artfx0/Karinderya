import 'app_state.dart';

/// Represents a configurable food category/type in Karinderiya POS.
///
/// The four default categories map to [DishCategory] values for backward
/// compatibility with seeded dishes and legacy callers.
class FoodCategoryItem {
  final String id;
  final String name;
  final bool isDefault;
  final DishCategory? legacyCategory;

  const FoodCategoryItem({
    required this.id,
    required this.name,
    this.isDefault = false,
    this.legacyCategory,
  });

  FoodCategoryItem copyWith({
    String? id,
    String? name,
    bool? isDefault,
    DishCategory? legacyCategory,
  }) {
    return FoodCategoryItem(
      id: id ?? this.id,
      name: name ?? this.name,
      isDefault: isDefault ?? this.isDefault,
      legacyCategory: legacyCategory ?? this.legacyCategory,
    );
  }

  static const List<FoodCategoryItem> defaults = [
    FoodCategoryItem(
      id: 'ulam',
      name: 'Ulams',
      isDefault: true,
      legacyCategory: DishCategory.ulam,
    ),
    FoodCategoryItem(
      id: 'rice',
      name: 'Rice & Sides',
      isDefault: true,
      legacyCategory: DishCategory.rice,
    ),
    FoodCategoryItem(
      id: 'soup',
      name: 'Soup',
      isDefault: true,
      legacyCategory: DishCategory.soup,
    ),
    FoodCategoryItem(
      id: 'drinks',
      name: 'Drinks',
      isDefault: true,
      legacyCategory: DishCategory.drinks,
    ),
  ];
}
