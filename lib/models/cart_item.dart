import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:foda/models/food_item.dart';

/// Represents a food item and its selected quantity inside the shopping cart.
@immutable
class CartItem extends Equatable {
  final FoodItem food;
  final int quantity;

  const CartItem({
    required this.food,
    this.quantity = 1,
  });

  /// Computed line-item total price.
  double get subtotal => food.price * quantity;

  CartItem copyWith({
    FoodItem? food,
    int? quantity,
  }) {
    return CartItem(
      food: food ?? this.food,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  List<Object?> get props => [food, quantity];
}
