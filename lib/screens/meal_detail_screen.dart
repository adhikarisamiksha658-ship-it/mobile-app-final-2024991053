
import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../services/favorites_storage.dart';
final FavoritesStorage favoritesStorage = FavoritesStorage();

class MealDetailScreen extends StatefulWidget {
  final String mealId;

  const MealDetailScreen({
    super.key,
    required this.mealId,
  });

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final MealApi api = MealApi();
  final FavoritesStorage favoritesStorage = FavoritesStorage();

  late Future<Meal> mealFuture;
  bool isFavorite = false;
  bool isCheckingFavorite = true;

  @override
  void initState() {
    super.initState();
    mealFuture = api.getMealDetails(widget.mealId);
    checkFavorite();
  }

  Future<void> checkFavorite() async {
    final result = await favoritesStorage.isFavorite(widget.mealId);

    if (!mounted) return;

    setState(() {
      isFavorite = result;
      isCheckingFavorite = false;
    });
  }

  Future<void> toggleFavorite(Meal meal) async {
    if (isFavorite) {
      await favoritesStorage.removeFavorite(meal.id);
    } else {
      await favoritesStorage.addFavorite(meal);
    }

    if (!mounted) return;

    setState(() {
      isFavorite = !isFavorite;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isFavorite
              ? 'Added to favorites'
              : 'Removed from favorites',
        ),
      ),
    );
  }

  void retry() {
    setState(() {
      mealFuture = api.getMealDetails(widget.mealId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F2),
      appBar: AppBar(
        title: const Text('Recipe Details'),
        backgroundColor: const Color(0xFFF8F7F2),
        foregroundColor: const Color(0xFF245C42),
        elevation: 0,
      ),
      body: FutureBuilder<Meal>(
        future: mealFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF245C42),
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Could not load recipe details.'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: retry,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: Text('Recipe not found.'),
            );
          }

          final meal = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.network(
                    meal.image,
                    width: double.infinity,
                    height: 230,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const SizedBox(
                        height: 230,
                        child: Center(
                          child: Icon(Icons.restaurant, size: 60),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        meal.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF245C42),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: isCheckingFavorite
                          ? null
                          : () => toggleFavorite(meal),
                      icon: Icon(
                        isFavorite
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: Colors.red,
                        size: 30,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),
                Text('Category: ${meal.category}'),
                Text('Area: ${meal.area}'),

                const SizedBox(height: 22),
                const Text(
                  'Ingredients',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF245C42),
                  ),
                ),
                const SizedBox(height: 10),

                ...meal.ingredients.map(
                  (ingredient) => Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle,
                          color: Color(0xFF245C42),
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: Text(ingredient)),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 22),
                const Text(
                  'Instructions',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF245C42),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  meal.instructions.isEmpty
                      ? 'No instructions available.'
                      : meal.instructions,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
