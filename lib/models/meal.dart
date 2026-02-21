import './food_ingredient.dart';

class Meal {
  final String name;
  final String imagePath;
  final String calories;
  final String price;
  final List<FoodIngredient> ingredients;

  Meal({
    required this.name,
    required this.imagePath,
    required this.calories,
    required this.price,
    required this.ingredients,
  });
}
