
import 'package:material_ui/material_ui.dart';
import '../models/category.dart';
import '../models/meal.dart';
import '../services/meal_api.dart';
import 'favorites_screen.dart';
import 'meal_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MealApi api = MealApi();

  late Future<List<Category>> categoriesFuture;
  late Future<Meal> randomMealFuture;

  final TextEditingController searchController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void loadData() {
    categoriesFuture = api.getCategories();
    randomMealFuture = api.getRandomMeal();
  }

  void retry() {
    setState(() {
      loadData();
    });
  }

  void searchMeals() {
    final query = searchController.text.trim();

    if (query.isEmpty) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SearchResultsPage(query: query),
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 173, 171, 156),

      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 92, 91, 84),
        elevation: 0,
        title: const Text(
          'Sajilo Recipes',
          style: TextStyle(
            color: Color(0xFF245C42),
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'My favorites',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const FavoritesScreen(),
                ),
              );
            },
            icon: const Icon(
              Icons.favorite,
              color: Color(0xFF245C42),
            ),
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: () async {
          retry();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(18),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const Text(
                'Discover delicious food',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF24352C),
                ),
              ),

              const SizedBox(height: 6),

              Text(
                'Find your next favorite recipe.',
                style: TextStyle(
                  fontSize: 15,
                  color: const Color.fromARGB(255, 151, 106, 106),
                ),
              ),

              const SizedBox(height: 22),

              // Search bar
              TextField(
                controller: searchController,
                onSubmitted: (_) => searchMeals(),
                decoration: InputDecoration(
                  hintText: 'Search recipes...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.arrow_forward),
                    onPressed: searchMeals,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // Categories heading
              const Text(
                'Food Categories',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF24352C),
                ),
              ),

              const SizedBox(height: 15),

              // Categories from API
              FutureBuilder<List<Category>>(
                future: categoriesFuture,
                builder: (context, snapshot) {

                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        children: [
                          const Text(
                            'Could not load categories.',
                          ),
                          TextButton(
                            onPressed: retry,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }

                  final categories = snapshot.data ?? [];

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: categories.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.05,
                    ),
                    itemBuilder: (context, index) {
                      final category = categories[index];

                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  CategoryMealsPage(
                                category: category.name,
                              ),
                            ),
                          );
                        },

                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                          ),

                          child: Column(
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius:
                                      const BorderRadius.vertical(
                                    top: Radius.circular(18),
                                  ),
                                  child: Image.network(
                                    category.image,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) {
                                      return const Icon(
                                        Icons.restaurant,
                                        size: 45,
                                      );
                                    },
                                  ),
                                ),
                              ),

                              Padding(
                                padding: const EdgeInsets.all(10),
                                child: Text(
                                  category.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),

              const SizedBox(height: 28),

              // Random recipe heading
              const Text(
                'Today\'s Special',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF24352C),
                ),
              ),

              const SizedBox(height: 15),

              // Random recipe from API
              FutureBuilder<Meal>(
                future: randomMealFuture,
                builder: (context, snapshot) {

                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (snapshot.hasError) {
                    return Column(
                      children: [
                        const Text('Could not load today\'s special.'),
                        TextButton(
                          onPressed: retry,
                          child: const Text('Try Again'),
                        ),
                      ],
                    );
                  }

                  if (!snapshot.hasData) {
                    return const Text('No recipe available.');
                  }

                  final meal = snapshot.data!;

                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(20),
                          ),
                          child: Image.network(
                            meal.image,
                            height: 190,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),

                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                meal.name,
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 6),

                              Text(
                                '${meal.category} • ${meal.area}',
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                ),
                              ),

                              const SizedBox(height: 12),

                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            MealDetailScreen(mealId: meal.id),
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        const Color.fromARGB(255, 100, 161, 133),
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text('View Recipe'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 25),
            ],
          ),
        ),
      ),
    );
  }
}

// Category meals page
class CategoryMealsPage extends StatefulWidget {
  final String category;

  const CategoryMealsPage({
    super.key,
    required this.category,
  });

  @override
  State<CategoryMealsPage> createState() =>
      _CategoryMealsPageState();
}

class _CategoryMealsPageState extends State<CategoryMealsPage> {
  final MealApi api = MealApi();
  late Future<List<Meal>> mealsFuture;

  @override
  void initState() {
    super.initState();
    mealsFuture = api.getMealsByCategory(widget.category);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F2),
      appBar: AppBar(
        title: Text(widget.category),
        backgroundColor: const Color(0xFFF8F7F2),
      ),
      body: FutureBuilder<List<Meal>>(
        future: mealsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Could not load recipes.'),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        mealsFuture =
                            api.getMealsByCategory(widget.category);
                      });
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final meals = snapshot.data ?? [];

          return ListView.builder(
            itemCount: meals.length,
            padding: const EdgeInsets.all(16),
            itemBuilder: (context, index) {
              final meal = meals[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: Image.network(
                    meal.image,
                    width: 65,
                    fit: BoxFit.cover,
                  ),
                  title: Text(meal.name),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            MealDetailScreen(mealId: meal.id),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// Search results page
class SearchResultsPage extends StatefulWidget {
  final String query;

  const SearchResultsPage({
    super.key,
    required this.query,
  });

  @override
  State<SearchResultsPage> createState() =>
      _SearchResultsPageState();
}

class _SearchResultsPageState extends State<SearchResultsPage> {
  final MealApi api = MealApi();
  late Future<List<Meal>> resultsFuture;

  @override
  void initState() {
    super.initState();
    resultsFuture = api.searchMeals(widget.query);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Results: ${widget.query}')),
      body: FutureBuilder<List<Meal>>(
        future: resultsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Search failed. Check your internet connection.'));
          }

          final meals = snapshot.data ?? [];

          if (meals.isEmpty) {
            return const Center(child: Text('No recipes found.'));
          }

          return ListView.builder(
            itemCount: meals.length,
            itemBuilder: (context, index) {
              final meal = meals[index];

              return ListTile(
                leading: Image.network(meal.image, width: 65),
                title: Text(meal.name),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          MealDetailScreen(mealId: meal.id),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

// Loads complete recipe details
class MealLoadingPage extends StatelessWidget {
  final String mealId;

  const MealLoadingPage({
    super.key,
    required this.mealId,
  });

  @override
  Widget build(BuildContext context) {
    final api = MealApi();

    return Scaffold(
      appBar: AppBar(title: const Text('Recipe')),
      body: FutureBuilder<Meal>(
        future: api.getMealDetails(mealId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return const Center(child: Text('Could not load recipe.'));
          }

          return RecipePreviewPage(meal: snapshot.data!);
        },
      ),
    );
  }
}

// Temporary recipe preview
class RecipePreviewPage extends StatelessWidget {
  final Meal meal;

  const RecipePreviewPage({
    super.key,
    required this.meal,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recipe Details')),
      body: SingleChildScrollView(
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
              ),
            ),
            const SizedBox(height: 16),
            Text(
              meal.name,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text('${meal.category} • ${meal.area}'),
            const SizedBox(height: 20),
            const Text(
              'Ingredients',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
            ),
            ...meal.ingredients.map(
              (ingredient) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text('• $ingredient'),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Instructions',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(meal.instructions),
          ],
        ),
      ),
    );
  }
}
