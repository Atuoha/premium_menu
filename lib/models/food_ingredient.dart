import 'dart:ui';

class FoodIngredient {
  final String name;
  final String details;
  final String calories;
  final String healthAdvantage;
  final Offset dotPosition;

  FoodIngredient({
    required this.name,
    required this.details,
    required this.calories,
    required this.healthAdvantage,
    required this.dotPosition,
  });
}
