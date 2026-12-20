import 'package:flutter_test/flutter_test.dart';
import 'package:foda/app.dart';
import 'package:foda/blocs/cart_cubit.dart';
import 'package:foda/models/food_item.dart';
import 'package:foda/repositories/mock_food_repository.dart';

void main() {
  group('CartCubit', () {
    const sampleFood = FoodItem(
      id: 'test_1',
      title: 'Test Salad',
      description: 'Fresh greens',
      category: 'Salads',
      price: 10.0,
      imagePath: 'assets/images/salad.png',
    );

    test('adds, decrements, and clears items properly', () {
      final cubit = CartCubit();
      expect(cubit.state.items, isEmpty);
      expect(cubit.state.totalCost, 0.0);

      cubit.addToCart(sampleFood);
      expect(cubit.state.totalItems, 1);
      expect(cubit.state.subtotal, 10.0);
      expect(cubit.state.totalCost, 12.5);

      cubit.addToCart(sampleFood);
      expect(cubit.state.totalItems, 2);
      expect(cubit.state.subtotal, 20.0);

      cubit.removeFromCart(sampleFood);
      expect(cubit.state.totalItems, 1);

      cubit.clearCart();
      expect(cubit.state.items, isEmpty);
      cubit.close();
    });
  });

  group('MockFoodRepository', () {
    test('returns menu items and throws on simulated error', () async {
      final repo = MockFoodRepository();
      final foods = await repo.fetchFoods();
      expect(foods, isNotEmpty);

      final searched = await repo.searchFoods('salad');
      expect(searched, isNotEmpty);

      expect(
        () => repo.fetchFoods(simulateError: true),
        throwsException,
      );
    });
  });

  testWidgets('WelcomeScreen renders and navigates as Guest', (tester) async {
    await tester.pumpWidget(FodaApp(foodRepository: MockFoodRepository()));

    expect(find.text('Start Ordering'), findsOneWidget);
    expect(find.text('Continue as Guest'), findsOneWidget);

    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.text('FODA Menu'), findsOneWidget);
  });
}
