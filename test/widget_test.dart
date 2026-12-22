import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foda/app.dart';
import 'package:foda/blocs/cart_cubit.dart';
import 'package:foda/components/foda_button.dart';
import 'package:foda/models/food_item.dart';
import 'package:foda/repositories/local_auth_repository.dart';
import 'package:foda/repositories/mock_food_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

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

  group('LocalAuthRepository', () {
    test('registers, persists session, validates login, and logs out',
        () async {
      final authRepo = LocalAuthRepository();
      expect(await authRepo.hasRegisteredUsers(), isFalse);
      expect(await authRepo.getSavedUser(), isNull);

      final registered = await authRepo.register(
        name: 'Muhammed',
        passcode: '1234',
      );
      expect(registered.name, 'Muhammed');
      expect(await authRepo.hasRegisteredUsers(), isTrue);
      expect((await authRepo.getSavedUser())?.name, 'Muhammed');

      expect(
        () => authRepo.register(name: 'muhammed', passcode: '9999'),
        throwsException,
      );

      await authRepo.logout();
      expect(await authRepo.getSavedUser(), isNull);

      expect(
        () => authRepo.login(name: 'Muhammed', passcode: '0000'),
        throwsException,
      );

      final loggedIn = await authRepo.login(
        name: 'Muhammed',
        passcode: '1234',
      );
      expect(loggedIn.name, 'Muhammed');
      expect((await authRepo.getSavedUser())?.name, 'Muhammed');
    });
  });

  testWidgets('WelcomeScreen registers credentials and navigates to catalog',
      (tester) async {
    await tester.pumpWidget(
      FodaApp(
        foodRepository: MockFoodRepository(),
        authRepository: LocalAuthRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNWidgets(2));
    await tester.enterText(find.byType(TextField).at(0), 'Muhammed');
    await tester.enterText(find.byType(TextField).at(1), '1234');

    await tester.tap(find.widgetWithText(FodaButton, 'Create Account'));
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.text('FODA Menu'), findsOneWidget);
    expect(find.text('Hello, Muhammed'), findsOneWidget);
  });

  testWidgets('WelcomeScreen renders and navigates as Guest', (tester) async {
    await tester.pumpWidget(
      FodaApp(
        foodRepository: MockFoodRepository(),
        authRepository: LocalAuthRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Continue as Guest'), findsOneWidget);

    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.text('FODA Menu'), findsOneWidget);
  });
}
