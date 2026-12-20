import 'package:foda/constant/image_path.dart';
import 'package:foda/models/food_item.dart';
import 'package:foda/repositories/food_repository.dart';

/// In-memory [FoodRepository] implementation with simulated async network latency.
class MockFoodRepository implements FoodRepository {
  static const Duration _simulatedDelay = Duration(seconds: 1);

  // Encapsulated local food catalog replacing remote cloud calls.
  final List<FoodItem> _foods = const [
    FoodItem(
      id: 'food_1',
      title: 'Avocado Harvest Salad',
      description:
          'Crisp mixed greens, creamy avocado, cherry tomatoes, and citrus herb vinaigrette.',
      category: 'Salads',
      price: 12.50,
      imagePath: ImagePath.salad,
      ingredients: ['Avocado', 'Romaine', 'Cherry Tomato', 'Lemon Dressing'],
      isPopular: true,
    ),
    FoodItem(
      id: 'food_2',
      title: 'Crispy Truffle Fries',
      description:
          'Golden hand-cut fries tossed in sea salt, parsley, and roasted garlic aioli.',
      category: 'Sides',
      price: 7.90,
      imagePath: ImagePath.fries,
      ingredients: ['Potato', 'Sea Salt', 'Parsley', 'Garlic Aioli'],
      isPopular: true,
    ),
    FoodItem(
      id: 'food_3',
      title: 'Mediterranean Quinoa Bowl',
      description:
          'Warm quinoa, roasted chickpeas, cucumber, feta crumble, and lemon tahini drizzle.',
      category: 'Bowls',
      price: 14.00,
      imagePath: ImagePath.salad,
      ingredients: ['Quinoa', 'Chickpeas', 'Cucumber', 'Feta', 'Tahini'],
    ),
    FoodItem(
      id: 'food_4',
      title: 'Spicy Paprika Wedges',
      description:
          'Oven-baked potato wedges seasoned with smoked paprika and chili flakes.',
      category: 'Sides',
      price: 8.50,
      imagePath: ImagePath.fries,
      ingredients: ['Potato Wedges', 'Smoked Paprika', 'Chili Flakes'],
    ),
    FoodItem(
      id: 'food_5',
      title: 'Grilled Chicken Caesar',
      description:
          'Char-grilled chicken breast over baby romaine, parmesan shavings, and crunchy croutons.',
      category: 'Salads',
      price: 15.25,
      imagePath: ImagePath.salad,
      ingredients: ['Chicken Breast', 'Romaine', 'Parmesan', 'Croutons'],
      isPopular: true,
    ),
    FoodItem(
      id: 'food_6',
      title: 'Loaded Cheese Fries',
      description:
          'Crispy fries layered with melted cheddar sauce, scallions, and smoky jalapenos.',
      category: 'Sides',
      price: 9.75,
      imagePath: ImagePath.fries,
      ingredients: ['Fries', 'Cheddar Sauce', 'Scallions', 'Jalapenos'],
    ),
  ];

  /// Returns a defensive copy of all catalog items after simulated latency.
  @override
  Future<List<FoodItem>> fetchFoods({bool simulateError = false}) async {
    await Future.delayed(_simulatedDelay);
    if (simulateError) {
      throw Exception('Unable to load menu right now. Please try again.');
    }
    return List<FoodItem>.unmodifiable(_foods);
  }

  /// Filters catalog items locally by title, category, or ingredients.
  @override
  Future<List<FoodItem>> searchFoods(String query) async {
    await Future.delayed(const Duration(milliseconds: 350));
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return List<FoodItem>.unmodifiable(_foods);
    }
    return List<FoodItem>.unmodifiable(
      _foods.where(
        (item) =>
            item.title.toLowerCase().contains(normalized) ||
            item.category.toLowerCase().contains(normalized) ||
            item.ingredients.any(
              (ingredient) => ingredient.toLowerCase().contains(normalized),
            ),
      ),
    );
  }
}
