import 'dart:math'; // To import random function
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/meal.dart';
import '../services/meal_api_service.dart';
import '../providers/auth_provider.dart';
import 'recipe_detail.dart';
import 'cart_page.dart'; // Import CartPage
import 'shop_page.dart'; // Import ShopPage
import 'profile_page.dart'; // Import ProfilePage
import 'search_page.dart'; // Import SearchPage
import 'login_screen.dart'; // Import LoginScreen
import '../widgets/bottom_navbar.dart'; // BottomNavBar

class AppHome extends StatefulWidget {
  const AppHome({super.key});

  @override
  State<AppHome> createState() => _AppHomeState();
}

class _AppHomeState extends State<AppHome> {
  int _currentIndex = 0;

  final MealApiService _service = MealApiService();
  late Future<List<Meal>> _futureMeals;

  final List<String> _categories = ['chicken', 'beef', 'seafood', 'bread'];
  late String _currentCategory;

  @override
  void initState() {
    super.initState();
    // Pilih kategori random saat pertama kali
    _currentCategory = _categories[Random().nextInt(_categories.length)];
    _futureMeals = _service.searchMeals(_currentCategory);
  }

  void _reloadMeals() {
    setState(() {
      // Pilih kategori random yang berbeda
      _currentCategory = _categories[Random().nextInt(_categories.length)];
      _futureMeals = _service.searchMeals(_currentCategory);
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildHome(), // index 0
      const SearchPage(), // index 1
      const CartPage(), // index 2
      const ShopPage(), // index 3
      const ProfilePage(), // index 4
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: (i) {
          setState(() {
            _currentIndex = i;
          });
        },
      ),
    );
  }

  Widget _buildHome() {
    final auth = context.watch<AuthProvider>();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Todays Halal Recipe 🍲',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF7C2531),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _currentCategory,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: FutureBuilder<List<Meal>>(
                future: _futureMeals,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'There is an error:\n${snapshot.error}',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: _reloadMeals,
                            child: const Text('Try Again'),
                          ),
                        ],
                      ),
                    );
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(
                      child: Text(
                        'There are no halal recipes to show.',
                        textAlign: TextAlign.center,
                      ),
                    );
                  }

                  final meals = snapshot.data!;

                  // ✅ Filter only halal recipes
                  final halalMeals = meals
                      .where((meal) => _isHalal(meal))
                      .toList();

                  if (halalMeals.isEmpty) {
                    return const Center(
                      child: Text(
                        'There are no halal recipes found.',
                        textAlign: TextAlign.center,
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      _reloadMeals();
                      await _futureMeals;
                    },
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: halalMeals.length,
                      itemBuilder: (context, index) {
                        final meal = halalMeals[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => RecipeDetailPage(
                                    mealId: meal
                                        .id, // Pass the meal ID to the detail page
                                  ),
                                ),
                              );
                            },
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                meal.thumbnail,
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    const Icon(Icons.image),
                              ),
                            ),
                            title: Text(
                              meal.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              '${meal.category} • ${meal.area}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: const Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _isHalal(Meal meal) {
    const forbiddenKeywords = [
      'pork',
      'ham',
      'bacon',
      'wine',
      'rum',
      'vodka',
      'beer',
      'ale',
      'whisky',
      'whiskey',
      'gin',
      'lard',
      'prosciutto',
    ];

    for (final bad in forbiddenKeywords) {
      if (meal.ingredients.any(
        (ingredient) => ingredient.toLowerCase().contains(bad),
      )) {
        return false;
      }
    }
    return true;
  }
}
