import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:foda/blocs/cart_state.dart';
import 'package:foda/models/cart_item.dart';
import 'package:foda/models/food_item.dart';

/// Manages shared cart state across Catalog and Cart screens using Cubit.
class CartCubit extends Cubit<CartState> {
  CartCubit() : super(const CartState());

  /// Adds one unit of [food] to the cart or increments its existing quantity.
  void addToCart(FoodItem food) {
    final updated = List<CartItem>.from(state.items);
    final index = updated.indexWhere((item) => item.food.id == food.id);

    if (index != -1) {
      final current = updated[index];
      updated[index] = current.copyWith(quantity: current.quantity + 1);
    } else {
      updated.add(CartItem(food: food, quantity: 1));
    }

    emit(state.copyWith(items: List<CartItem>.unmodifiable(updated)));
  }

  /// Decrements [food] quantity by one, removing it when quantity reaches zero.
  void removeFromCart(FoodItem food) {
    final updated = List<CartItem>.from(state.items);
    final index = updated.indexWhere((item) => item.food.id == food.id);
    if (index == -1) return;

    final current = updated[index];
    if (current.quantity > 1) {
      updated[index] = current.copyWith(quantity: current.quantity - 1);
    } else {
      updated.removeAt(index);
    }

    emit(state.copyWith(items: List<CartItem>.unmodifiable(updated)));
  }

  /// Removes a line item completely from the cart by [foodId].
  void deleteItem(String foodId) {
    final updated = state.items
        .where((item) => item.food.id != foodId)
        .toList(growable: false);
    emit(state.copyWith(items: List<CartItem>.unmodifiable(updated)));
  }

  /// Empties the cart after order confirmation or user reset.
  void clearCart() {
    emit(const CartState());
  }
}
