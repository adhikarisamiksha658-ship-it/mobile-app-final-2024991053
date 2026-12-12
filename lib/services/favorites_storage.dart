
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/meal.dart';

class FavoritesStorage {
  
  static const String _key = 'favorite_meals';

  // Convert a Meal object into JSON
  Map<String, dynamic> _mealToJson(Meal meal) {
    return {
      'idMeal': meal.id,
      'strMeal': meal.name,
      'strMealThumb': meal.image,
      'strCategory': meal.category,
      'strArea': meal.area,
      'strInstructions': meal.instructions,
      'strYoutube': meal.youtube,
      for (int i = 0; i < meal.ingredients.length; i++)
        'strIngredient${i + 1}': meal.ingredients[i],
    };
  }

  // Get all saved favorite recipes
  Future<List<Meal>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    final savedMeals = prefs.getStringList(_key) ?? [];

    return savedMeals.map((item) {
      final decoded = jsonDecode(item) as Map<String, dynamic>;
      return Meal.fromJson(decoded);
    }).toList();
  }

  // Add a recipe to favorites
  Future<void> addFavorite(Meal meal) async {
    final prefs = await SharedPreferences.getInstance();

    final favorites = await getFavorites();

    final alreadyExists =
        favorites.any((item) => item.id == meal.id);

    if (alreadyExists) return;

    favorites.add(meal);

    final savedMeals = favorites.map((item) {
      return jsonEncode(_mealToJson(item));
    }).toList();

    await prefs.setStringList(_key, savedMeals);
  }

  // Remove a recipe from favorites
  Future<void> removeFavorite(String mealId) async {
    final prefs = await SharedPreferences.getInstance();

    final favorites = await getFavorites();

    favorites.removeWhere((meal) => meal.id == mealId);

    final savedMeals = favorites.map((item) {
      return jsonEncode(_mealToJson(item));
    }).toList();

    await prefs.setStringList(_key, savedMeals);
  }

  // Check whether a recipe is already a favorite
  Future<bool> isFavorite(String mealId) async {
    final favorites = await getFavorites();

    return favorites.any((meal) => meal.id == mealId);
  }
}
