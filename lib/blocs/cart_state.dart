import 'package:equatable/equatable.dart';
import 'package:foda/models/cart_item.dart';

/// Immutable state holding all items currently in the user's shopping cart.
class CartState extends Equatable {
  final List<CartItem> items;

  const CartState({this.items = const []});

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal => items.fold(0.0, (sum, item) => sum + item.subtotal);

  double get deliveryFee => items.isEmpty ? 0.0 : 2.50;

  double get totalCost => subtotal + deliveryFee;

  int quantityFor(String foodId) {
    for (final item in items) {
      if (item.food.id == foodId) {
        return item.quantity;
      }
    }
    return 0;
  }

  CartState copyWith({List<CartItem>? items}) {
    return CartState(
      items: items ?? this.items,
    );
  }

  @override
  List<Object?> get props => [items];
}
