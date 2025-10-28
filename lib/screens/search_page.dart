import 'package:flutter/material.dart';
import '../models/recipe_model.dart';
import '../widgets/recipe_card.dart';
import 'recipe_detail.dart';
import 'dart:convert';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _controller = TextEditingController();
  List<Recipe> _filtered = [];
  List<Recipe> _allRecipes = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadRecipes();
  }

  Future<void> _loadRecipes() async {
    final data = await DefaultAssetBundle.of(
      context,
    ).loadString('lib/data/recipes.json');
    final list = json.decode(data) as List<dynamic>;
    setState(() {
      _allRecipes = Recipe.listFromJson(list);
      _filtered = _allRecipes;
    });
  }

  void _searchRecipe(String query) {
    setState(() {
      _filtered = _allRecipes
          .where((r) => r.nama.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Cari resep\nhalal kesukaan mu',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF7C2531),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              onChanged: _searchRecipe,
              decoration: InputDecoration(
                hintText: 'Masukkan bahan...',
                fillColor: Colors.grey[200],
                filled: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Rekomendasi',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: _filtered.length,
                itemBuilder: (context, index) {
                  final r = _filtered[index];
                  return RecipeCard(
                    recipe: r,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => RecipeDetail(recipe: r),
                        ),
                      );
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
