
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';

class MealApi {
  static const String baseUrl =
      'https://www.themealdb.com/api/json/v1/1';

  // Get all food categories
  Future<List<Category>> getCategories() async {
    final response = await http.get(
      Uri.parse('$baseUrl/categories.php'),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load categories');
    }

    final data = jsonDecode(response.body);
    final List categories = data['categories'];

    return categories
        .map((json) => Category.fromJson(json))
        .toList();
  }

  // Get meals belonging to one category
  Future<List<Meal>> getMealsByCategory(String category) async {
    final url = Uri.parse('$baseUrl/filter.php')
        .replace(queryParameters: {'c': category});

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Failed to load meals');
    }

    final data = jsonDecode(response.body);
    final List meals = data['meals'] ?? [];

    return meals.map((json) => Meal.fromJson(json)).toList();
  }

  // Search meals by name
  Future<List<Meal>> searchMeals(String query) async {
    final url = Uri.parse('$baseUrl/search.php')
        .replace(queryParameters: {'s': query});

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Failed to search meals');
    }

    final data = jsonDecode(response.body);
    final List meals = data['meals'] ?? [];

    return meals.map((json) => Meal.fromJson(json)).toList();
  }

  // Get complete details of one meal
  Future<Meal> getMealDetails(String id) async {
    final url = Uri.parse('$baseUrl/lookup.php')
        .replace(queryParameters: {'i': id});

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Failed to load recipe details');
    }

    final data = jsonDecode(response.body);
    final List meals = data['meals'] ?? [];

    if (meals.isEmpty) {
      throw Exception('Recipe not found');
    }

    return Meal.fromJson(meals.first);
  }

  // Get one random meal
  Future<Meal> getRandomMeal() async {
    final response = await http.get(
      Uri.parse('$baseUrl/random.php'),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load random meal');
    }

    final data = jsonDecode(response.body);
    final List meals = data['meals'] ?? [];

    if (meals.isEmpty) {
      throw Exception('Random recipe not found');
    }

    return Meal.fromJson(meals.first);
  }
}
