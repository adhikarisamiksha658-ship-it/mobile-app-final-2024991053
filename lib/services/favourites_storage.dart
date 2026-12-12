
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/meal.dart';

class FavoritesStorage {
  static const String _key = 'favorite_meals';

  Future<List<Meal>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    final savedMeals = prefs.getStringList(_key) ?? [];

    return savedMeals.map((item) {
      return Meal.fromJson(jsonDecode(item));
    }).toList();
  }

  Future<void> addFavorite(Meal meal) async {
    final prefs = await SharedPreferences.getInstance();

    final favorites = await getFavorites();

    if (favorites.any((item) => item.id == meal.id)) {
      return;
    }

    final updatedFavorites = [
      ...favorites,
      meal,
    ];

    final savedMeals = updatedFavorites.map((item) {
      return jsonEncode({
        'idMeal': item.id,
        'strMeal': item.name,
        'strMealThumb': item.image,
        'strCategory': item.category,
        'strArea': item.area,
        'strInstructions': item.instructions,
        'strYoutube': item.youtube,
        for (int i = 0; i < item.ingredients.length; i++)
          'strIngredient${i + 1}':
              item.ingredients[i],
      });
    }).toList();

    await prefs.setStringList(_key, savedMeals);
  }

  Future<void> removeFavorite(String mealId) async {
    final prefs = await SharedPreferences.getInstance();

    final favorites = await getFavorites();

    favorites.removeWhere((meal) => meal.id == mealId);

    final savedMeals = favorites.map((item) {
      return jsonEncode({
        'idMeal': item.id,
        'strMeal': item.name,
        'strMealThumb': item.image,
        'strCategory': item.category,
        'strArea': item.area,
        'strInstructions': item.instructions,
        'strYoutube': item.youtube,
      });
    }).toList();

    await prefs.setStringList(_key, savedMeals);
  }

  Future<bool> isFavorite(String mealId) async {
    final favorites = await getFavorites();

    return favorites.any((meal) => meal.id == mealId);
  }
}
