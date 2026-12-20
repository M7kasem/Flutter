import 'package:foda/models/food_item.dart';

/// Abstract contract for fetching and searching food catalog items.
abstract class FoodRepository {
  Future<List<FoodItem>> fetchFoods({bool simulateError = false});

  Future<List<FoodItem>> searchFoods(String query);
}
