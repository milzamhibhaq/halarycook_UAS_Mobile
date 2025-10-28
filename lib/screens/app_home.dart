import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import '../models/recipe_model.dart';
import '../widgets/recipe_card.dart';
import 'recipe_detail.dart';
import 'search_page.dart';
import 'add_recipe_page.dart';
import 'shop_page.dart';
import 'profile_page.dart';
import '../widgets/bottom_navbar.dart';

class AppHome extends StatefulWidget {
  const AppHome({super.key});

  @override
  State<AppHome> createState() => _AppHomeState();
}

class _AppHomeState extends State<AppHome> {
  int _currentIndex = 0;
  List<Recipe> _recipes = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadRecipes();
  }

  Future<void> _loadRecipes() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/recipes.json');
      if (await file.exists()) {
        final text = await file.readAsString();
        final list = json.decode(text) as List<dynamic>;
        setState(() {
          _recipes = list
              .map((e) => Recipe.fromJson(e as Map<String, dynamic>))
              .toList();
        });
        return;
      }
    } catch (e) {
      // ignore and fall back to bundled
    }

    final data = await DefaultAssetBundle.of(
      context,
    ).loadString('lib/data/recipes.json');
    final list = json.decode(data) as List<dynamic>;
    setState(() {
      _recipes = list
          .map((e) => Recipe.fromJson(e as Map<String, dynamic>))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildHome(),
      const SearchPage(),
      const AddRecipePage(),
      const ShopPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }

  Widget _buildHome() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Resep Halal Hari Ini 🍲',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: _recipes.length,
                itemBuilder: (context, index) {
                  final r = _recipes[index];
                  return RecipeCard(
                    recipe: r,
                    onTap: () async {
                      final updated = await Navigator.of(context).push<Recipe?>(
                        MaterialPageRoute(
                          builder: (_) => RecipeDetail(recipe: r),
                        ),
                      );
                      if (updated != null) {
                        setState(() {
                          _recipes[index] = updated;
                        });
                      }
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
