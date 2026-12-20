import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Represents a menu food item in the FODA catalog.
@immutable
class FoodItem extends Equatable {
  final String id;
  final String title;
  final String description;
  final String category;
  final double price;
  final String imagePath;
  final List<String> ingredients;
  final bool isPopular;

  const FoodItem({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.imagePath,
    this.ingredients = const [],
    this.isPopular = false,
  });

  FoodItem copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    double? price,
    String? imagePath,
    List<String>? ingredients,
    bool? isPopular,
  }) {
    return FoodItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      price: price ?? this.price,
      imagePath: imagePath ?? this.imagePath,
      ingredients: ingredients ?? this.ingredients,
      isPopular: isPopular ?? this.isPopular,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        category,
        price,
        imagePath,
        ingredients,
        isPopular,
      ];
}
