import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/favorites_storage.dart';
import 'meal_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final FavoritesStorage favoritesStorage = FavoritesStorage();

  late Future<List<Meal>> favoritesFuture;

  @override
  void initState() {
    super.initState();
    loadFavorites();
  }

  void loadFavorites() {
    favoritesFuture = favoritesStorage.getFavorites();
  }

  Future<void> removeFavorite(String mealId) async {
    await favoritesStorage.removeFavorite(mealId);

    if (!mounted) return;

    setState(() {
      loadFavorites();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Recipe removed from favorites'),
      ),
    );
  }

  Future<void> refreshFavorites() async {
    setState(() {
      loadFavorites();
    });

    await favoritesFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F2),
      appBar: AppBar(
        title: const Text(
          'My Favorites',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFFF8F7F2),
        foregroundColor: const Color(0xFF245C42),
        elevation: 0,
      ),
      body: FutureBuilder<List<Meal>>(
        future: favoritesFuture,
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
                  const Text('Could not load your favorites.'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: refreshFavorites,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final favorites = snapshot.data ?? [];

          if (favorites.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 65,
                    color: Color(0xFF245C42),
                  ),
                  SizedBox(height: 15),
                  Text(
                    'No favorite recipes yet!',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF245C42),
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Save recipes you love to find them here.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: refreshFavorites,
            color: const Color(0xFF245C42),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final meal = favorites[index];

                return Card(
                  color: Colors.white,
                  margin: const EdgeInsets.only(bottom: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(10),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        meal.image,
                        width: 70,
                        height: 70,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const SizedBox(
                            width: 70,
                            height: 70,
                            child: Icon(Icons.restaurant),
                          );
                        },
                      ),
                    ),
                    title: Text(
                      meal.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(meal.category),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.favorite,
                        color: Colors.red,
                      ),
                      onPressed: () => removeFavorite(meal.id),
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => MealDetailScreen(
                            mealId: meal.id,
                          ),
                        ),
                      ).then((_) {
                        refreshFavorites();
                      });
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
